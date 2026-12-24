set positional-arguments

appname := env("NVIM_APPNAME", "nvim-test")
export NVIM_APPNAME := appname
flake := justfile_directory()

# Run this repository's Neovim via Nix (isolated NVIM_APPNAME by default)
[no-cd]
run *args: _check-untracked
    @exec nix run {{quote(flake)}} -- "$@"

# Build the Nix package and print its store path
build: _check-untracked
    nix build {{quote(flake)}} --no-link --print-out-paths

# Run headless UI tests against this repository's Nix package
test: _check-untracked
    @nix run {{quote(flake)}} -- --headless -n \
      '+lua for _, p in ipairs(require("lazy").plugins()) do if not p._.installed then require("lazy").restore({ wait = true, show = false }) break end end' \
      '+luafile tests/theme_ui.lua' \
      +qa!

# Remove isolated state, data, and cache for the test profile
clean:
    #!/usr/bin/env sh
    set -eu
    case "$NVIM_APPNAME" in
      "" | "nvim" | */* | .*)
        printf "Refusing to clean profile '%s'\n" "$NVIM_APPNAME" >&2
        exit 1
        ;;
    esac
    rm -rf \
      "${XDG_DATA_HOME:-$HOME/.local/share}/$NVIM_APPNAME" \
      "${XDG_STATE_HOME:-$HOME/.local/state}/$NVIM_APPNAME" \
      "${XDG_CACHE_HOME:-$HOME/.cache}/$NVIM_APPNAME"

[private]
_check-untracked:
    #!/usr/bin/env sh
    set -eu
    untracked="$(git -C {{quote(flake)}} ls-files --others --exclude-standard -- init.lua lua queries lazy-lock.json)"
    if [ -n "$untracked" ]; then
      printf 'warning: untracked config files are ignored by Nix (run `git add -N` to include):\n%s\n' "$untracked" >&2
    fi
