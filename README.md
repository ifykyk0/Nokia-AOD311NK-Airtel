# Nokia AOD311NK (Airtel) — Unlock tool

**`aod311_unlock_version2.exe`** is a **standalone Windows build** (no Python install, no `pip`, no extra DLLs). It unlocks the Nokia FastMile 5G Outdoor CPE (AOD311NK) in one run:

1. **Persistent root telnet** on TCP **2323** (survives reboot)
2. **Nokia-branded Web UI** (operator profile **FWAG**)
3. **TR-069 / TR-369 (ACS) disabled** and ACS traffic blocked (unless you opt out)
4. **Stock telnet on port 23 removed** (unless you opt out)

Your PC must reach the device web UI (usually `https://192.168.0.1` on the LAN).

---

## Downloads (releases)

Versioned builds are under [**Releases**](https://github.com/abhigyan17/Nokia-AOD311NK-Airtel/releases). **Use the latest (v2.0.0).**

| Version | File | Notes |
|---------|------|--------|
| **v2.0.0** (latest) | [`aod311_unlock_version2.exe`](https://github.com/abhigyan17/Nokia-AOD311NK-Airtel/blob/main/aod311_unlock_version2.exe) | Status check, idempotent install, TR-069 off, telnet + Nokia UI + port 23 |
| **v1.0.0** | [`aod311_unlock_version1.exe`](https://github.com/abhigyan17/Nokia-AOD311NK-Airtel/releases/download/v1.0.0/aod311_unlock_version1.exe) | Earlier build: telnet 2323 + Nokia UI + port 23 removal |

**Download v2:** open the v2.0.0 [release notes](https://github.com/abhigyan17/Nokia-AOD311NK-Airtel/releases/tag/v2.0.0), or download **`aod311_unlock_version2.exe`** from the [repository root](https://github.com/abhigyan17/Nokia-AOD311NK-Airtel/blob/main/aod311_unlock_version2.exe) (Git LFS — use the **Download** button on GitHub).

---

## Quick start (interactive)

1. Download **`aod311_unlock_version2.exe`** from [Releases](https://github.com/abhigyan17/Nokia-AOD311NK-Airtel/releases/latest).
2. Run the executable.
3. Enter **device IP** (default: `192.168.0.1`).
4. Enter **web UI username** (often `admin`).
5. Enter **web UI password**. Leave **blank** to use the device **serial number** as the password.
6. Wait until the tool finishes.
7. Open `https://<device-ip>/web_whw/` and **hard-refresh** (**Ctrl+F5**) for the Nokia UI.

### Nokia Web UI (expected result)

![Nokia AOD311NK Web UI overview](docs/nokia-web-ui.png)

---

## One command (recommended)

**Command Prompt** (line continuation with `^`):

```text
aod311_unlock_version2.exe ^
  --ip 192.168.0.1 --user admin --password "YOURPASSWORD" --operator-id FWAG
```

**PowerShell** (one line, or use backtick `` ` `` for continuation):

```text
aod311_unlock_version2.exe --ip 192.168.0.1 --user admin --password "YOURPASSWORD" --operator-id FWAG
```

---

## Flags

| Flag | Default | What it does |
|------|---------|----------------|
| `--ip` | prompted | Device IP |
| `--user` | prompted | Web UI username (`admin`) |
| `--password` | prompted | Web UI password (blank → serial number) |
| `--port` | `2323` | Telnet port |
| `--operator-id` | `FWAG` | Operator profile for Nokia UI (`none` skips it) |
| `--no-operator` | off | Do not touch operator profile |
| `--keep-tr069` | off | Leave operator ACS (TR-069/TR-369) enabled |
| `--keep-port-23` | off | Leave stock port-23 telnet alone |
| `--no-open` | off | Port 2323 already open; skip bootstrap |
| `--status` | off | Print state and exit; change nothing |
| `--reboot-test` | off | Reboot device and prove telnet returns |
| `-h`, `--help` | | Show all options |

---

## Normal use

**1. Check first (no changes):**

```text
aod311_unlock_version2.exe --ip 192.168.0.1 --user admin --password "PW" --status
```

**2. Apply (safe to re-run — skips what is already done):**

```text
aod311_unlock_version2.exe --ip 192.168.0.1 --user admin --password "PW"
```

**3. Prove persistence after reboot** (drops 5G link ~1–2 minutes):

```text
aod311_unlock_version2.exe --ip 192.168.0.1 --user admin --password "PW" --reboot-test
```

**4. Log in:**

```text
telnet 192.168.0.1 2323
```

Root shell, no password.

---

## What it does on the device

| Path | Role |
|------|------|
| `/configs/telnet_persist.sh` | Telnetd launcher + watchdog (`755`) |
| `/configs/nokia_operator.sh` | Re-applies **FWAG**, keeps TR-069 off |
| `/configs/aic_conf.json` | Both hooks in product sections → run every boot |
| `/configs/r7p.sh` | Port-23 telnet + firewall commented (backup: `r7p.sh.pre2323`) |
| `/configs/config_encryption.cfg` | `EnableCWMP=false`, `TR369Agent_Enable=false`, ACS URL → `127.0.0.1:8080` |

---

## Verify it worked

On the device via telnet:

```text
telnet 192.168.0.1 2323
```

Then:

```text
ps aux | grep telnetd
/usr/bin/ri_host get OperatorID
ls /configs/colors.css
```

- One `telnetd` on **2323**
- `OperatorID` → **FWAG**
- `No such file` on `colors.css` → Nokia UI branding path

From your PC:

```text
aod311_unlock_version2.exe --ip 192.168.0.1 --user admin --password "PW" --status
```

---

## Rollback

```text
telnet 192.168.0.1 2323
cp /configs/r7p.sh.pre2323 /configs/r7p.sh
rm -f /configs/telnet_persist.sh /configs/nokia_operator.sh
```

Remove both hook entries from `/configs/aic_conf.json`, or restore `/configs/aic_conf.json.bak` (created by the tool).

Port 23 returns on next boot after restoring `r7p.sh`. If AIC still points at deleted scripts, clean `aic_conf.json` or reboot after restore.

---

## Gotchas

- The tool **does not reboot** unless you pass `--reboot-test`. Your 5G link stays up during a normal run.
- **Re-running is safe** — state is checked; already-done steps are skipped.
- **Factory reset** wipes `/configs` — run the tool again afterward.
- **TR-069 toggle in the WebUI** may stay greyed out; FWAG locks it for admin. ACS is off at config and network level regardless.

---

## Security

Port **2323** is a **root shell with no login** for anyone on the LAN. Use only on networks you control.

---

## Mirror / recovery notes

This repository mirrors **abhigyan17/Nokia-AOD311NK-Airtel** (all history, tags
and releases) and adds:

- [`binaries/`](binaries/) - v1 and the early build as real files, with hashes
- `aod311_unlock_version2.exe` - the upstream LFS pointer materialized as a
  real executable
- [`source/`](source/) - recovered device scripts (v1 + v2), CLI text and
  payload file lists, extracted from the Nuitka onefile binaries
- [`tools/extract_nuitka_onefile.py`](tools/extract_nuitka_onefile.py) -
  extractor for the onefile payload

The upstream project does not publish Python source, and no firmware image
was ever part of it. See [`source/README.md`](source/README.md) for details.

---

## Contact

- Discord: https://discord.gg/UZhM4gHM
- LinkedIn: https://www.linkedin.com/in/abhisheksharma1992/
- X (Twitter): https://x.com/hacksmith_abhi
- YouTube: https://www.youtube.com/@its-htz