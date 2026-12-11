#!/usr/bin/env bash
# Sets up a clean machine (GitHub Actions) for scripts/run_tests.sh: a fixed Neovim release in
# ~/.local/nvim, the plugins the tests load, and two forks in ~/git.
set -euo pipefail

NVIM_VERSION=v0.13.0
NVIM_SHA256=c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0
# <owner/repo> <commit>, as in lazy-lock.json (which is not in git)
PLUGINS=(
    "nvim-lua/plenary.nvim 74b06c6c75e4eeb3108ec01852001636d85a932b"
    "echasnovski/mini.test e0ef84ad615f8348f451ee29b1d220cb93f6946c"
    "folke/lazy.nvim 306a05526ada86a7b30af95c5cc81ffba93fef97"
    "stevearc/conform.nvim a4938f667f36de219b97becb363c6d2296150ef2"
    "MunifTanjim/nui.nvim 10fc361835c856ba4233ef5ea135b919bf3dce97"
)
# Used from ~/git by the config (dev plugins)
FORKS=(
    "njhoffman/telescope.nvim a3ce38a0225ac0734c26dc9cf83b6933b2139553"
    "njhoffman/noice.nvim d92b5ebb2f8c3f67c7a640042ceb1cbf5f7af344"
)

# Some tests look for the config where Neovim does
if [ ! -e "$HOME/.config/nvim" ]; then
    mkdir -p "$HOME/.config"
    ln -s "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" "$HOME/.config/nvim"
fi

lazy="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy"

# clone <owner/repo> <commit> <dir>
clone() {
    [ -d "$3" ] && return 0
    git init -q "$3"
    git -C "$3" fetch -q --depth 1 "https://github.com/$1.git" "$2"
    git -C "$3" checkout -q FETCH_HEAD
}

if [ ! -x "$HOME/.local/nvim/bin/nvim" ]; then
    archive="$(mktemp)"
    trap 'rm -f "$archive"' EXIT
    curl -fsSL --retry 3 -o "$archive" \
        "https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-x86_64.tar.gz"
    echo "$NVIM_SHA256  $archive" | sha256sum -c --quiet
    mkdir -p "$HOME/.local/nvim"
    tar -xzf "$archive" -C "$HOME/.local/nvim" --strip-components 1
fi

mkdir -p "$lazy" "$HOME/git"
for plugin in "${PLUGINS[@]}"; do
    read -r repo commit <<<"$plugin"
    clone "$repo" "$commit" "$lazy/${repo#*/}"
done
for fork in "${FORKS[@]}"; do
    read -r repo commit <<<"$fork"
    clone "$repo" "$commit" "$HOME/git/${repo#*/}"
done
