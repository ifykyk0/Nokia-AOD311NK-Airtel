#!/bin/sh
# ===========================================================================
# Recovered verbatim from aod311_unlock_version1.exe
# (Nuitka onefile payload, compiled constant `build_operator_hook_script(operator_id)`
#  from aod311nk_telnet_persist.py).
#
# Only the interpolation point was replaced:
#   template's operator id -> $OPERATOR_ID (default FWAG)
#
# The tool installs this as /configs/nokia_operator.sh (mode 755) and registers
# it in /configs/aic_conf.json so /bin/Aic runs it on every boot.
# ===========================================================================
OPERATOR_ID="${OPERATOR_ID:-FWAG}"

# Force the operator profile so the WebUI comes up in the Nokia variant.
# Installed by aod311nk_telnet_persist.py. Runs at every boot via /bin/Aic.
#
# With the Airtel profile a running pcd service rewrites the branding
# override files in /configs about every 60 seconds, so removing them by hand
# does not hold. The profile decides whether they exist at all.
#
# 'ri_host set OperatorID $OPERATOR_ID' triggers the re-apply - the stored
# value alone is not enough - so it is issued unconditionally.

export PATH=/bin:/usr/bin:/sbin:/usr/sbin:$PATH

(
  i=0
  while [ "$i" -lt 24 ]; do
    /usr/bin/ri_host set OperatorID $OPERATOR_ID >/dev/null 2>&1
    i=$((i+1))
    sleep 30
  done
) &
exit 0
