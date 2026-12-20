#!/usr/bin/env bash

. ./vendor_rpm.sh

install_proton_pass_rpm() {
  local json version url sha512
  sudo dnf install -y jq || return 1
  json="$(curl -fsSL --proto '=https' --retry 3 https://proton.me/download/PassDesktop/linux/x64/version.json)" || return 1
  # The newest stable release that has finished its gradual rollout
  read -r version url sha512 < <(jq -r '
    [.Releases[] | select(.CategoryName == "Stable" and .RolloutPercentage == 1)][0]
    | .Version as $v | .File[] | select(.Url | endswith(".rpm"))
    | "\($v) \(.Url) \(.Sha512CheckSum)"
  ' <<<"$json")
  install_vendor_rpm proton-pass "$version" "$url" "$sha512"
}

if is_atomic; then
  command -v proton-pass &>/dev/null || install_flatpak_fallback me.proton.Pass || exit 1
elif command -v yay &>/dev/null; then
  yay -S --noconfirm --needed proton-pass-bin || exit 1
elif command -v dnf &>/dev/null; then
  install_proton_pass_rpm || exit 1
fi
