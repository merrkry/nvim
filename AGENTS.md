# AGENTS.md

Neovim 0.13 is the compatibility baseline. Prefer modern Neovim APIs,
especially `vim.async` for asynchronous work.

- `mise install` sets up the toolchain.
- `mise run format` formats Lua. `mise run check` runs static checks and tests.
- `mise run dev` starts this checkout in the isolated `nvim-dev` profile.
- `mise run plugins -- <action> [name]` manages `nvim-dev` plugins headlessly.
- `mise run check-plugins` exercises the installed `nvim-dev` plugins and parsers.
