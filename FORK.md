# This Fork

`lantern-eight/node-minecraft-data` is a fork of [PrismarineJS/node-minecraft-data](https://github.com/PrismarineJS/node-minecraft-data)
kept for the [Mindcraft-CE Fair-Play Integration Fork](https://github.com/lantern-eight/mindcraft-ce), a Minecraft AI
player for Java and Bedrock Edition. It carries work that isn't in an upstream release yet: the Minecraft 26.3 and 26.4
data and our data fixes, from [lantern-eight/minecraft-data](https://github.com/lantern-eight/minecraft-data). Mindcraft
installs it, as its `minecraft-data` package, from a tag of the `integration` branch.

The base is upstream release 3.120.0, which was upstream's `master` when this was built. The package keeps that
version number, so the code around the data is exactly that release's.

Upstream, the `minecraft-data/` folder is a git submodule. npm installs a GitHub dependency from a tarball, and a
tarball has no submodules, so here the folder is checked in as plain files (`README.md`, `data/`, `doc/` and
`schemas/`), with the generated `data.js` and `index.d.ts`. `tools/carry-data.sh` makes that copy from one named
minecraft-data commit, so it is never done by hand.

## Branches

| Branch | What it is |
|---|---|
| `master` | Upstream's `master`, exactly. Never committed to |
| `integration` | Upstream plus everything below, for both editions. Mindcraft pins its tags. Changes come in by merge only |
| `fix/<name>` | One fix of ours, cut from upstream `master`, offered upstream as a pull request (none yet) |

## Changes on `integration`

| Change | From | Upstream | Edition | Leaves when |
|---|---|---|---|---|
| minecraft-data's files are checked in instead of the submodule; `data.js` and `index.d.ts` are checked in and `prepare` is dropped, so installing needs no dev tools (`194d7f6`) | our commit | not offered: upstream publishes to npm, where the submodule is filled in; only installing from GitHub needs it | both | a minecraft-data release has everything below, and Mindcraft goes back to npm |
| The carried data is lantern-eight/minecraft-data `v3.120.0-int.5` (its [`FORK.md`](https://github.com/lantern-eight/minecraft-data/blob/integration/FORK.md) has each change's upstream state): release 3.120.0 with the open 26.3 pull requests (#1300, #1301, #1345), the open 26.4 ones (#1358, #1359) and our five fixes (26.1-26.3 entity attributes, Bedrock 1.21.60 biome ids, 26.3 shears speeds, Bedrock's entities and effects, Bedrock's entity flags). Carried in `194d7f6`, `aa55657`, `5005468`, `818a4e6` (through 26.3), `6709e55` (26.4) and `90bb558` (Bedrock's) | lantern-eight/minecraft-data | see that `FORK.md` | both | a minecraft-data release has them |
| Release 3.120.0, merged in (`b9980bd`) | upstream release | [#477](https://github.com/PrismarineJS/node-minecraft-data/pull/477) merged | both | the next release is merged |
| `registries` and `vanillaRecipes` are handed on from the data to the loaded version (26.4 has them; older versions leave them undefined), with their types. The pull request's submodule pointer is not taken: the data here is carried as files, from lantern-eight/minecraft-data | @NextdoorPsycho's PR, head `178cb46` | [#476](https://github.com/PrismarineJS/node-minecraft-data/pull/476) open | Java | a release has #476 |
| `tools/carry-data.sh` copies the data from a minecraft-data commit and regenerates `data.js` and `index.d.ts` (`0a8ed12`) | our commit, `tools/carry-data` | not offered: only this fork carries files | both | the first row leaves |

## Releases

| Tag | Date | What changed |
|---|---|---|
| `v3.120.0-int.1` | 2026-12-20 | First tag of `integration`: the old `pc26_3-combined` branch (at `818a4e6`), same data, plus `tools/carry-data.sh` and this file |
| `v3.120.0-int.2` | 2026-12-21 | Carries lantern-eight/minecraft-data `v3.120.0-int.2`, which adds Minecraft 26.4's data, and takes #476: `registries` and `vanillaRecipes` on a loaded version |
| `v3.120.0-int.3` | 2026-12-22 | Carries lantern-eight/minecraft-data `v3.120.0-int.3`: Bedrock's entities, effects and entity flags as the game has them |
| `v3.120.0-int.4` | 2026-12-22 | minecraft-data `v3.120.0-int.4`: Java 26.2's sounds and loot, and Bedrock 1.26.10's entity flags. Nothing else changes |
| `v3.120.0-int.5` | 2026-12-23 | minecraft-data `v3.120.0-int.5`: a stew takes any two mushrooms on Java 26.3 and 26.4. Nothing else changes |

## Working Here

- **Remotes:** `origin` is this fork, `upstream` is PrismarineJS/node-minecraft-data.
- **Upstream moved:** `git fetch upstream`, `git push origin upstream/master:master`, then merge the new release
  commit into `integration`, together with the minecraft-data tag of the same release (next item). A row upstream has
  merged is marked "merged upstream" and taken out at the next tag.
- **New data:** tag minecraft-data's `integration` first. Then, here, with dev dependencies installed (`npm install`):
  `git switch -c carry/<tag> integration`, `tools/carry-data.sh <minecraft-data clone> <tag>`, test, commit
  ("Carry minecraft-data <tag>", naming the commit it printed), and `git merge --no-ff carry/<tag>` into
  `integration`, changing the data row here in the same merge.
- **A new fix:** branch `fix/<name>` from `upstream/master` with a test, then `git merge --no-ff fix/<name>` into
  `integration` and add its row here in the same merge. Offer it upstream once a Mindcraft release has it. A data
  fix goes to minecraft-data instead, and comes here by the step above.
- **Someone else's pull request:** `git fetch upstream pull/<n>/head:pr/<n>`, merge `pr/<n>` into `integration`,
  add a row naming the head commit taken. If the pull request moves on, merge its new head.
- **Release:** tag the `integration` tip `v<package version>-int.<n>` (annotated, never moved; `<n>` starts at 1 for each upstream version and counts up), add a row
  under Releases, push the branch and the tag, then point Mindcraft's `package.json` at the tag.
- **Testing:** `npm install`, then `npm test`. It stops at its lint step before any change of ours: `standard` lints
  the checked-in `data.js` (generated, about 2800 style errors), which upstream ignores through `.gitignore`. Run the
  rest by hand: `npx standard $(git ls-files '*.js' | grep -v -E '^(data\.js|minecraft-data/)')`,
  `npm run test:types` and `npx mocha`. `npm test` regenerates `data.js` and `index.d.ts` first, so afterwards
  `git status` must be clean; if it isn't, the carried files and the generated ones disagree.

The system across all the forks is described in Mindcraft's `docs/library-forks.md`.
