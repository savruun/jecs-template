# chief-project

A [Chief](https://github.com/ryancundiff/chief) project for Roblox, scaffolded with `create-chief-project`.

## Getting started

```sh
lpm install
lpm run sourcemap
lpm run serve
```

Then connect from the Rojo plugin in Roblox Studio.

## Layout

| Path | Purpose |
|---|---|
| `src/server` | Server entry point and its providers |
| `src/client` | Client entry point and its providers |
| `src/shared` | Code shared between both |
| `packages/shared` | lpm-installed dependencies (not committed) |

Providers are plain modules; every module under `src/<realm>/Providers` is registered automatically via `script.Providers:GetChildren()`.

## Commands

| Command | What it does |
|---|---|
| `lpm run build` | Build a `.rbxlx` place file |
| `lpm run serve` | Serve to Roblox Studio via Rojo |
| `lpm run sourcemap` | Regenerate `sourcemap.json` |

Every script runs through `lpx`, which uses the version pinned in `[tools]` rather than whatever happens to be first on your `PATH`.

## Requires

Dependencies are required through Roblox's built-in `@game` alias, e.g. `require("@game/ReplicatedStorage/Packages/Core")`. The engine resolves this natively, so no build step is needed.
