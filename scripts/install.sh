#!/bin/zsh
# Builds fixaudio and installs it to ~/.local/bin.
# Usage: ./scripts/install.sh [--shortcut]
#   --shortcut  also put a double-clickable "Fix Monitor Audio" file on the Desktop
set -e

repo="${0:A:h:h}"
bin_dir="$HOME/.local/bin"

if ! command -v swift >/dev/null 2>&1; then
  echo "Swift is not installed. Run: xcode-select --install" >&2
  exit 1
fi

echo "Building..."
swift build -c release --package-path "$repo"

mkdir -p "$bin_dir"
cp "$repo/.build/release/fixaudio" "$bin_dir/fixaudio"
echo "Installed $bin_dir/fixaudio"

if [[ "$1" == "--shortcut" ]]; then
  cp "$repo/scripts/Fix Monitor Audio.command" "$HOME/Desktop/"
  chmod +x "$HOME/Desktop/Fix Monitor Audio.command"
  echo "Added shortcut: ~/Desktop/Fix Monitor Audio.command"
fi

case ":$PATH:" in
  *":$bin_dir:"*) echo "Run it with: fixaudio" ;;
  *)
    echo
    echo "$bin_dir is not on your PATH. Add it with:"
    echo "  echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.zshrc && source ~/.zshrc"
    ;;
esac
