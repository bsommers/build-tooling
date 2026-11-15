# build-tooling

A catalog and locator for the machines, virtual machines and scripts used to build
software for macOS, Windows (ARM64 and x64), Linux and the BSDs.

It holds no build system of its own. It records where the existing tooling is
(`win-devvm`, `cvm`, Docker, Parallels, Tart, per-project build scripts), which target each
piece covers, and what is still missing — so any repository, and any coding agent, can
find it with one command.

## Install

```sh
git clone git@github.com:bsommers/build-tooling.git ~/src/tools/build-tooling
~/src/tools/build-tooling/install.sh
```

This links `build-tooling` into `~/.local/bin` and the `locating-build-tooling` skill into
`~/.claude/skills`.

## Use

```sh
build-tooling probe             # what this host has, detected live
build-tooling targets           # build targets and what covers each
build-tooling recipe windows-arm64
build-tooling where win-devvm   # path of a tooling checkout
build-tooling index             # print INDEX.md
```

`BUILD_TOOLING_ROOTS` (colon-separated, default `~/src`) sets where checkouts are searched.

## Contents

| Path | Purpose |
|---|---|
| `INDEX.md` | The catalog: hosts, target → tool table, checkouts, known traps, gaps |
| `bin/build-tooling` | The locator (Bash, macOS and Linux) |
| `hosts/<name>.txt` | Last `build-tooling probe` output per machine |
| `skills/locating-build-tooling/` | Claude Code skill that sends agents here |
| `install.sh` | Symlinks the command and the skill |

## Adding a machine

On the new machine: install, then `build-tooling probe > hosts/$(hostname -s).txt`, add a
row to the Hosts table in `INDEX.md`, and commit.

## License

Apache License 2.0 — see [LICENSE](LICENSE).
