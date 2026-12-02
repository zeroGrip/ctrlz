# CtrlZ

A CSP Lua app for Assetto Corsa: puts the car back on the nearest
point of the track, facing forward, at a configurable speed and gear.

## Requirements

- [mise](https://mise.jdx.dev) for the development tasks.

## Install

Download [`CtrlZ.zip`](../../releases/latest/download/CtrlZ.zip) and drop it on the
Content Manager window. Content Manager recognises it as a Lua app and unpacks it
into `assettocorsa/apps/lua/CtrlZ`. Unpacking the archive into the Assetto Corsa
folder by hand works too.

The app has no default key. Open `CtrlZ` from the in-game app list and bind a key
in the window; after that the key works.

## Development

```sh
mise run sdk        # link the CSP Lua SDK into .sdk for LuaLS
mise run build      # assemble the app into dist/
mise run package    # build the Content Manager zip: dist/CtrlZ.zip
mise run sync       # build and copy dist/ into the game
mise run watch      # sync on every change
mise run lint       # selene against Lua 5.1 + CSP
mise run fmt        # stylua
```

`mise run lint` resolves `csp.yml` through `selene.toml`, so it works from any
subdirectory. If you invoke `selene` directly, pass
`--config <repo>/selene.toml`: selene looks for `csp.yml` in the current
directory and next to the config file.

`AC_APP_DIR` points at the app folder inside Assetto Corsa and must be set in the
gitignored `mise.local.toml`, which mise reads automatically:

```toml
[env]
AC_APP_DIR = "/path/to/assettocorsa/apps/lua/CtrlZ"
```

The sync only ever copies `dist/`, so the game folder is exactly what ships.

## Layout

```
src/manifest.ini   window and app registration
src/CtrlZ.lua      entry point, recovery and settings UI
dist/              build artifact (app folder + CtrlZ.zip), never edited by hand
```

Only `src/` is the app itself; everything else in the repository is tooling.

## Releasing

Run the **Release** workflow from the Actions tab. It lints, builds
`dist/CtrlZ.zip`, and publishes it on a `v<VERSION>` GitHub Release. Bump
`VERSION` in `src/manifest.ini` first; if the release already exists the run
fails instead of overwriting it. The README download link always points at the
latest release.
