# Build tooling index

Where the cross-platform build tooling lives, what each piece can build, and what is missing.
Run `build-tooling probe` for the live state of the machine you are on; this file is the
map, and `hosts/` holds the last probe of each machine.

Last surveyed: 2026-11-19, from `bigmac`.

## Hosts

| Host | OS / hardware | Reach it | Role |
|---|---|---|---|
| `bigmac` (`bigmac.local`) | macOS 27 arm64, M4 Pro, 12 cores, 48 GB | local, or `ssh bill@bigmac.local` | macOS builds; Windows ARM64 VM (Parallels); Linux via Docker and Parallels; macOS VMs via Tart |
| `monster` (`monster.local`) | Linux x86_64 (not surveyed) | `ssh monster` (entry in `~/.ssh/config`) | Expected home of the libvirt/KVM Windows x64 VM and KVM-based `cvm` backends. Run `build-tooling probe` there and save it to `hosts/monster.txt` |

`ssh bill@bigmac` (no `.local`) is refused with a public-key error from bigmac itself, and
`bigmac.local` fails host-key verification from bigmac itself. Neither matters when you are
already on bigmac; from another machine, check `~/.ssh/known_hosts` first.

## Target → tool

| Target | Use | Where | Verified |
|---|---|---|---|
| macOS arm64 + x86_64 | Rust with both Apple targets (universal binary), Xcode command line tools | bigmac, native | Yes — grimalkin-1010, 2026-11-14 |
| Windows ARM64 | `win-devvm` (Windows 11 ARM64 in Parallels) with MSVC, rustup, Node, Git | `~/src/tools/win-devvm` on bigmac | Built — grimalkin-1010, 2026-11-14. GUI not run (no desktop session in the VM) |
| Windows x64 | Same VM, cross-compiling with the x64 MSVC tools; or `win-devvm` on a Linux host (libvirt/KVM, native x64) | bigmac, or a Linux host | Built by cross-compile on bigmac, 2026-11-14. Not run |
| Linux arm64 | Docker (`--platform linux/arm64`, native speed on bigmac) | bigmac | Yes — built and run under Xvfb, grimalkin-1010, 2026-11-14 |
| Linux x86_64 | Docker (`--platform linux/amd64`, emulated on bigmac: slow for Rust); natively on a Linux x64 host | bigmac / Linux host | Yes for `.deb`/`.rpm` — built and run under Xvfb, 2026-11-14. AppImage fails under emulation (`linuxdeploy`) |
| macOS in a clean VM | Tart (`cvm-ci-sonoma-golden`, `cvm-ci-tahoe-golden`, Cirrus base images) | bigmac; driver in `~/src/infra/cvm/ci/macos-tart-runner.sh` | Used by cvm CI |
| FreeBSD, OpenBSD (arm64 on bigmac) | `win-devvm/bsd-vm.sh freebsd|openbsd` — QEMU guests, SSH on `127.0.0.1:2230` / `2231` | `~/src/tools/win-devvm` on bigmac; state in `~/vms/freebsd-devvm`, `~/vms/openbsd-devvm` | Yes — FreeBSD 15.1 and OpenBSD 8.0 provisioned and reached over SSH, 2026-11-14. amd64 path untested |

## Tooling checkouts

| Name | Path on bigmac | Remote | What it is |
|---|---|---|---|
| `win-devvm` | `~/src/tools/win-devvm` | `github.com/bsommers/win-devvm` (public) | Unattended Windows 11 dev VM: Parallels on Apple Silicon (ARM64 guest), libvirt/KVM on Linux (x64 guest). `provision.sh` builds it; `vm.sh start/stop/status/wait/ssh/push/pull` drives it. Also `bsd-vm.sh freebsd|openbsd provision|start|stop|ssh|push|pull` for BSD guests on QEMU. Guest has VS Build Tools (x64 + ARM64 MSVC), rustup, Node, Python, Git, gh, CMake. SSH key `~/.ssh/id_windevvm`; state in `~/vms/win-devvm`; bundle in `~/Parallels/win-devvm.pvm` |
| `cvm` | `~/src/infra/cvm` | `github.com/bsommers/cvm` (private) | Sandbox runner for coding agents over 12 backends (Docker, Podman, Seatbelt, Tart/apple_vz, KVM, Firecracker, Cloud Hypervisor, VirtualBox, VMware; experimental bhyve, Hyper-V, Proxmox). `ci/macos-tart-runner.sh` runs jobs in macOS Tart VMs; `infra/labs/` has bhyve / Hyper-V / Proxmox provisioning scripts |
| `bilterm` build scripts | `~/src/tools/bilterm/scripts` | `github.com/bsommers/bilterm` | Worked example of release builds for a Rust CLI: `build-windows-vm.sh` (drives win-devvm over SSH with a git bundle), `build-release-mac-win.sh`, `build-binaries.sh`, `build-release-assets.sh` |
| `grimalkin-1010` build scripts | `~/src/fun/scripts` | `github.com/bsommers/grimalkin-1010` (private) | Worked example for a Tauri desktop app: `build-desktop.sh mac|linux-arm64|linux-x64|windows`, `desktop/Dockerfile.linux`, `desktop/windows-build.ps1` |
| `gha-vm-runners` | not cloned on bigmac | `github.com/bsommers/gha-vm-runners` (private) | GitHub Actions self-hosted runners inside a disposable KVM guest (Linux hosts) |
| `gitlab`, `prox-k8s` | `~/src/infra/gitlab`, `~/src/infra/prox-k8s` | `github.com/bsommers/…` | Proxmox / VirtualBox VM provisioning (GitLab CE server, Kubernetes cluster). Infrastructure, not build hosts |
| `blender-swarm-kit` | `~/src/tools/blender-swarm-kit` | `github.com/bsommers/blender-swarm-kit` (public) | Reusable interactive Blender 5.0+ GUI IPC bridge (`blender_ipc/live_bridge.py` + sandbox-safe `ipc_client.py`), Collapsible Live Gantt Mission Control Tracker (`gantt_tracker/`), pure-Python binary STL watertightness / 2-manifold / Euler χ / bilateral symmetry QA (`mesh_qa/stl_verify.py`, `symmetry_repair.py`, `multiview_calibrate.py`), zero-dep WebGL STL viewer (`stl_viewer/`), and drop-in `rules/web-tracker-gantt.md`. Extracted from `bsommers/dumb-bunny` |
| `swarm-tracker` | `~/src/tools/swarm-tracker` | `github.com/bsommers/swarm-tracker` | Dependency-free Node 18+ parallel agent swarm progress protocol (`bin/track.mjs`, `bin/swarm-plan.mjs`) and SSE live dashboard (`dashboard/server.mjs`, top collapsible Live Gantt timeline, agent cards, feed, checks, LOC, gallery) |
| `build-tracker` | `~/src/tools/build-tracker` | `github.com/bsommers/build-tracker` | Tiny stdlib-only Python live build tracker (`track.py`, `serve.py`) with `O_EXCL` concurrent writer locks and a top collapsible Live Build Gantt chart (`index.html`) |
| `game-factory` | `~/src/tools/game-factory` | `github.com/bsommers/game-factory` | Reusable swarm-driven game & 3D asset factory: Godot test/screenshot/export scripts, `swarm/` live Gantt tracker, `tools/blender_ipc/` interactive Blender 5.0+ IPC bridge, `tools/print/stl_verify.py` print QA, and `docs/LEARNINGS.md` |
| `dumb-bunny` worked example | `/Volumes/mini-m4-2tb/src/3D/dumb-bunny` | `github.com/bsommers/dumb-bunny` (public) | Worked example of 4-view photo-to-3D reconstruction with live Blender 5.0 GUI sculpting via IPC, right-to-left facial symmetry repair, watertight STL QA, live Gantt web tracker, and GitHub Pages interactive WebGL showcase |

## Installed on bigmac

| Tool | Version | Path |
|---|---|---|
| Rust | 1.99.0, targets `aarch64-apple-darwin`, `x86_64-apple-darwin` | `~/.cargo/bin` |
| Node / npm | 26.13.0 | `/opt/homebrew/bin` |
| Go | 1.27.3 | `/opt/homebrew/bin` |
| Xcode | command line tools only (no full Xcode, no `xcodebuild`) | `/Library/Developer/CommandLineTools` |
| Blender | 5.0.1 (GUI driven via `blender-swarm-kit/blender_ipc`) | `/Applications/Blender.app/Contents/MacOS/Blender` |
| Code signing | no identities installed: macOS builds are ad-hoc signed, not notarised | — |
| Docker | Docker Desktop 28.4.0, `linux/arm64` native, `linux/amd64` emulated | `~/.rd/bin/docker` (Rancher Desktop CLI) |
| Parallels Desktop | 27.0.3, Standard edition (4 vCPU / 8 GB per VM; `prlctl` cannot create/start/stop) | `/usr/local/bin/prlctl` |
| Tart | 2.40.1 | `~/.local/bin/tart` |
| QEMU | 11.1.3 (`qemu-system-aarch64`, `qemu-system-x86_64`) | `/opt/homebrew/bin` |
| VirtualBox | 7.1.6 | `/usr/local/bin/VBoxManage` |

Virtual machines on bigmac (state changes; `build-tooling probe` is current):
Parallels — `win-devvm` (the build VM), `Windows 11`, `Windows 11 (1)`, `Ubuntu 24.04 ARM64`,
`Ubuntu 24.04.3 ARM64`, `Fedora 40 ARM64`, `garuda`, `omarchy`. Tart — `cvm-ci-sonoma-golden`,
`cvm-ci-tahoe-golden` and their job clones. Windows install media:
`~/Library/Parallels/Downloads/*A64FRE*.iso` (ARM64), `~/Downloads/Windows11_Client_x64_*.iso` (x64).

## Known traps

- **Docker pulls with the screen locked or over SSH** fail with "keychain cannot be accessed".
  Point `DOCKER_CONFIG` at a temp dir whose `config.json` names a no-op credential helper
  (grimalkin-1010 `scripts/build-desktop.sh`, `build_linux`).
- **Tar archives made on macOS** carry `._*` metadata files that break builds on Windows and
  Linux. Create them with `COPYFILE_DISABLE=1 tar …`.
- **Tauri's `.dmg` step** scripts Finder and times out without a desktop session. Build
  `--bundles app` and make the image with `hdiutil create -srcfolder`.
- **GUI checks with the screen locked**: windows report `visibilityState = hidden`, get no
  animation frames, and `screencapture` fails.
- **GUI apps in `win-devvm` over SSH** start but never show a window: nobody is logged in at
  the VM's console, so there is no desktop (a scheduled task with `/it` does not help). Log in
  through `vm.sh view` or RDP to test a GUI.
- **GUI tests in a Linux container** work under `xvfb-run`, but rendering is software-only
  (WebGL at 10–20 fps): check that frames are drawn, not how fast.
- **Editing a Bash script while it runs** makes the running copy fail with a bogus syntax error.
- **Parallels Standard**: use `win-devvm/vm.sh`, not `prlctl`, to start and stop VMs.
- **Blender 5.0.1 inside macOS Seatbelt sandbox** crashes immediately (`blender.crash.txt` on Metal/WindowServer). Launch Blender once outside the sandbox with `blender-swarm-kit/blender_ipc/live_bridge.py`, then drive it from sandboxed agents via `ipc_client.py` (file-based atomic JSON IPC). Note Blender 5.0 API changes: `bpy.ops.wm.obj_export`, `bpy.ops.wm.stl_export(..., global_scale=1000.0)`, `Principled BSDF` socket renames (`Specular IOR Level`, `Sheen Weight`, `Coat Weight`), and removal of `mesh.use_auto_smooth`.

## Gaps

- **FreeBSD / OpenBSD on amd64**: `bsd-vm.sh` builds guests of the host's CPU only, so x86_64
  BSD builds need a Linux x64 host (untested path) or cross-compiling.
- **Linux host** (`monster`): not surveyed from here.
- **macOS signing and notarisation**: no Developer ID on bigmac.
- **Full Xcode**: not installed (needed for iOS, Swift packages with `xcodebuild`, notarytool workflows).
