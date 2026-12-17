#!/bin/bash
# ~/.config/waybar/scripts/battery_fixed.sh
# Capacità, stato e consumo istantaneo batteria/CPU per Waybar (custom/battery)
# Letture sysfs dirette senza fork superflui + delta RAPL zero-sleep su AC

BAT_DIR="/sys/class/power_supply/BAT0"
AC_FILE="/sys/class/power_supply/AC/online"
RAPL_FILE="/sys/class/powercap/intel-rapl:0/energy_uj"
STAT_FILE="/dev/shm/rapl_stat"

read_sysfs() {
    local val="$2"
    [[ -r "$1" ]] && read -r val < "$1"
    printf '%s' "$val"
}

cap=$(read_sysfs "$BAT_DIR/capacity" 0)
status=$(read_sysfs "$BAT_DIR/status" "Unknown")
ac=$(read_sysfs "$AC_FILE" 0)

# Icona e consumo istantaneo in base allo stato AC/Batteria
if (( ac == 1 )); then
    icon=""
    if [[ -f "$RAPL_FILE" ]]; then
        now_t=$(date +%s%N)
        new=$(sudo -n cat "$RAPL_FILE" 2>/dev/null || printf '0')

        if [[ -r "$STAT_FILE" ]]; then
            read -r old old_t < "$STAT_FILE"
            p_watt=$(awk -v n="$new" -v o="$old" -v nt="$now_t" -v ot="$old_t" 'BEGIN {
                dt = (nt - ot) / 1000000000;
                if (dt > 0.5 && n >= o) printf "%.2f", (n - o) / (dt * 1000000);
                else printf "0.00";
            }')
        else
            p_watt="0.00"
        fi
        printf '%s %s\n' "$new" "$now_t" > "$STAT_FILE"
        p_text="$p_watt W (CPU)"
    else
        p_text="AC"
    fi
else
    if   (( cap <= 10 )); then icon=""
    elif (( cap <= 30 )); then icon=""
    elif (( cap <= 60 )); then icon=""
    elif (( cap <= 90 )); then icon=""
    else                       icon=""
    fi

    if [[ -r "$BAT_DIR/power_now" ]]; then
        read -r p_now < "$BAT_DIR/power_now"
        p_watt=$(awk -v p="$p_now" 'BEGIN { printf "%.2f", p / 1000000 }')
    elif [[ -r "$BAT_DIR/voltage_now" && -r "$BAT_DIR/current_now" ]]; then
        read -r v_now < "$BAT_DIR/voltage_now"
        read -r c_now < "$BAT_DIR/current_now"
        p_watt=$(awk -v v="$v_now" -v c="$c_now" 'BEGIN { printf "%.2f", (v * c) / 1000000000000 }')
    else
        p_watt="0.00"
    fi
    p_text="$p_watt W"
fi

# Classe CSS per stato batteria
class=""
if [[ "$status" == "Charging" ]]; then
    class="charging"
elif (( cap <= 5 )); then
    class="critical"
elif (( cap <= 18 )); then
    class="warning"
fi

printf '{"text": "%s    %s%%", "tooltip": "Stato: %s | Consumo: %s", "class": "%s"}\n' \
    "$icon" "$cap" "$status" "$p_text" "$class"
