{
  description = "Neovim with my configuration and development tools";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      forEachSystem = lib.genAttrs [
        "aarch64-darwin"
        "x86_64-linux"
      ];
    in
    {
      packages = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tools = with pkgs; [
            cmake
            gcc
            git
            tree-sitter

            # Snacks, including lazygit's pager and image previews.
            delta
            fd
            imagemagick
            lazygit
            ripgrep

            # Language servers, formatters and linters.
            cargo
            clippy
            codebook
            eslint
            go
            golangci-lint
            gopls
            gotools
            libxml2.bin
            lua-language-server
            nil
            nixd
            nixfmt
            prettier
            prettierd
            ruff
            rust-analyzer
            rustc
            rustfmt
            selene
            stylua
            swiftformat
            swiftlint
            taplo
            ty
            vscode-langservers-extracted
            vtsls
          ];
          config = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./init.lua
              ./lua
              ./queries
              ./lazy-lock.json
            ];
          };
          init = pkgs.writeText "nvim-init.lua" ''
            local root = '${config}'
            local config = vim.fn.stdpath('config')
            vim.opt.rtp:remove({ config, config .. '/after' })
            vim.opt.rtp:prepend(root)
            local dir = vim.fn.stdpath('state') .. '/lazy'
            local revision = '${builtins.substring 0 16 (builtins.hashFile "sha256" ./lazy-lock.json)}'
            vim.g.nix_lazy_root = vim.fn.stdpath('data') .. '/nix-lazy/' .. revision
            local lock = dir .. '/' .. revision .. '.json'
            if not vim.uv.fs_stat(lock) then
              vim.fn.mkdir(dir, 'p')
              -- Publish a complete, writable copy only if another instance hasn't already done so.
              local tmp = lock .. '.' .. vim.fn.getpid()
              assert(vim.uv.fs_copyfile(root .. '/lazy-lock.json', tmp))
              assert(vim.uv.fs_chmod(tmp, 384)) -- 0600
              local ok, err, code = vim.uv.fs_link(tmp, lock)
              vim.uv.fs_unlink(tmp)
              assert(ok or code == 'EEXIST', err)
            end
            vim.g.nix_lazy_lockfile = lock
            dofile(root .. '/init.lua')
          '';
        in
        {
          default = pkgs.writeShellApplication {
            name = "nvim";
            runtimeInputs = tools;
            text = ''
              exec ${lib.getExe pkgs.neovim} -u ${init} "$@"
            '';
          };
        }
      );
    };
}
