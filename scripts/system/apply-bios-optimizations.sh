#!/usr/bin/env bash
# Applica le ottimizzazioni BIOS/UEFI per Lenovo ThinkPad X280 tramite think_lmi
# Richiede privilegi di root; le modifiche diventano effettive al riavvio successivo.

set -euo pipefail

BASE="/sys/class/firmware-attributes/thinklmi/attributes"

if [[ $EUID -ne 0 ]]; then
  echo "Errore: eseguire come root (sudo $0)" >&2
  exit 1
fi

if [[ ! -d "$BASE" ]]; then
  echo "Errore: interfaccia $BASE non trovata (modulo think_lmi non caricato?)" >&2
  exit 1
fi

declare -A SETTINGS=(
  [AMTControl]="Disable"
  [AlwaysOnUSB]="Disable"
  [TotalGraphicsMemory]="256MB"
  [PreBootForThunderboltDevice]="Disable"
  [NfcAccess]="Disable"
  [SmartCardSlotAccess]="Disable"
  [VTdFeature]="Disable"
  [SecureRollBackPrevention]="Enable"
  [BootDeviceListF12Option]="Enable"
)

for attr in \
  AMTControl \
  AlwaysOnUSB \
  TotalGraphicsMemory \
  PreBootForThunderboltDevice \
  NfcAccess \
  SmartCardSlotAccess \
  VTdFeature \
  SecureRollBackPrevention \
  BootDeviceListF12Option
do
  val="${SETTINGS[$attr]}"
  target="$BASE/$attr/current_value"
  if [[ -w "$target" ]]; then
    echo "$val" > "$target"
    printf "  [OK] %-30s = %s\n" "$attr" "$(tr -d '\0' < "$target")"
  else
    printf "  [SKIP] %-28s (attributo non trovato o non scrivibile)\n" "$attr"
  fi
done

echo ""
echo "pending_reboot: $(cat "$BASE/pending_reboot" 2>/dev/null || echo unknown)"
echo "Riavvia il sistema per rendere effettive le modifiche al BIOS."
