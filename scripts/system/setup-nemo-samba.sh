#!/usr/bin/env bash
# Configura l'accesso Samba on-click su Nemo (GVFS-SMB + GNOME Keyring)
# per i server casalinghi ProDesk 600 (192.168.1.118) e Vorke V1 (192.168.0.8).
# Non salva nessuna password in chiaro su disco nel repository: le credenziali
# vengono inserite nel portachiavi predefinito (schema org.gnome.keyring.NetworkPassword).

set -euo pipefail

SMB_USER="${SMB_USER:-ubermensch}"
SMB_DOMAIN="${SMB_DOMAIN:-WORKGROUP}"

if ! command -v python3 >/dev/null 2>&1; then
    echo "Errore: python3 non trovato." >&2
    exit 1
fi

read -rsp "Password Samba per l'utente '${SMB_USER}' (ProDesk & Vorke): " SMB_PASS
echo ""
if [[ -z "$SMB_PASS" ]]; then
    echo "Password vuota, operazione annullata." >&2
    exit 1
fi

# Imposta il workgroup predefinito per GVFS-SMB
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.system.smb workgroup "$SMB_DOMAIN"
fi

# Salva le credenziali nel GNOME Keyring con lo schema NetworkPassword usato da gvfsd-smb
SMB_USER="$SMB_USER" SMB_DOMAIN="$SMB_DOMAIN" SMB_PASS="$SMB_PASS" python3 - <<'EOF'
import os
import gi

gi.require_version("Secret", "1")
from gi.repository import Secret

schema = Secret.get_schema(Secret.SchemaType.COMPAT_NETWORK)
user = os.environ["SMB_USER"]
domain = os.environ["SMB_DOMAIN"]
password = os.environ["SMB_PASS"]

entries = [
    # ProDesk 600 (LAN, share Home-ProDesk, Tailscale, hostname)
    ("Password for 192.168.1.118", {"protocol": "smb", "server": "192.168.1.118", "domain": domain, "user": user}),
    ("Password for home-prodesk on 192.168.1.118", {"protocol": "smb", "server": "192.168.1.118", "object": "home-prodesk", "domain": domain, "user": user}),
    ("Password for 100.116.94.86", {"protocol": "smb", "server": "100.116.94.86", "domain": domain, "user": user}),
    ("Password for prodesk600", {"protocol": "smb", "server": "prodesk600", "domain": domain, "user": user}),
    # Vorke V1 (LAN, hostname)
    ("Password for 192.168.0.8", {"protocol": "smb", "server": "192.168.0.8", "domain": domain, "user": user}),
    ("Password for vorke", {"protocol": "smb", "server": "vorke", "domain": domain, "user": user}),
]

for label, attrs in entries:
    Secret.password_store_sync(schema, attrs, Secret.COLLECTION_DEFAULT, label, password, None)
    print(f"  [+] Salvata credenziale: {label}")
EOF

echo "[+] Configurazione Samba su Nemo completata. I segnalibri PRODESK600 e VORKE ora si aprono con un clic."
