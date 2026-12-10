#!/bin/sh
# ===========================================================================
# Recovered verbatim from aod311_unlock_version1.exe
# (Nuitka onefile payload, compiled constant `build_verify_script(port)`
#  from aod311nk_telnet_persist.py).
#
# Interpolation points replaced with shell variables:
#   port              -> $PORT        (default 2323)
#   /configs/r7p.sh   -> $R7P
#   telnet script     -> $SCRIPT
#   aic_conf.json     -> $AIC_CONF
#   operator hook     -> $HOOK_ENTRY
# ===========================================================================
PORT="${PORT:-2323}"
R7P="${R7P:-/configs/r7p.sh}"
SCRIPT="${SCRIPT:-/configs/telnet_persist.sh}"
AIC_CONF="${AIC_CONF:-/configs/aic_conf.json}"
HOOK_ENTRY="${HOOK_ENTRY:-/bin/sh /configs/nokia_operator.sh}"

# Report the post-install state of the AOD311NK.
echo "PROCS:"
ps aux | grep -a 'telnet[d]'
echo "PORTS:"
netstat -ltn 2>/dev/null | grep -E ":23 |:23$|:$PORT "
echo "IPT:"
iptables -S INPUT | grep -E "dport (23|$PORT) "
echo "R7P:"
grep -n 'dport 23' "$R7P" 2>/dev/null
echo "SCRIPT:"
ls -la "$SCRIPT" 2>&1
echo "AICOUNT:"
jq -r --arg e "$HOOK_ENTRY" '[.[].Default.AICConfig.DetectorList[]?] | map(select(. == $e)) | length' "$AIC_CONF" 2>/dev/null
echo "OPERATOR:"
/usr/bin/ri_host get OperatorID 2>&1
echo "BRANDING:"
ls -la /configs/colors.css /configs/logo_login.svg /configs/logo_side.svg 2>&1 | head -6
echo "VERIFY_DONE"
