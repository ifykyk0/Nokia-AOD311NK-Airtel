#!/bin/sh
# ===========================================================================
# Recovered verbatim from aod311_unlock_version2.exe
# (Nuitka onefile payload, compiled constant `build_operator_hook_script(
#  operator_id, disable_tr069, ...)` from aod311nk_telnet_persist.py).
#
# v2.0.0 adds the TR-069 / TR-369 lockdown: the ACS is disabled in the config
# database, its URL is redirected, its agents are killed and its outbound
# ports and hostnames are blocked - every 60 s, forever, because the operator
# profile re-applies itself. With --keep-tr069 the tool builds the v1 version
# of this hook instead (no `lockdown_acs`).
#
# Interpolation points replaced with shell variables:
#   operator id -> $OPERATOR_ID (default FWAG)
# ===========================================================================
OPERATOR_ID="${OPERATOR_ID:-FWAG}"

# Force the operator profile so the WebUI comes up in the Nokia variant, and
# keep the operator's ACS (TR-069 / TR-369) switched off.
# Installed by aod311nk_telnet_persist.py. Runs at every boot via /bin/Aic.
#
# With the Airtel profile a running pcd service rewrites the branding
# override files in /configs about every 60 seconds, so removing them by hand
# does not hold. The profile decides whether they exist at all.
#
# 'ri_host set OperatorID $OPERATOR_ID' triggers the re-apply - the stored
# value alone is not enough - so it is issued unconditionally.
#
# The same is true of TR-069: the profile re-enables EnableCWMP and points
# ManagementServer.URL back at the operator's ACS after the boot hook has run,
# so the disable is repeated here as well.

export PATH=/bin:/usr/bin:/sbin:/usr/sbin:$PATH

# Keep the operator's ACS (TR-069 / TR-369) switched off.
#
# The operator profile re-enables EnableCWMP and points ManagementServer.URL
# back at the operator's ACS after the boot hook has run, so a one-shot
# disable does not hold. Only the values that are actually wrong are
# changed, so the config database is written once per re-apply, not once per
# pass.
lockdown_acs() {
  changed=0
  if /usr/bin/cfgcli -g InternetGatewayDevice.ManagementServer.EnableCWMP 2>/dev/null | grep -q '=true'; then
    /usr/bin/cfgcli -s InternetGatewayDevice.ManagementServer.EnableCWMP false >/dev/null 2>&1
    changed=1
  fi
  if /usr/bin/cfgcli -g InternetGatewayDevice.ManagementServer.X_ALU-COM_TR369Agent_Enable 2>/dev/null | grep -q '=true'; then
    /usr/bin/cfgcli -s InternetGatewayDevice.ManagementServer.X_ALU-COM_TR369Agent_Enable false >/dev/null 2>&1
    changed=1
  fi
  if /usr/bin/cfgcli -g InternetGatewayDevice.ManagementServer.URL 2>/dev/null | grep -q 'testacs'; then
    /usr/bin/cfgcli -s InternetGatewayDevice.ManagementServer.URL "http://127.0.0.1:8080" >/dev/null 2>&1
    changed=1
  fi
  [ "$changed" = "1" ] && /usr/bin/cfgcli --save-flash-now >/dev/null 2>&1

  # The agents respawn - /bin/start_nuspd.sh supervises nuspd, and tr_agent
  # is brought back by the profile - and the profile can put the operator's
  # ACS URL back between passes. Config values alone are therefore not
  # enough: the ACS is blocked at the network level as well.
  killall -9 nuspd tr_agent start_nuspd.sh 2>/dev/null
  for p in 8103 5683 8883; do
    iptables -S OUTPUT 2>/dev/null | grep -q -- "--dport $p -j REJECT" || \
      iptables -I OUTPUT 1 -p tcp --dport $p -j REJECT 2>/dev/null
  done
  for h in testacs.airtelbroadband.in corteca.airtelbroadband.in \
           acs.airtelbroadband.in gre.fwabng.airtelbroadband.in; do
    grep -q " $h$" /etc/hosts 2>/dev/null || echo "127.0.0.1 $h" >> /etc/hosts
  done
}

(
  # Phase 1: settle the operator profile. The operator detection and ndbd
  # come up after this hook runs, so the profile is re-applied for a while.
  i=0
  while [ "$i" -lt 24 ]; do
    /usr/bin/ri_host set OperatorID $OPERATOR_ID >/dev/null 2>&1
    lockdown_acs
    i=$((i+1))
    sleep 30
  done

  # Phase 2: keep the operator's ACS switched off permanently. The operator
  # profile can be re-applied at any time, and that would turn TR-069 back
  # on - so this never stops. The lockdown only writes to flash when a value
  # is actually wrong, so it costs nothing when nothing has changed.
  while true; do
    lockdown_acs
    sleep 60
  done
) &
exit 0
