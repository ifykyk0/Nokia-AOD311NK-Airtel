# Source / payload recovery notes

The upstream repository (**abhigyan17/Nokia-AOD311NK-Airtel**) does **not**
publish any Python source code. It ships:

```
README.md
docs/nokia-web-ui.png
aod311_unlock_version2.exe        (Git LFS pointer, v2.0.0)
```

plus two GitHub Releases and older binaries that only exist in git history
(`aod311_telnet.exe`, `aod311_unlock_version1.exe`).

This folder documents what is inside the executables and recovers the
device-side scripts that the tool installs on the Nokia AOD311NK.

## The executables

Both are **Nuitka `--onefile` builds** of the same Python 3.12 program
(`aod311nk_telnet_persist.py`). Nuitka translates Python to C and compiles
it, so **the original `.py` cannot be reconstructed**. What *is* recoverable -
and what this folder contains - are the embedded string constants, the
module/function/class layout, and the generated device scripts, which are
stored as plain text inside the compiled module.

| Build | File | Size | SHA-256 | Payload |
| --- | --- | --- | --- | --- |
| v1.0.0 | `aod311_unlock_version1.exe` | 17,201,664 | `c78022cc...c034` | 31 files / 74,619,919 B |
| v2.0.0 | `aod311_unlock_version2.exe` | 17,232,384 | `5f131eeb...a4a7a` | 31 files / 74,816,015 B |

The upstream v2 binary is stored in Git LFS. Its pointer was materialized
here (real binary committed) so the file works without `git-lfs`; the bytes
match the LFS object ID `5f131eeb91a7c07ee1fdbab6c7b7520e526821c09ebf8486ef7d228824aa4a7a`.

Bundled libs (both builds): `python312.dll`, `requests`/`urllib3`/`certifi`,
`cryptography` (Rust bindings), `bcrypt`, `zstandard`, `wmi`.

Reproduce the extraction:

```
pip install zstandard
python tools/extract_nuitka_onefile.py binaries/aod311_unlock_version1.exe extracted-v1/
python tools/extract_nuitka_onefile.py aod311_unlock_version2.exe extracted-v2/
```

## Contents

| Path | What it is |
| --- | --- |
| `device-scripts/` | v1.0.0 scripts (`build_*_script` constants) |
| `device-scripts-v2/` | v2.0.0 scripts, including the TR-069/TR-369 lockdown and `--status` |
| `recovered/cli-v1.txt` | v1 CLI arguments, prompts and runtime messages |
| `recovered/cli-v2.txt` | v2 CLI (adds `--status`, `--keep-tr069`) and idempotent-install messages |
| `recovered/device-commands.txt` | paths and shell commands used on the device |
| `recovered/network-and-config.txt` | CGI endpoints, JSON keys, APN/branding constants |
| `recovered/symbols.txt` | module functions, classes and call flow |
| `payload-files.txt` | every file inside the v1 onefile payload |
| `payload-files-v2.txt` | every file inside the v2 onefile payload |

### v2 script set

| Script | Builder | Notes |
| --- | --- | --- |
| `telnet_persist.sh` | `build_telnetd_script(port)` | unchanged from v1 |
| `aic_conf_patch.sh` | `build_aic_patch_script(entries)` | unchanged from v1 |
| `nokia_operator.sh` | `build_operator_hook_script(...)` | **new**: adds `lockdown_acs()` (TR-069/TR-369 off, ACS URL redirected, agents killed, ports 8103/5683/8883 blocked, ACS hostnames -> 127.0.0.1) |
| `r7p_port23_patch.sh` | `build_port23_removal_script()` | unchanged from v1 |
| `verify_state.sh` | `build_verify_script(port)` | **new**: TR-069 checks |
| `status.sh` | `build_state_script(port)` | **new**: read-only `STATE_*` report used by `--status` |

## Reconstructed vs. verbatim

The `.sh` files are **verbatim from the compiled constants**. The only edits
are the Nuitka interpolation points (originally resolved at install time):

- port number -> `$PORT` (default `2323`)
- operator id -> `$OPERATOR_ID` (default `FWAG`)
- paths -> `$R7P`, `$SCRIPT`, `$AIC_CONF`, `$HOOK`, `$HOOK_ENTRY`

Two `cp` lines had a single, opaque interpolation in the binary; they were
completed as backups using the filenames documented in the upstream README:

- `cp "$R7P" "$R7P.pre2323"`
- `cp "$AIC_CONF" "$AIC_CONF.bak"`

In v2 `nokia_operator.sh`, the TR-069 function is included unconditionally;
`--keep-tr069` makes the tool build the script without it. One line of
`status.sh` (`STATE_AIC_HOOK`) is truncated in the compiled constant; its
`jq` filter/path were restored from the neighbouring `STATE_AIC_LAUNCHER`
line. Everything else (comments, `iptables`/`jq`/`sed`/`cfgcli` logic,
watchdog loops) is exactly as compiled.

## Firmware

No firmware image is part of the upstream repository or its releases, so
there is nothing firmware-related to mirror here. This tool only changes
`/configs` and the config database on the device over its web UI / telnet.

## Security notice

Port 2323 is a **root shell with no password** for everyone on the LAN.
Only run this on hardware and networks you own.
