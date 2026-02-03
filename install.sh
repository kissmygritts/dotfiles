#!/usr/bin/env bash

DOTFILES_DIR="$HOME/dotfiles"
BIN_DIR="$HOME/.local/bin"

# Create bin directory if it doesn't exist
mkdir -p "$BIN_DIR"

# Symlink all scripts
for script in "$DOTFILES_DIR"/bin/*; do
    script_name=$(basename "$script")
    ln -sf "$script" "$BIN_DIR/$script_name"
    echo "Linked $script_name"
done

# Add to PATH if not already there
SHELL_RC="$HOME/.zshrc"
if ! grep -q '.local/bin' "$SHELL_RC"; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_RC"
    echo "Added ~/.local/bin to PATH in $SHELL_RC"
fi

echo "Done! Run 'source $SHELL_RC' or restart your shell"
