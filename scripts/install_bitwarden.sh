#!/usr/bin/env bash

. ./vendor_rpm.sh

install_bitwarden_rpm() {
  local yml version sha512
  yml="$(curl -fsSL --proto '=https' --retry 3 https://artifacts.bitwarden.com/desktop/latest-linux.yml)" || return 1
  version="$(awk '$1 == "version:" { print $2; exit }' <<<"$yml")"
  # Published as base64; sha512sum wants hex
  sha512="$(awk -v rpm="Bitwarden-$version-x86_64.rpm" '
    $1 == "-" && $2 == "url:" { found = ($3 == rpm) }
    found && $1 == "sha512:" { print $2; exit }
  ' <<<"$yml" | base64 -d | od -An -v -tx1 | tr -d ' \n')"
  install_vendor_rpm bitwarden "$version" \
    "https://bitwarden.com/download/?app=desktop&platform=linux&variant=rpm" "$sha512"
}

if is_atomic; then
  command -v bitwarden &>/dev/null || install_flatpak_fallback com.bitwarden.desktop || exit 1
elif command -v yay &>/dev/null; then
  yay -S --noconfirm --needed bitwarden || exit 1
elif command -v dnf &>/dev/null; then
  install_bitwarden_rpm || exit 1
fi

./setup_bitwarden_ssh.sh
