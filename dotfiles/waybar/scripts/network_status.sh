#!/bin/bash

export LC_ALL=C

# Rileva connessione VPN attiva e stato rete (WiFi / Ethernet / Disconnesso)
# Output JSON per Waybar custom/network

json_escape() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    printf '%s' "$s"
}

get_ip() {
    local ip
    ip=$(ip -4 -o addr show dev "$1" 2>/dev/null | awk '{split($4, a, "/"); print a[1]; exit}')
    if [[ -z "$ip" ]]; then
        ip=$(ip -6 -o addr show dev "$1" scope global 2>/dev/null | awk '{split($4, a, "/"); print a[1]; exit}')
    fi
    printf '%s' "$ip"
}

# 1. Rileva connessione VPN attiva
vpn_if=""
vpn_name=""
vpn_ip=""

# Prima controlla connessioni VPN/WireGuard attive in NetworkManager
while IFS=: read -r type dev name; do
    if [[ "$type" == "vpn" || "$type" == "wireguard" || "$type" == "tun" ]]; then
        vpn_name="${name//\\:/:}"
        vpn_if="$dev"
        [[ -n "$dev" && "$dev" != "--" ]] && vpn_ip=$(get_ip "$dev")
        break
    fi
done < <(nmcli -t -f TYPE,DEVICE,NAME connection show --active 2>/dev/null)

# Se non trovata in NM, controlla interfacce di rete VPN (openfortivpn, ProtonVPN, OpenVPN, WireGuard, Tailscale, ecc.)
if [[ -z "$vpn_name" ]]; then
    for path in /sys/class/net/*; do
        dev="${path##*/}"
        case "$dev" in
            ppp*|proton*|pvpn*|tun*|tap*|wg*|tailscale*|mullvad*|nordlynx*|nordtun*|surfshark*|cscotun*|utun*|ipsec*|xfrm*)
                if [[ "$dev" == tailscale* ]] && command -v tailscale >/dev/null 2>&1; then
                    tailscale status >/dev/null 2>&1 || continue
                fi
                if ip link show dev "$dev" 2>/dev/null | grep -qE "<[^>]*UP[^>]*>"; then
                    ip_addr=$(get_ip "$dev")
                    if [[ -n "$ip_addr" ]]; then
                        vpn_if="$dev"
                        vpn_ip="$ip_addr"
                        case "$dev" in
                            ppp*) vpn_name="openfortivpn ($dev)" ;;
                            proton*|pvpn*) vpn_name="ProtonVPN ($dev)" ;;
                            tailscale*) vpn_name="Tailscale ($dev)" ;;
                            wg*) vpn_name="WireGuard ($dev)" ;;
                            *) vpn_name="VPN ($dev)" ;;
                        esac
                        break
                    fi
                fi
                ;;
        esac
    done
fi

# 2. Rileva stato rete sottostante (WiFi / Ethernet)
net_type="disconnected"
net_tooltip="Nessuna connessione di rete"
net_icon="󰤮 "

eth_dev=""
wifi_dev=""
while IFS=: read -r type state dev; do
    if [[ "$state" == "connected" ]]; then
        if [[ "$type" == "ethernet" && -z "$eth_dev" ]]; then
            eth_dev="$dev"
        elif [[ "$type" == "wifi" && -z "$wifi_dev" ]]; then
            wifi_dev="$dev"
        fi
    fi
done < <(nmcli -t -f TYPE,STATE,DEVICE device status 2>/dev/null)

if [[ -n "$eth_dev" ]]; then
    eth_ip=$(get_ip "$eth_dev")
    net_type="ethernet"
    net_icon="󰈀 "
    net_tooltip="Ethernet: ${eth_dev}"$'\n'"IP: ${eth_ip:-N/A}"
elif [[ -n "$wifi_dev" ]]; then
    wifi_ip=$(get_ip "$wifi_dev")
    essid=""
    signal=""
    while IFS=: read -r active sig ssid; do
        if [[ "$active" == "yes" ]]; then
            signal="$sig"
            essid="${ssid//\\:/:}"
            break
        fi
    done < <(nmcli -t -f ACTIVE,SIGNAL,SSID dev wifi list ifname "$wifi_dev" --rescan no 2>/dev/null)

    if [[ -z "$essid" ]]; then
        essid=$(nmcli -t -f GENERAL.CONNECTION device show "$wifi_dev" 2>/dev/null | cut -d: -f2-)
    fi

    net_type="wifi"
    net_icon="󰤨 "
    if [[ -n "$signal" ]]; then
        net_tooltip="WiFi: ${essid}"$'\n'"Segnale: ${signal}%"$'\n'"IP: ${wifi_ip:-N/A}"
    else
        net_tooltip="WiFi: ${essid}"$'\n'"IP: ${wifi_ip:-N/A}"
    fi
fi

# 3. Costruisci output JSON
if [[ -n "$vpn_name" ]]; then
    tooltip="VPN: ${vpn_name}"
    [[ -n "$vpn_ip" ]] && tooltip+=$'\n'"IP VPN: ${vpn_ip}"
    if [[ "$net_type" != "disconnected" ]]; then
        tooltip+=$'\n\n'"${net_tooltip}"
    fi
    printf '{"text": "󰌾 ", "tooltip": "%s", "class": "vpn"}\n' "$(json_escape "$tooltip")"
else
    printf '{"text": "%s", "tooltip": "%s", "class": "%s"}\n' "$net_icon" "$(json_escape "$net_tooltip")" "$net_type"
fi
