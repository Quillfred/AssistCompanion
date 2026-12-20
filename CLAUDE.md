# Assist Companion: notes for Claude sessions

A World of Warcraft (Midnight) addon that corrects the game's Assisted Highlight rotation helper, one spec at a time.

**Read first:** `docs/NEXT_STEPS.md` (hand-off: where things stand, what's done per class, workflow, environment
setup), then `docs/FINDINGS.md` (evidence and sims behind every rule) and `docs/HIDDEN_RESOURCES.md` (what
addons can read in combat) before touching a spec. `CHANGELOG.md` has every version's changes.

## Layout

* `AssistCompanion/` is the addon. Rules are in `Rules.lua`, display/tracking/commands in `Core.lua`, the options
  panel in `Options.lua`, and the minimap button in `Minimap.lua`.
* `tests/harness.lua` holds the tests (mocked WoW API): `lua5.1 tests/harness.lua AssistCompanion`. If Lua is
  missing, run `apt-get install -y lua5.1`.
* Lint + retail API check: `luacheck .` (`apt-get install -y lua-check`; see `tests/lint/README.md`). Must print
  0 warnings. A game global it calls undefined is not in the retail annotations: check the retail client before
  whitelisting it in `.luacheckrc`. CI (`test.yml`) runs it with the tests on every push and PR.
* `tools/` has the SimC sim scripts (rules sims per spec; see `tools/README.md`). SimC must be rebuilt in a fresh
  container (see NEXT_STEPS).
* `docs/pages/` holds copies of the published claude.ai pages (rankings, triage).

## Owner's standing rules

* Short, plain explanations. Recommend one option. Sim a rule before adding it.
* For every addon change, bump `## Version:` in the TOC, add a `CHANGELOG.md` entry, update the version line in
  `docs/NEXT_STEPS.md`, and add tests.
* Test zips go in the chat. There is no hold while a spec is in review: push and merge once the tests pass.
* Handle all pull requests yourself: one branch per task, `claude/assistcompanion-<topic>`, open the PR into
  `main`, wait for CI, squash-merge, delete the branch.
  After each merge that changes `AssistCompanion/`, send the zip (`AssistCompanion-<version>.zip`, folder at the
  top level).
* GitHub goes through `gh api` REST (the GitHub MCP tools and GraphQL porcelain don't work). If pushes fail, say
  so once and wait until the owner says access is back.
* CurseForge: publish only when asked. Every upload is a release build (tag `vX.Y.Z`, no `-beta`), started
  through the `release.yml` workflow dispatch (see NEXT_STEPS).
* Keep `docs/FINDINGS.md` and `docs/NEXT_STEPS.md` current, so the next session knows everything.
