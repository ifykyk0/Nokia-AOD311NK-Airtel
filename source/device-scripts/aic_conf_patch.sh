#!/bin/sh
# ===========================================================================
# Recovered verbatim from aod311_unlock_version1.exe
# (Nuitka onefile payload, compiled constant `build_aic_patch_script(entries)`
#  from aod311nk_telnet_persist.py).
#
# This template registers the boot hooks in /configs/aic_conf.json. The tool
# patches the *install* time copy directly; this script is the generated form.
#
# Interpolation points replaced with shell variables:
#   config path  -> $AIC_CONF (default /configs/aic_conf.json)
#   entry list   -> $ENTRIES (newline separated, quoted below)
#   Note: the compiled cp line had one interpolation; the .bak target is
#   inferred from the documented backup file /configs/aic_conf.json.bak.
# ===========================================================================
AIC_CONF="${AIC_CONF:-/configs/aic_conf.json}"

# Register the persistent boot detectors in /configs/aic_conf.json.
# Installed by aod311nk_telnet_persist.py.
cp "$AIC_CONF" "$AIC_CONF.bak" 2>/dev/null
for e in \
  "/bin/sh /configs/telnet_persist.sh" \
  "/bin/sh /configs/nokia_operator.sh"
do
  jq --arg e "$e" '
    reduce (to_entries[]) as $kv ({};
      .[$kv.key] = ($kv.value |
        if ((.Default.AICConfig.DetectorList // null) | type) == "array" then
          .Default.AICConfig.DetectorList =
            (if (.Default.AICConfig.DetectorList | index($e)) != null
             then .Default.AICConfig.DetectorList
             else (.Default.AICConfig.DetectorList + [$e])
             end)
        else . end))' "$AIC_CONF" > "$AIC_CONF.new" 2>/dev/null
  if [ -s "$AIC_CONF.new" ]; then
    mv "$AIC_CONF.new" "$AIC_CONF"
    sync
  else
    rm -f "$AIC_CONF.new"
    echo "AIC_PATCH_FAILED for $e (config left untouched)"
  fi
done
for e in \
  "/bin/sh /configs/telnet_persist.sh" \
  "/bin/sh /configs/nokia_operator.sh"
do
  echo "AIC_ENTRY[$e]=$(jq -r --arg e "$e" '[.[].Default.AICConfig.DetectorList[]?] | map(select(. == $e)) | length' "$AIC_CONF" 2>/dev/null)"
done
