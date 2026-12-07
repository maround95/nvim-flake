# flake-nav alongside nixd

The editor packages JeffDess/flake-nav.nvim v0.4.0, pinned to
`16807df1b5770cd0972ae223837b73a205267c06`, through the existing `plugins-*`
flake input / nixCats plugin overlay. Lazy uses the matching `flake-nav-nvim`
package name and `flake-nav` Lua entry point; no runtime installation is needed.
Only this repository's lock adds the new input.

The two servers have different jobs:

- **nixd** supplies evaluated package/option intelligence with its ordinary
  configuration. Project-specific option expressions must be configured explicitly;
  the editor does not discover hosts or users.
- **flake-nav** is a tree-sitter-based, in-process LSP for statically identifiable
  registry modules, references, source excerpts and registry completion. It does
  not evaluate the flake or replace nixd's evaluated option intelligence.

Existing `gd`, `gr` and `K` mappings query all capable attached LSP clients.
`:FzfLua lsp_definitions` and `:FzfLua lsp_references` do too. flake-nav's upstream
request wrapper handles caller-supplied callbacks (including fzf-lua), removes
duplicate definition lines and spurious `with`-keyword definitions, and remaps
eligible Nix store locations without discarding unrelated nixd locations.
Source hover and evaluated option documentation can both be useful; neither
server's hover/completion capability is disabled.

## Controls and conservative defaults

- `:FlakeNav info`: root, indexing scope and unreadable files.
- `:FlakeNav reindex`: rebuild the current root's index.
- `diagnostics.unused = false`: published registry nodes intentionally need not
  have local consumers. Unknown-module diagnostics remain enabled.
- Ignore upstream's normal build/cache directories **and `tests` directories**,
  so synthetic evaluation fixtures do not create fake contributions/references.
  Override the plugin's Lazy `opts.ignore` if your real modules live there.
- Store remapping and duplicate filtering retain upstream defaults. They can be
  disabled with `remap_store_paths = false` / `filter_with_definitions = false`
  in the plugin's Lazy options.

## Small upstream compatibility patches

`patches/flake-nav-inherited-classes.patch` handles lexical registry-class aliases:

```nix
let
  inherit (config.flake.modules) nixos homeManager;
in {
  flake.modules.homeManager.example.imports = [ homeManager.mango-apps ];
}
```

Upstream marks these bindings as ordinary locals and misses their consumers.
The patch adds them to the existing alias fixed-point resolver. Function/let
shadowing and unrelated `inherit` remain local. This is **not** general support
for inherited option aliases such as `inherit (cfg) enable`, nor aliases passed
between files.

`patches/flake-nav-nixd-references.patch` quiets precisely nixd's empty
`references: cannot find variable on given node` error when flake-nav already
resolves the location. Otherwise fzf-lua warns even while showing the correct
static module references. Other failures, unresolved locations, other servers
and useful nixd results remain untouched. Tests cover these boundaries.

## Tests

Build from this checkout, then run:

```sh
nix build --no-update-lock-file --no-write-lock-file .#mvim
XDG_STATE_HOME=/tmp/opencode/flake-nav-test-state \
  MVIM_NIXD_FIXTURE=/path/to/read-only/dotfiles/nixos \
  ./result/bin/mvim --headless '+luafile tests/flake-nav.lua'
./result/bin/mvim --headless '+luafile tests/flake-nav-parser.lua'
```

Before committing new files, build with `path:.#mvim` to include untracked files.
The suite loads the packaged patched plugin, not a local replacement, and makes
real LSP definition/reference/completion/hover requests. It exercises installed
`gd`/`gr`/`K` callbacks and actual fzf-lua providers (only the terminal UI is
intercepted for headless tests), checks both direct consumers of `mango-apps`,
inherited NixOS aliases, path imports, multiple contributions, unsaved edits,
sibling worktree isolation, test exclusions, and actual nixd store remapping.
The fixture is never written; artifacts and isolated projects go in
`/tmp/opencode`. The integration runner explicitly configures the fixture's
Nova/Maroun package and embedded Home Manager expressions before opening files;
it does not depend on host discovery or modify the trust database.

Cleanup validation (2026-12-07): the offline editor build and all 17 packaged
parser-use cases pass. A packaged-editor smoke test confirms ordinary nixd and
flake-nav both attach with default nixd settings and no discovery module or
refresh command. The full integration suite could not be completed: the available
fixture no longer contains the expected `outputs/nova/nova-home.nix` contents.

Before removing automatic nixd discovery, the packaged Neovim 0.12.6 / nixd
2.9.4 editor passed 53 flake-nav assertions. That historical result does not
validate the updated explicit fixture configuration. The parser-only runner
also passed the pinned upstream's 17 unmodified
parser-use regression cases using a minimal equality adapter.
The `mango-apps` request returns one definition and exactly two direct references:
the Nova output and paired desktop profile. Actual fzf-lua providers receive the
same counts with both servers queried, without the expected nixd warning.

## Actual limitations

- Module navigation is static. Computed module names, aliases passed across
  files, den aspects and submodule option schemas remain upstream limitations.
- Plain path-imported HM/NixOS files are **not automatically recognized as their
  evaluated module class** by flake-nav; upstream starts option scanning at
  flake-parts scope. The tests explicitly open a plain HM file and verify nixd's
  evaluated option hover/definition remains useful there. Do not interpret an
  empty flake-nav option result as a missing evaluated option.
- Registry `home.mango-apps` navigation is now supplied by flake-nav; this does
  not make nixd reliably resolve downstream custom options nested inside
  `flake.modules.homeManager.<node>`.
- Store remapping compares `flake.lock` contents and requires a corresponding
  working-tree file. It is not a full source/position-identity check: unsaved or
  moved code can make old evaluated declaration coordinates stale. Unrelated
  input definitions remain in the Nix store.
- Without import-tree, upstream indexes the repository, not an evaluated import
  graph. With import-tree, manually imported files outside its paths are not
  indexed. Separate sibling worktrees have separate clients/indexes.

Consumer use still requires a published editor revision or an explicit local
source override; a local-only commit cannot be fetched from GitHub. No consumer
lock needs to be changed by this worktree.
