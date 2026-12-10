#!/bin/sh
# ===========================================================================
# Recovered verbatim from aod311_unlock_version2.exe
# (Nuitka onefile payload, compiled constant `build_telnetd_script(port)`
#  from aod311nk_telnet_persist.py).
#
# Only the interpolation points were replaced with shell variables:
#   template's port value -> $PORT (default 2323)
#
# The tool installs this as /configs/telnet_persist.sh (mode 755); /bin/Aic
# starts it on every boot via /configs/aic_conf.json.
# ===========================================================================
PORT="${PORT:-2323}"

# Persistent telnetd on port $PORT for Nokia FastMile 5G Outdoor CPE (AOD311NK).
# Installed by aod311nk_telnet_persist.py. Started on every boot by /bin/Aic via
# /configs/aic_conf.json. /configs is a persistent UBIFS volume.
#
# This script manages ONLY the telnetd on port $PORT.

export PATH=/bin:/usr/bin:/sbin:/usr/sbin:$PATH

(
  # Kill a stale telnetd on OUR port only - a stale one holds the port, so the
  # new one cannot bind. Never match a bare 'telnetd': that would also kill the
  # stock port-23 telnetd owned by /configs/r7p.sh.
  for d in /proc/[0-9]*; do
    c=$(tr '\0' ' ' <"$d/cmdline" 2>/dev/null)
    case "$c" in *"telnetd -p $PORT"*) kill "${d#/proc/}" 2>/dev/null;; esac
  done
  sleep 1

  # Start telnetd. '-l /bin/sh' is mandatory: without it busybox serves
  # /bin/login and logins fail. setsid detaches it from the Aic shell.
  setsid /bin/busybox telnetd -p $PORT -l /bin/sh >/dev/null 2>&1 &

  # Open the LAN hole for our port only (-I so it precedes any DROP rule).
  iptables -C INPUT -p tcp --dport $PORT -j ACCEPT 2>/dev/null || \
    iptables -I INPUT 1 -p tcp --dport $PORT -j ACCEPT 2>/dev/null

  # Keep OUR listener alive. 'pidof telnetd' cannot be used here: a busybox
  # telnetd's process name is 'busybox', so pidof telnetd finds nothing.
  while true; do
    alive=""
    for d in /proc/[0-9]*; do
      c=$(tr '\0' ' ' <"$d/cmdline" 2>/dev/null)
      case "$c" in *"telnetd -p $PORT"*) alive=1; break;; esac
    done
    [ -n "$alive" ] || setsid /bin/busybox telnetd -p $PORT -l /bin/sh >/dev/null 2>&1 &
    iptables -C INPUT -p tcp --dport $PORT -j ACCEPT 2>/dev/null || \
      iptables -I INPUT 1 -p tcp --dport $PORT -j ACCEPT 2>/dev/null
    sleep 10
  done
) &
exit 0
