#!/usr/bin/env bash

# Bitwarden's SSH agent creates a socket that the app and ssh/git both need
# to agree on the path to. The native app uses its default path in $HOME; the
# Flatpak can only write inside its own data dir, so use that when it's the
# only one installed. environment.d is shell-agnostic (picked up by
# systemd --user for terminals and GUI apps alike).
# It expands ${HOME} but not %h, so ${HOME} is written to the file literally.
if ! command -v bitwarden &>/dev/null && flatpak info com.bitwarden.desktop &>/dev/null; then
  SOCK='${HOME}/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock'
else
  SOCK='${HOME}/.bitwarden-ssh-agent.sock'
fi

mkdir -p ~/.config/environment.d
cat >~/.config/environment.d/bitwarden-ssh-agent.conf <<EOF
BITWARDEN_SSH_AUTH_SOCK=$SOCK
SSH_AUTH_SOCK=$SOCK
EOF

echo -e "\033[33mEnable \"SSH agent\" in Bitwarden's own Settings to finish SSH agent setup (can't be scripted), then log out and back in.\033[0m"
