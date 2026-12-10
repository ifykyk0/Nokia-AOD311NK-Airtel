# Nokia AOD311NK (Airtel) — Persistent telnet

`aod311_telnet.exe` enables a **root telnet session on TCP port 2323** on the Nokia FastMile 5G Outdoor CPE (AOD311NK) and keeps it **enabled after every reboot**. By default it also **removes** the stock telnet on port **23**.

Your PC must reach the device web UI (usually `https://192.168.0.1` on the LAN).

---

## Quick start (interactive)

1. Download and run `aod311_telnet.exe`.
2. Enter **device IP** (default prompt: `192.168.0.1`).
3. Enter **web UI username** (often `admin`).
4. Enter **web UI password**. Leave **blank** on factory units to use the device **serial number** as the password.
5. Wait until the tool reports success.

Connect afterward:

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
aod311_telnet.exe --ip 192.168.0.1 --user admin --password "your_password"
```

Use the serial as password (empty string):

```text
aod311_telnet.exe --ip 192.168.0.1 --user admin --password ""
```

| Option | Description |
|--------|-------------|
| `--ip IP` | Device IP (prompted if omitted) |
| `--user USER` | Web UI username (prompted if omitted) |
| `--password PW` | Web UI password (`""` = serial number) |
| `--port N` | Telnet port (default `2323`) |
| `--keep-port-23` | Do not remove stock port 23 telnet |
| `--reboot-test` | Reboot device and verify port 2323 returns |
| `--no-open` | Port already open; skip web bootstrap |
| `-h`, `--help` | Show all options |

---

## After installation

- **Telnet:** `telnet <ip> 2323`
- **Rollback port 23** (on the device, via telnet):  
  `cp /configs/r7p.sh.pre2323 /configs/r7p.sh`

---

## Security

Port **2323** provides a **root shell with no login** to anyone who can reach it on the LAN. Use only on networks you control, and disable persistence when you are finished.