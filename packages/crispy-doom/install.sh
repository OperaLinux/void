#!/usr/bin/env bash
set -euo pipefail

package="crispy-doom"

install_with_yay() {
    command -v yay >/dev/null 2>&1 || return 1

    if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
        if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]] && command -v sudo >/dev/null 2>&1; then
            sudo -u "$SUDO_USER" yay -S --needed --noconfirm "$package"
            return 0
        fi
        printf 'yay cannot run as root. Run violin through sudo from a normal user, or install %s manually.\n' "$package" >&2
        return 1
    fi

    yay -S --needed --noconfirm "$package"
}

if pacman -Q "$package" >/dev/null 2>&1; then
    printf '%s is already installed.\n' "$package"
    exit 0
fi

if pacman -Si "$package" >/dev/null 2>&1; then
    pacman -S --needed --noconfirm "$package"
    exit 0
fi

if install_with_yay; then
    exit 0
fi

printf '%s was not found in pacman repositories and AUR fallback could not be used.\n' "$package" >&2
exit 1
