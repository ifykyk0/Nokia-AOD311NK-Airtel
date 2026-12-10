#!/bin/sh
# ===========================================================================
# Recovered verbatim from aod311_unlock_version2.exe
# (Nuitka onefile payload, compiled constant `build_state_script(port)`
#  from aod311nk_telnet_persist.py; new in v2.0.0, backs `--status`).
#
# Read-only: it prints STATE_* keys that the Python side parses.
#
# Interpolation points replaced with shell variables:
#   port              -> $PORT        (default 2323)
#   telnet script     -> $SCRIPT
#   operator hook     -> $HOOK
#   aic_conf.json     -> $AIC_CONF
#   /configs/r7p.sh   -> $R7P
#
# Note: in the compiled constant the STATE_AIC_HOOK line is truncated after
# the `jq --arg e` expression; its jq filter/path were restored from the
# STATE_AIC_LAUNCHER line directly above it.
# ===========================================================================
PORT="${PORT:-2323}"
SCRIPT="${SCRIPT:-/configs/telnet_persist.sh}"
HOOK="${HOOK:-/configs/nokia_operator.sh}"
AIC_CONF="${AIC_CONF:-/configs/aic_conf.json}"
R7P="${R7P:-/configs/r7p.sh}"

# Report the current state of the AOD311NK. Read-only.
export PATH=/bin:/usr/bin:/sbin:/usr/sbin:$PATH
echo "STATE_TELNETD=$(ps aux | grep -a "telnetd -p $PORT" | grep -v grep | wc -l)"
echo "STATE_LISTEN=$(netstat -ln 2>/dev/null | grep -c ":$PORT ")"
echo "STATE_LISTEN_23=$(netstat -ln 2>/dev/null | grep -c ':23 ')"
echo "STATE_LAUNCHER_MD5=$(md5sum "$SCRIPT" 2>/dev/null | awk '{print $1}')"
echo "STATE_HOOK_MD5=$(md5sum "$HOOK" 2>/dev/null | awk '{print $1}')"
echo "STATE_AIC_LAUNCHER=$(jq -r --arg e "/bin/sh $SCRIPT" '[.[].Default.AICConfig.DetectorList[]?] | map(select(. == $e)) | length' "$AIC_CONF" 2>/dev/null)"
echo "STATE_AIC_HOOK=$(jq -r --arg e "/bin/sh $HOOK" '[.[].Default.AICConfig.DetectorList[]?] | map(select(. == $e)) | length' "$AIC_CONF" 2>/dev/null)"
echo "STATE_OPERATOR_ID=$(/usr/bin/ri_host get OperatorID 2>/dev/null | tail -1 | sed 's/.*: *//')"
echo "STATE_BRANDING_MISSING=$(ls /configs/colors.css /configs/logo_login.svg /configs/logo_side.svg 2>&1 | grep -c 'No such file')"
echo "STATE_CWMP=$(/usr/bin/cfgcli -g InternetGatewayDevice.ManagementServer.EnableCWMP 2>/dev/null | tail -1 | sed 's/.*=//')"
echo "STATE_TR369=$(/usr/bin/cfgcli -g InternetGatewayDevice.ManagementServer.X_ALU-COM_TR369Agent_Enable 2>/dev/null | tail -1 | sed 's/.*=//')"
echo "STATE_ACS_URL=$(/usr/bin/cfgcli -g InternetGatewayDevice.ManagementServer.URL 2>/dev/null | tail -1 | sed 's/.*=//')"
echo "STATE_ACS_PORTS=$(iptables -S OUTPUT 2>/dev/null | grep -cE 'dport (8103|5683|8883)')"
echo "STATE_PORT23_RULES=$(iptables -S INPUT 2>/dev/null | grep -cE 'dport 23 ')"
echo "STATE_2323_RULES=$(iptables -S INPUT 2>/dev/null | grep -cE 'dport $PORT ')"
echo "STATE_PORT23_LINES=$(grep -cE '^[^#].*(dport 23 -j ACCEPT|busybox telnetd -l /bin/sh)' "$R7P" 2>/dev/null)"
