---
name: locating-build-tooling
description: Use when a task needs to build, package, or test for another operating system or CPU (a macOS app, Windows ARM64 or x64 binary, Linux package, FreeBSD/OpenBSD build), needs a build VM or container, or asks where the cross-platform build tooling, Windows VM, or build hosts are.
---

# Locating build tooling

The build hosts, VMs and scripts already exist. Find them before installing or inventing anything.

## 1. Ask the locator

```bash
build-tooling probe             # what THIS host has, detected live (toolchains, hypervisors, VMs, checkouts)
build-tooling recipe <target>   # macos | windows-arm64 | windows-x64 | linux-arm64 | linux-x64 | freebsd | openbsd
build-tooling where win-devvm   # path of a tooling checkout (win-devvm, cvm, bilterm, gha-vm-runners, blender-swarm-kit, swarm-tracker, build-tracker, game-factory)
build-tooling index             # the full catalog: hosts, target → tool table, traps, gaps
```

If `build-tooling` is not on PATH, the repo is at `~/src/tools/build-tooling`
(`github.com/bsommers/build-tooling`); run `bin/build-tooling` there, or `./install.sh`.
If the repo is missing, clone it; if that fails, read `~/.claude/skills/locating-build-tooling/INDEX.md`.

## 2. Check which host you are on

Run `uname -sm` and `hostname`. Do not trust a statement about the host, including the
user's: `bigmac` is macOS arm64, and SSH from bigmac to itself fails in confusing ways.
The index lists each host and what it is for.

## 3. Reuse a worked example

- Tauri desktop app, all platforms: `grimalkin-1010/scripts/build-desktop.sh`
- Rust CLI release archives: `bilterm/scripts/build-windows-vm.sh`, `build-release-mac-win.sh`
- Windows guest control: `win-devvm/vm.sh start | wait | ssh | push | pull`
- FreeBSD / OpenBSD guests: `win-devvm/bsd-vm.sh freebsd|openbsd provision | start | ssh | push | pull | stop`
- Live Blender 5.0 GUI IPC, Gantt web tracker & binary STL QA: `blender-swarm-kit` (`blender_ipc/`, `gantt_tracker/`, `mesh_qa/`, `stl_viewer/`)
- Parallel agent swarm & build dashboards: `swarm-tracker` (Node SSE + collapsible Gantt), `build-tracker` (Python stdlib + collapsible Gantt), `game-factory` (Godot + Blender + swarm)

## 4. Read "Known traps" in the index before a long build

Locked-screen Docker pulls, `._*` files in macOS tarballs, Tauri's `.dmg` step, and hidden
GUI windows have each cost a failed build already.

## 5. Keep the index true

When you find tooling the index lacks, a path that moved, or a new trap, update `INDEX.md`
in the build-tooling repo and refresh `hosts/<hostname>.txt` with `build-tooling probe`.
Report a target as verified only after an artifact was built and run. Starting or stopping
the user's VMs other than `win-devvm`, and committing or pushing the index, need the user's say-so.
