# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

## Layout

Single-context repo. One `GLOSSARY.md` and one `docs/adr/` at the repo root.

```
/
├── GLOSSARY.md
├── docs/adr/
│   ├── 0001-....md
│   └── 0002-....md
└── src/
```

This is a Custom Shaders Patch (CSP) Assetto Corsa app written in Lua. Domain vocabulary lives in one place because the app is a single deployable unit: one `manifest.ini`-backed extension, one Lua entry point, one UI surface.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root.
- **`docs/adr/`**: read ADRs that touch the area you're about to work in.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached via `/grill-with-docs` and `/improve-codebase-architecture`) creates them lazily when terms or decisions actually get resolved.

## Use the glossary's vocabulary

When your output names a domain concept (in a proposal, a hypothesis, a test name, a file name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly avoids.

CSP-specific names (e.g. `ac.getCar`, `ac.connect`, `ui.`, `web.`, app lifecycle callbacks) are API surface, not domain language. Glossary entries describe *this app's* concepts — what the app does, its states, its user-facing notions — not the CSP API.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding:

> _Contradicts ADR-0007 (render loop on the UI thread), but worth reopening because…_

## Lua / CSP exploration notes

Lua has no compiler to lean on, so exploration is read-first:

- Find the app entry point (`script.lua` / `extension.lua` / whatever `manifest.ini` points at) before reasoning about behavior.
- Trace `update(dt)` and `draw(dt)` callbacks explicitly; they are the app's real control flow.
- Treat global state and `ac.*` reads as ambient inputs, not as dependencies you can mock — note them when proposing changes.
- Lua's tables do double duty (record and array). Say which shape a table is meant to be when it matters.
