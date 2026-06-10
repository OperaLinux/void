#!/usr/bin/env bash
set -euo pipefail

cols="$(tput cols 2>/dev/null || printf 80)"
rows="$(tput lines 2>/dev/null || printf 24)"
x=$((cols / 2))
y=$((rows / 2))
dx=1
dy=0
chars=('|' '-' '+' '+')
trap 'tput cnorm 2>/dev/null || true; printf "\n"' EXIT
tput civis 2>/dev/null || true
clear

while :; do
    printf '\033[%s;%sH%s' "$y" "$x" "${chars[RANDOM % ${#chars[@]}]}"
    case $((RANDOM % 6)) in
        0) dx=1; dy=0 ;;
        1) dx=-1; dy=0 ;;
        2) dx=0; dy=1 ;;
        3) dx=0; dy=-1 ;;
    esac
    x=$((x + dx))
    y=$((y + dy))
    (( x < 1 )) && x=1
    (( y < 1 )) && y=1
    (( x > cols )) && x="$cols"
    (( y > rows )) && y="$rows"
    sleep 0.03
done
