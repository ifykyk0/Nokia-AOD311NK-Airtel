#!/bin/sh
# ===========================================================================
# Recovered verbatim from aod311_unlock_version2.exe
# (Nuitka onefile payload, compiled constant `build_port23_removal_script()`
#  from aod311nk_telnet_persist.py).
#
# Interpolation points replaced with shell variables:
#   target boot script -> $R7P (default /configs/r7p.sh)
#   Note: the compiled cp line had a single interpolation; the backup target
#   $R7P.pre2323 is inferred from the tool's documented rollback filename.
# ===========================================================================
R7P="${R7P:-/configs/r7p.sh}"

# Remove the stock port-23 telnet from the AOD311NK boot daemon.
# Installed by aod311nk_telnet_persist.py.
cp "$R7P" "$R7P.pre2323" 2>/dev/null
# comment the port-23 firewall hole and the port-23 telnetd start
sed -i 's|^\([^#].*dport 23 -j ACCEPT.*\)|#\1|' "$R7P" 2>/dev/null
sed -i 's|^\([^#].*busybox telnetd -l /bin/sh.*\)|#\1|' "$R7P" 2>/dev/null
# remove every accumulated port-23 INPUT rule (ipv4 then ipv6)
i=0
while iptables -C INPUT -p tcp --dport 23 -j ACCEPT 2>/dev/null; do
  iptables -D INPUT -p tcp --dport 23 -j ACCEPT 2>/dev/null || break
  i=$((i+1))
  [ "$i" -gt 20 ] && break
done
i=0
while ip6tables -C INPUT -p tcp --dport 23 -j ACCEPT 2>/dev/null; do
  ip6tables -D INPUT -p tcp --dport 23 -j ACCEPT 2>/dev/null || break
  i=$((i+1))
  [ "$i" -gt 20 ] && break
done
# kill the running port-23 telnetd (its cmdline has no '-p')
for d in /proc/[0-9]*; do
  c=$(tr '\0' ' ' <"$d/cmdline" 2>/dev/null)
  case "$c" in *"telnetd -l /bin/sh"*) kill "${d#/proc/}" 2>/dev/null;; esac
done
sleep 1
sync
echo PORT23_REMOVED
