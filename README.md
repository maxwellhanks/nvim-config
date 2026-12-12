# nvim-config

Personal Neovim configuration built on [lazy.nvim](https://github.com/folke/lazy.nvim), themed with [Oxocarbon](https://github.com/nyoom-engineering/oxocarbon.nvim).

<img width="1863" height="482" alt="image" src="https://github.com/user-attachments/assets/fe362095-d0f9-416d-8801-dbf5009bf9af" />

- **UI:** nvim-tree (file tree), bufferline (tabs with diagnostics), lualine + nvim-navic (statusline with breadcrumbs), indent-blankline
- **LSP:** clangd (C/C++) and rust-analyzer (Rust) via Neovim's built-in `vim.lsp.config`, with inlay hints
- **Portable:** works on macOS, Linux and Windows; language servers are only enabled if installed

## Requirements

- **Neovim ≥ 0.11**
- **git**
- **A Nerd Font** set as your terminal font (icons and powerline separators won't render without one)
- *Optional:* `clangd` and `rust-analyzer`

### Installing the requirements

| OS | Neovim | Nerd Font | Language servers |
|---|---|---|---|
| macOS | `brew install neovim` | `brew install --cask font-jetbrains-mono-nerd-font` | clangd ships with Xcode CLT; `rustup component add rust-analyzer` |
| Arch | `sudo pacman -S neovim` | `sudo pacman -S ttf-jetbrains-mono-nerd` | `sudo pacman -S clang rust-analyzer` |
| Debian / Ubuntu | [Release tarball](https://github.com/neovim/neovim/releases) (apt is usually too old) | Download from [nerdfonts.com](https://www.nerdfonts.com/) | `sudo apt install clangd`; `rustup component add rust-analyzer` |
| Windows | `winget install Neovim.Neovim` and `winget install Git.Git` | Download from [nerdfonts.com](https://www.nerdfonts.com/) | `winget install LLVM.LLVM`; `rustup component add rust-analyzer` |

> Using Ghostty? It bundles JetBrains Mono with Nerd Font symbols, so no separate font install is needed there.

## Install

**macOS / Linux**

```sh
# back up any existing config
[ -d ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak

git clone https://github.com/maxwellhanks/nvim-config.git ~/.config/nvim
nvim
```

**Windows (PowerShell)**

```powershell
if (Test-Path $env:LOCALAPPDATA\nvim) { Move-Item $env:LOCALAPPDATA\nvim $env:LOCALAPPDATA\nvim.bak }

git clone https://github.com/maxwellhanks/nvim-config.git $env:LOCALAPPDATA\nvim
nvim
```

On first launch lazy.nvim bootstraps itself and installs every plugin, pinned to the commits in `lazy-lock.json`. Wait for it to finish, then restart Neovim.

**Try it without replacing your current config**

```sh
git clone https://github.com/maxwellhanks/nvim-config.git ~/.config/nvim-maxwell
NVIM_APPNAME=nvim-maxwell nvim
```

## Verify

- `:Lazy` shows all plugins installed with no errors
- `:checkhealth vim.lsp` shows clangd / rust-analyzer found (if installed)
- Icons look like boxes or question marks? Your terminal isn't using a Nerd Font

## Keymaps

Leader is `<Space>`.

| Key | Action |
|---|---|
| `<leader>e` | Toggle file tree |
| `<leader>E` | Reveal current file in tree |
| `<S-l>` / `<S-h>` | Next / previous buffer |

## Terminal theme (optional): Ghostty + Oxocarbon

`extras/ghostty/` contains a matching Oxocarbon terminal theme and a minimal config.
Neovim doesn't need it (editor colours come from oxocarbon.nvim), but it keeps `:terminal` buffers and your shell visually consistent.

```sh
mkdir -p ~/.config/ghostty/themes
cp extras/ghostty/themes/oxocarbon ~/.config/ghostty/themes/oxocarbon

# back up your existing Ghostty config first if you have one
cp extras/ghostty/config.ghostty ~/.config/ghostty/config.ghostty
```

Reload Ghostty with `Ctrl+Shift+,` (`Cmd+Shift+,` on macOS). Ghostty is available on macOS and Linux. Older Ghostty versions name the config file `config` instead of `config.ghostty`.

## Customising

**Add a language server.** Define it with `vim.lsp.config(...)`, then add it to the `servers` table near the bottom of `init.lua` (name → executable). It's only enabled when that executable is on your `PATH`.

**Change the colourscheme.** Edit the `pcall(vim.cmd.colorscheme, "oxocarbon")` line. The `pcall` means a failed first-time plugin install won't break startup.

**Format `init.lua`.** A `.stylua.toml` is included, so `stylua init.lua` keeps the style consistent.

## Repository layout

```
.
├── init.lua                       # entire Neovim config
├── lazy-lock.json                 # pinned plugin versions
├── .stylua.toml                   # formatter settings
└── extras/
    └── ghostty/
        ├── config.ghostty         # minimal Ghostty config
        └── themes/oxocarbon       # Ghostty Oxocarbon theme
```
