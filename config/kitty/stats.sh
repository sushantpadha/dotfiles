#!/usr/bin/env bash
# Top-right pane of the cool window: live stats on the left, system specs on the right,
# split by a vertical separator. Edit freely.
set -uo pipefail
export LC_ALL=C.UTF-8

esc=$'\033'
reset="${esc}[0m"
dim="${esc}[2m"
cyan="${esc}[1;36m"
magenta="${esc}[1;35m"
LEFT_WIDTH=42

# color for a 0-100 value: green, then yellow, then red
color_for() {
    if [ "$1" -ge 85 ]; then printf '%s' "${esc}[1;31m"
    elif [ "$1" -ge 60 ]; then printf '%s' "${esc}[1;33m"
    else printf '%s' "${esc}[1;32m"
    fi
}

# bar PERCENT: 20 cells, "•" for used and "·" for free
bar() {
    local pct=$1 color filled out="" i=0
    color=$(color_for "$pct")
    filled=$((pct * 20 / 100))
    [ "$filled" -gt 20 ] && filled=20
    while [ "$i" -lt 20 ]; do
        if [ "$i" -lt "$filled" ]; then out="$out${color}•"
        else out="$out${dim}·"
        fi
        i=$((i + 1))
    done
    printf '%s%s' "$out" "$reset"
}

# line LABEL PERCENT TEXT
line() {
    printf '%s%-5s%s %s %s%s%s\n' "$cyan" "$1" "$reset" "$(bar "$2")" "$(color_for "$2")" "$3" "$reset"
}

left_lines() {
    local up cpus load cpu_pct mem_pct mem_text disk_pct disk_text temp
    up=$(uptime -p | sed 's/^up //')
    printf '%s%-5s%s %s%s%s\n' "$cyan" "up" "$reset" "$magenta" "$up" "$reset"

    cpus=$(nproc)
    load=$(cut -d' ' -f1 /proc/loadavg)
    cpu_pct=$(awk -v l="$load" -v n="$cpus" 'BEGIN { p = int(l / n * 100); if (p > 100) p = 100; print p }')
    line "cpu" "$cpu_pct" "load $load"

    mem_pct=$(awk '/^MemTotal:/ { t = $2 } /^MemAvailable:/ { a = $2 } END { print int((t - a) / t * 100) }' /proc/meminfo)
    mem_text=$(free -h | awk '/^Mem:/ { print $3 " / " $2 }')
    line "mem" "$mem_pct" "$mem_text"

    disk_pct=$(df / | awk 'NR == 2 { gsub("%", "", $5); print $5 }')
    disk_text=$(df -h / | awk 'NR == 2 { print $3 " / " $2 }')
    line "disk" "$disk_pct" "$disk_text"

    temp=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null \
        | awk '$1 > 0 && $1 > max { max = $1 } END { if (max) print int(max / 1000) }')
    if [ -n "$temp" ]; then
        line "temp" "$temp" "${temp}°C"
    fi
}

spec() {
    printf '%s%-7s%s %s\n' "$cyan" "$1" "$reset" "$2"
}

right_lines() {
    local os build cpu gpu driver cuda_driver nvcc_ver
    os=$(. /etc/os-release && echo "$PRETTY_NAME")
    build=$(uname -v | awk '{ print $1 }')
    cpu=$(lscpu | sed -n 's/^Model name: *//p')
    gpu=$(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null | head -1)
    driver=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null | head -1)
    cuda_driver=$(nvidia-smi 2>/dev/null | sed -n 's/.*CUDA Version: *\([0-9.]*\).*/\1/p')
    nvcc_ver=$(nvcc --version 2>/dev/null | sed -n 's/.*release \([0-9.]*\).*/\1/p')

    spec "host" "$(hostname)"
    spec "os" "$os"
    spec "build" "$build"
    spec "kernel" "$(uname -r)"
    spec "cpu" "${cpu:-unknown}"
    spec "ram" "$(free -h | awk '/^Mem:/ { print $2 }')"
    spec "gpu" "${gpu:-none}"
    spec "driver" "${driver:-none}"
    spec "cuda" "driver ${cuda_driver:-none} · nvcc ${nvcc_ver:-none}"
    spec "shell" "$(basename "$SHELL")"
}

# Width in screen cells, ignoring color codes
visible_len() {
    printf '%s' "$1" | sed "s/${esc}\[[0-9;]*m//g" | wc -m
}

mapfile -t L < <(left_lines)
mapfile -t R < <(right_lines)

n=${#L[@]}
[ "${#R[@]}" -gt "$n" ] && n=${#R[@]}

for ((i = 0; i < n; i++)); do
    l=${L[i]:-}
    r=${R[i]:-}
    pad=$((LEFT_WIDTH - $(visible_len "$l")))
    [ "$pad" -lt 0 ] && pad=0
    printf '%s%*s%s│%s %s\n' "$l" "$pad" "" "$dim" "$reset" "$r"
done
exit 0
