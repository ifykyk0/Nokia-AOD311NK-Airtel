# Nokia AOD311NK (Airtel) — Unlock tool

**`aod311_unlock_version1.exe`** unlocks the Nokia FastMile 5G Outdoor CPE (AOD311NK) in one run:

1. **Persistent root telnet** on TCP **2323** (survives reboot)
2. **Nokia-branded Web UI** (operator profile forced to the Nokia variant)
3. **Removes** the stock telnet on port **23** (unless you opt out)

Your PC must reach the device web UI (usually `https://192.168.0.1` on the LAN).

---

## Downloads (releases)

Versioned builds are published under [**Releases**](https://github.com/abhigyan17/Nokia-AOD311NK-Airtel/releases).

| Version | File | Notes |
|---------|------|--------|
| **v1.0.0** | `aod311_unlock_version1.exe` | Telnet 2323 + Nokia UI + port 23 removal |

The latest release is the recommended download. Older releases stay available for reference.

---

## Quick start (interactive)

1. Download `aod311_unlock_version1.exe` from [Releases](https://github.com/abhigyan17/Nokia-AOD311NK-Airtel/releases).
2. Run the executable.
3. Enter **device IP** (default prompt: `192.168.0.1`).
4. Enter **web UI username** (often `admin`).
5. Enter **web UI password**. Leave **blank** on factory units to use the device **serial number** as the password.
6. Wait until the tool reports success.
7. Open `https://<device-ip>/web_whw/` and **hard-refresh** the browser (**Ctrl+F5**) so cached CSS/SVG load the Nokia UI.

### Nokia Web UI (expected result)

![Nokia AOD311NK Web UI overview](docs/nokia-web-ui.png)

Connect via telnet afterward:

```text
telnet <device-ip> 2323
```

Example:

```text
telnet 192.168.0.1 2323
```

---

## Command line

```text
aod311_unlock_version1.exe --ip 192.168.0.1 --user admin --password "your_password"
```

| Option | Description |
|--------|-------------|
| `--ip IP` | Device IP (prompted if omitted) |
| `--user USER` | Web UI username (prompted if omitted) |
| `--password PW` | Web UI password (`""` = serial number) |
| `--port N` | Telnet port (default `2323`) |
| `--keep-port-23` | Do not remove stock port 23 telnet |
| `--operator-id ID` | Operator profile for Nokia UI (default `FWAG`; `none` to skip) |
| `--no-operator` | Do not change operator profile / Nokia UI |
| `--reboot-test` | Reboot device and verify port 2323 returns |
| `--no-open` | Port already open; skip web bootstrap |
| `-h`, `--help` | Show all options |

---

## After installation

- **Web UI:** `https://<ip>/web_whw/` — use **Ctrl+F5** after the tool finishes if the Nokia theme does not appear immediately.
- **Telnet:** `telnet <ip> 2323`

---

## Security

Port **2323** provides a **root shell with no login** to anyone who can reach it on the LAN. Use only on networks you control, and disable persistence when you are finished.

---

## Contact

- Discord: https://discord.gg/UZhM4gHM
- LinkedIn: https://www.linkedin.com/in/abhisheksharma1992/
- X (Twitter): https://x.com/hacksmith_abhi
- YouTube: https://www.youtube.com/@its-htz