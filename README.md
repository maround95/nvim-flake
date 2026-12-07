# mvim

Nix-managed Neovim: Nix owns packages and versions; Lua and Lazy own runtime behavior.

## Packages

Wrappers: `mvim`, `mvim-nightly`, `mvim-scrollback`. Each has a standalone package
for x86_64-linux and aarch64-darwin; the default is `mvim`. `mvim-diff` launches
the configured stable editor's store path.

```sh
nix run .#mvim
nix run .#mvim-nightly
nix run .#mvim-diff -- LEFT RIGHT
```

## Host configuration

```nix
inputs.mvim.wrappers.mvim.wrap {
  pkgs = hostPkgs;
  features.debugging.enable = false;
  envDefault.MVIM_COLORSCHEME = "dayfox";
  navigation.left = "/path/to/nav-left";
  navigation.right = "/path/to/nav-right";
  specs.host-config.data = ./editor-extra;
  info.extraLazySpecs = [ { import = "host.plugins"; } ];
}
```

`packageOverrides = [ (final: prev: { ... }) ];` extends a private package set,
not host `pkgs`. Extend `vimPlugins` with its nested `.extend`; required patched
components must retain their fixes. Arbitrarily old host nixpkgs is not guaranteed.
Host Lazy imports come last and compose through ordinary specs/opts. Declare
plugins/tools in Nix; use upstream `nix-info.plugins.lazy` paths and `build=false`
for Lazy-managed plugins/dependencies. Config-only imports need no fake plugin.

All switches default true:
- `features.<name>.enable`: `icons`, `ui`, `codeServices`, `structure`, `typing`,
  `files`, `gitWorkspace`, `buffers`, `debugging`, `sessions`, `utilities`, `gitReview`.
- `features.languages.<name>.enable`: `nix`, `lua`, `python`, `rust`, `cpp`,
  `cmake`, `haskell`, `shell`, `docker`, `yaml`, `json`, `toml`, `markdown`.

Language services require codeServices and their language flag. Lua/Python
debugging follows the independent debugging and language flags; native Rust/C++
adapters also require codeServices. Shared syntax resources can remain through
other enabled features. Markdown rendering/preview belongs to utilities, not the
Markdown language flag. TODO pickers require files and utilities; the dashboard
requires sessions and UI.

## Repository map

| Path | Owns |
|---|---|
| `flake.nix` | Inputs and supported systems |
| `packages/` | Explicit wrapper compositions and their standalone packages |
| `modules/editor.nix` | Regular-editor import list, runtime config, theme defaults and metadata |
| `modules/common.nix`, `modules/navigation.nix` | Shared wrapper settings and navigation |
| `modules/package-set.nix`, `modules/packages/` | Private package set, pins and plugin derivations |
| `modules/features/`, `modules/languages/` | Feature inclusion, plugins and tools |
| `modules/treesitter.nix` | Parser selection and eager parser/query resources |
| `config/init.lua`, `config/lua/mvim/core/` | Explicit startup order, native options, keymaps and autocmds |
| `config/lua/mvim/lazy.lua` | Lazy composition, language contributions and host imports |
| `config/lua/mvim/lsp.lua` | Early language defaults and capability-local LSP mappings |
| `config/lua/mvim/features/` | Feature-local specs, mappings and supporting implementation |
| `config/lua/mvim/languages/` | Per-language early defaults and plugin contributions |
| `config/lua/mvim/utils/` | Explicit cross-feature Nix metadata and worktree-root helpers |
| `config/after/`, `config/ftdetect/`, `config/syntax/` | Native filetype adjustments and Kanata |
| `shared/` | Lua utilities shared with scrollback; also available with `MVIM_UNWRAP` |
| `scrollback/` | Independent minimal runtime |
| `patches/` | Local upstream fixes |

Small features are single files; larger ones keep `spec.lua` beside their helpers.
For search behavior, open `config/lua/mvim/features/files/search.lua`; for its
plugin loading and mappings, open the adjacent `spec.lua`. Python configuration
lives in `config/lua/mvim/languages/python.lua`.

`mvim.utils.nix` exposes only `enabled(...)` and `path(name, placement)`.
It reads upstream `nix-info`; dependency checks remain explicit and plugin specs
remain ordinary Lazy tables. Other metadata uses `nix-info` directly.

## Development and configuration

`MVIM_UNWRAP=/directory` selects a writable config containing a readable `init.lua`,
while retaining Nix plugins/tools. Unset/empty uses packaged config.
Stable/nightly use native state paths. Lua metadata comes from upstream `nix-info`.

- Theme: launch environment overrides host `envDefault`, then `nightfox`.
  `MVIM_BACKGROUND=light|dark`; `MVIM_TRANSPARENT=0|1`, default off.
- Navigation: `navigation.left/right/up/down` are executable paths, not shell
  commands. Empty disables external navigation. Launch-time
  `MVIM_NAV_LEFT/RIGHT/UP/DOWN` overrides the defaults, including for scrollback.
- Projects: native `.nvim.lua` requires manual, content-sensitive trust; it is not
  a sandbox. Base LSP defaults load before project Lua. Formatting is manual.
- Downloads: Lazy installation, checking, rocks and project `.lazy.lua` discovery
  are disabled. Explicit Tree-sitter installs can shadow packaged resources in
  `stdpath("data")/site`; keep ABI/queries compatible and restart after removing
  an incompatible loaded parser.

## Workflow caveats

- Messages: `<leader>un` opens Noice history. `<leader>um` toggles Markdown rendering,
  also available through `:RenderMarkdown toggle`.
- Yazi: `<leader>e` toggles the live session; `<leader>E` opens cwd
  in a new tab; `:Yazi` reveals the current file. `q` hides, `Q` quits. Hidden
  selection replies are discarded; quit and reopen if delivery fails.
- Sessions: exit creates a launch-directory snapshot after editing files or
  updates the active snapshot. `<leader>st` stops updates; saving resumes them.
  Unsaved text, unnamed pins and running processes are not backed up.
  Diffview uses native restoration; reopen CodeDiff explicitly.
- Diff: operands must exist. Literal backslashes and directory expansion syntax
  that upstream would transform are rejected.
- Preview: `<leader>cp` starts, `<leader>cP` stops the server.
  **Loopback is not a filesystem sandbox**; preview trusted trees and stop when done.
- Languages: HLS must match the project compiler; configure it through
  `vim.g.haskell_tools.hls.settings`. JSON5 is formatter-only; markdownlint
  excludes MDX; Helm templates have no generic YAML formatter; TOCs require `<!-- toc -->`.

## Updating

Update inputs through `flake.lock`; review local patches when changing their sources.
`modules/packages/default.nix` pins mini modules together, including the nested
session exit-save fix. Yazi's pinned companion and lifecycle patch work with
`config/lua/mvim/features/files/yazi.lua`; review/rebase the patch when updating its input.
Its setup overlays `config_home` (or the environment's Yazi config) and owns the
persistent-session hooks. Consumed operations stop there; other operations fall
through to host hooks. The host `yazi_opened` hook runs after session registration.
Scrollback keeps its independent Neovim pin and two patches in
`packages/mvim-scrollback.nix`.

This cleanup does not establish runtime, performance or platform validation.
External host consumers are outside its scope.

`neovim-rebuild.md` is a historical planning record, not the current configuration contract.
