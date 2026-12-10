# Source / payload recovery notes

The upstream repository (**abhigyan17/Nokia-AOD311NK-Airtel**) does **not**
publish any source code. At the time of mirroring it contains only:

```
README.md
docs/nokia-web-ui.png
```

plus one GitHub Release (`v1.0.0`) with a Windows executable, and older
binaries that only exist in git history (`aod311_telnet.exe`,
`aod311_unlock_version1.exe`).

This folder documents what is inside that executable and recovers the
device-side scripts that the tool installs on the Nokia AOD311NK.

## What the executable is

`aod311_unlock_version1.exe` (17,201,664 bytes,
SHA-256 `c78022cc699a715a364ed1befc21374751b826f55a5094ce1696822c122cc034`)
is a **Nuitka `--onefile` build** of a Python 3.12 program:

- source module name: `aod311nk_telnet_persist.py`
- compiled main module: `aod311nk_telnet_persist.dll` (46.7 MB)
- payload: 31 files / 74,619,919 bytes, Zstandard-compressed
- bundled libs: `python312.dll`, `requests`/`urllib3`/`certifi`,
  `cryptography` (Rust bindings), `bcrypt`, `zstandard`, `wmi`

Nuitka translates Python to C and compiles it, so **the original `.py` file
cannot be reconstructed**. What *is* recoverable - and what this folder
contains - are the embedded string constants, the module/function/class
layout, and the generated device scripts, which are stored as plain text
inside the compiled module.

The full payload can be reproduced with
[`../tools/extract_nuitka_onefile.py`](../tools/extract_nuitka_onefile.py):

```
pip install zstandard
python tools/extract_nuitka_onefile.py binaries/aod311_unlock_version1.exe extracted/
```

## Contents

| Path | What it is |
| --- | --- |
| `device-scripts/telnet_persist.sh` | `build_telnetd_script(port)` - persistent root telnetd on 2323 + watchdog |
| `device-scripts/nokia_operator.sh` | `build_operator_hook_script(operator_id)` - forces the Nokia profile (FWAG) every boot |
| `device-scripts/aic_conf_patch.sh` | `build_aic_patch_script(entries)` - registers the hooks in `/configs/aic_conf.json` with `jq` |
| `device-scripts/r7p_port23_patch.sh` | `build_port23_removal_script()` - comments out / disables stock port-23 telnet |
| `device-scripts/verify_state.sh` | `build_verify_script(port)` - post-install state report |
| `recovered/cli-v1.txt` | CLI arguments, prompts and runtime messages |
| `recovered/device-commands.txt` | paths and shell commands used on the device |
| `recovered/network-and-config.txt` | CGI endpoints, JSON keys, APN/branding constants |
| `recovered/symbols.txt` | module functions, classes and call flow |
| `payload-files.txt` | every file inside the onefile payload |

## Reconstructed vs. verbatim

The five `.sh` files are **verbatim from the compiled constants**. The only
edits are the Nuitka interpolation points (originally resolved at install
time):

- port number -> `$PORT` (default `2323`)
- operator id -> `$OPERATOR_ID` (default `FWAG`)
- paths -> `$R7P`, `$SCRIPT`, `$AIC_CONF`, `$HOOK_ENTRY`

Two `cp` lines had a single, opaque interpolation in the binary; they were
completed as backups using the filenames documented in the upstream README:

- `cp "$R7P" "$R7P.pre2323"`
- `cp "$AIC_CONF" "$AIC_CONF.bak"`

Everything else (comments, `iptables`/`jq`/`sed` logic, watchdog loop) is
exactly as compiled.

## v1.0.0 vs. v2.0.0

The recovered CLI matches **v1.0.0** (`--ip`, `--user`, `--password`,
`--port`, `--keep-port-23`, `--operator-id`, `--no-operator`,
`--reboot-test`, `--no-open`). The README at the tip of the repo documents
**v2.0.0**, which adds `--status`, `--keep-tr069`, TR-069/TR-369 disabling
and is not present in this release (no v2.0.0 artifact exists upstream).

## Firmware

No firmware image is part of the upstream repository or its releases, so
there is nothing firmware-related to mirror here. This tool only changes
`/configs` on the device over its web UI / telnet.

## Security notice

Port 2323 is a **root shell with no password** for everyone on the LAN.
Only run this on hardware and networks you own.
