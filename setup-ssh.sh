#!/usr/bin/env zsh
set -e

# 1. Create ~/.ssh/config if missing
mkdir -p ~/.ssh
if [ ! -f ~/.ssh/config ]; then
  printf "Host *\n  AddKeysToAgent yes\n  IdentityFile ~/.ssh/id_ed25519\n" > ~/.ssh/config
fi

# 2. Fix SSH folder & key permissions
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519 ~/.ssh/config
chmod 644 ~/.ssh/id_ed25519.pub

# 3. Ensure keyring daemon & keyring-backed SSH agent are enabled
systemctl --user enable --now oo7-daemon.service
systemctl --user enable --now gcr-ssh-agent.socket

# 4. Configure session environment variable
mkdir -p ~/.config/environment.d
echo 'SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/gcr/ssh' > ~/.config/environment.d/ssh-agent.conf

# 5. Load key into oo7-daemon keyring once
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/gcr/ssh"
ssh-add ~/.ssh/id_ed25519

echo "SSH keyring setup complete! Log out and back in for full session persistence."
