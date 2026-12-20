#!/usr/bin/env bash

# Everyday desktop apps from Flathub, shared by install_all.sh and
# install_atomic_fedora.sh. ProtonVPN is handled per path (install_vpn.sh
# on traditional installs, the Flatpak on Atomic). Bitwarden and Proton Pass
# have their own scripts because their Flatpaks can't copy under niri.

APPS=(
  us.zoom.Zoom
  org.localsend.localsend_app
  org.chromium.Chromium
  com.github.PintaProject.Pinta
  org.gnome.seahorse.Application # manage gnome-keyring passwords and keys
  io.podman_desktop.PodmanDesktop # GUI for containers, pods and images
)

failed=0
for app in "${APPS[@]}"; do
  if flatpak info "$app" &>/dev/null; then
    echo "$app already installed, skipping"
  else
    flatpak_install flathub "$app" || failed=1
  fi
done
exit "$failed"
