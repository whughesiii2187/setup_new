#!/usr/bin/env bash

# Sourced by install_bitwarden.sh and install_proton_pass.sh.
#
# Both apps copy through Wayland's data-control protocol, which niri hides
# from sandboxed apps, so copying from their Flatpaks does nothing. They're
# installed as native packages instead.

is_atomic() {
  [ -f /run/ostree-booted ]
}

# The Flatpak is only for Atomic images that don't ship the native app
# (darksaber does); dnf can't install onto those.
install_flatpak_fallback() {
  echo "!!  $1 isn't in this image; installing the Flatpak. Copying from it doesn't work under niri." >&2
  flatpak_install flathub "$1"
}

# install_vendor_rpm <package name> <version> <url> <sha512 in hex>
# The vendors' RPMs aren't signed and there's no dnf repo for them, so check
# the download against the SHA-512 the vendor publishes, then skip dnf's
# signature check for that one file. Rerun the calling script to update.
install_vendor_rpm() {
  local name="$1" version="$2" url="$3" sha512="$4" dir status

  if [[ -z "$version" || ! "$sha512" =~ ^[0-9a-f]{128}$ ]]; then
    echo "!!  Couldn't find a version and SHA-512 for $name" >&2
    return 1
  fi
  if [ "$(rpm -q --qf '%{VERSION}' "$name" 2>/dev/null)" = "$version" ]; then
    echo "$name $version already installed, skipping"
    return 0
  fi

  dir="$(mktemp -d)"
  curl -fsSL --proto '=https' --retry 3 -o "$dir/$name.rpm" "$url" &&
    echo "$sha512  $dir/$name.rpm" | sha512sum --check --strict &&
    sudo dnf install -y --no-gpgchecks "$dir/$name.rpm"
  status=$?
  rm -rf "$dir"
  return "$status"
}
