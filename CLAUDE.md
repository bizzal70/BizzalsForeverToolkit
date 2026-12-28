# Bizzal's Forever Toolkit

The suite addon: one CurseForge project whose required dependencies (in `.pkgmeta`, sent by the BigWigs packager) are the seventeen addons, plus an in-game window (`/bft`) over them. One addon, one repository: `bizzal70/BizzalsForeverToolkit`.

## Workflow

Same as the other addons (see RangeShade's CLAUDE.md): no local `.git`, `python tests/run.py` against the fake API in `tests/wow_stub.lua`, a `v*` tag releases through `.github/workflows/release.yml`. The CurseForge upload is skipped until `## X-Curse-Project-ID:` is in the TOC and the `CF_API_KEY` (or `CF_KEY`) secret is in the repository.

## How it works

- `Core.lua`: `ns.ADDONS` (the seventeen, in window order, with one-line descriptions) and `ns.LINKS` (what one addon adds when another is there; `min` = the oldest version of the other one with the needed API). Keep `ns.LINKS` in step when an addon starts or stops using another (grep the addons for `<Name>DB`, `<Name>_` globals and `IsAddOnLoaded`). The `min` versions were read from git history on 2026-11-30: SwiftQuest_IsUpgrade 0.8.0, JunkMate_OwnUse 0.44.0, JunkMateDB.auction per realm 0.21.0.
- State comes from `C_AddOns` (DoesAddOnExist, GetAddOnInfo reason MISSING, IsAddOnLoaded, GetAddOnEnableState, GetAddOnMetadata). On/Off uses EnableAddOn/DisableAddOn for all characters and needs a reload.
- **Open** calls each addon's `<Name>_OnAddonCompartmentClick`, which every one of the seventeen defines.
- `Check.lua` (0.8.0): the Controller check. Notes `ADDON_ACTION_BLOCKED`/`FORBIDDEN` for our addons in `BizzalsForeverToolkitDB.check.notes`; `TESTS` lists the tests, each with the global names of the windows whose closing ends it (keep them in step when an addon renames its window). It only reads `IsVisible` on the game's windows. Results carry the addon's and the game's version, so an update asks for the test again.
- `PadHints.lua` (0.9.0): the controller hints, the same file in every addon that has it. `{A}`, `{B}`, `{LB}`... in a text become the game's own pictures (`Fill`) or names (`Say`, for chat). `DPad.lua` puts a bar on every window it handles; a window sets `padHints` for its own words, a button `padDoes`.
- The window is two columns, scaled down to fit the screen (handheld). Not parented to any Blizzard frame.
- Not yet run in game (2026-11-30).
