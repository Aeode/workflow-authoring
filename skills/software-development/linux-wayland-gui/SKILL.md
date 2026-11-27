---
name: linux-wayland-gui
description: Build and verify C++ GUI applications that run on Wayland.
version: 0.1.0
author: Stickboy (azreenlex), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [wayland, gui, sdl3, cmake, container, letterboxing]
    related_skills: [container-build-optimization]
---

# Linux Wayland GUI Skill

Build C++ GUI applications that run on Wayland, build them inside the project container, and verify rendering/aspect-ratio behavior. This skill covers the reusable workflow: modular SDL3 project, CMake output, containerized build, binary extraction, 16:9 game-space with letterboxing, and headless verification. It does not cover gameplay design, audio, networking, or non-SDL toolkits.

## When to Use
- User wants a Linux GUI that runs on Wayland.
- Project uses CMake and container build via Podman.
- Need fixed logical resolution with black bars when the window is resized outside 16:9.

Don't use for:
- SDL3 event names (`SDL_EVENT_WINDOW_RESIZED` does not exist in SDL2).
- Non-Wayland desktop toolkits (Qt, GTK, X11-only code).

## Prerequisites
- `podman` and `podman compose` available.
- Container image based on `docker.io/library/gcc:13` (Debian 12 carries `libsdl2-dev`, not `libsdl3-dev`).
- SDL3 is built from source in the `Containerfile` (release-3.4.20); no system `libsdl3-dev` is required.

## Quick Reference
- `podman compose -f podman-compose.yml build` builds the container target.
- To make build artifacts land on the host `build/` directory directly, bind-mount both `./:/src` (source) and `./build:/src/build` (build output) in `podman-compose.yml`, run cmake via compose `command`, and set `user: "1000:1000"` so rootless podman can write to host-owned mounts.
- `podman create --name <name> ` then `podman cp <name>:/<binary> build/<binary>` extracts the binary as an alternative when bind mounts are not used.
- `pgrep -af '<binary>'` / `podman ps` verify no leftover processes or containers.

## Procedure
1. Organize code into narrow modules: `include/game/game.h`, `include/platform/window.h`, `include/render.h`, `src/game/game.cpp`, `src/platform/window.cpp`, `src/render/render.cpp`, `src/main.cpp`.
   Completion: every module has one header/source pair and `src/main.cpp` owns the event loop.
2. Set `CMakeLists.txt` project to `pong`, output name `pong`, `RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}"`. Find SDL3 via `PkgConfig` and link `${SDL3_LIBRARIES}`, include `${SDL3_INCLUDE_DIRS}`.
   Completion: `pkg_check_modules(SDL3 sdl3 REQUIRED)` resolves and target builds.
3. `Containerfile`: `FROM docker.io/library/gcc:13 AS builder`, install `cmake pkg-config ninja-build python3 build-essential wget libwayland-dev libxkbcommon-dev libx11-dev libgl1-mesa-dev libegl1-mesa-dev`, build SDL3 release-3.4.20 from GitHub into `/usr/local`, copy `CMakeLists.txt`, `include`, `src`, then `cmake -S . -B build && cmake --build build --target pong`. Do not use a `FROM scratch` final stage for a dynamically linked SDL3 binary: keep the toolchain image (or a runtime image carrying `libSDL3.so.0`, `libstdc++.so.6`, `libgcc_s.so.1`) and set `ENV LD_LIBRARY_PATH=/usr/local/lib`.
   Completion: container build produces `/src/build/pong` that runs inside the image.
4. `src/main.cpp`: create window `1280x720` titled `Pong`, run event loop, keep game logic in fixed `1280x720` coordinate space, call `render_window(renderer, w, h, ball)` each frame, exit on `SDL_QUIT`/Escape. In `src/platform/window.cpp`, resolve the primary display dynamically with SDL3: `SDL_GetDisplays(&count)`, `SDL_GetPrimaryDisplay()`, validate with `SDL_GetDisplayBounds()`, and fall back to the first display with usable bounds; create with `SDL_CreateWindow(title, width, height, flags)` while hidden, then position/show it. `SDL_GetWindowSize` returns bool, not SDL2-style zero/non-zero.
   Completion: window opens at 1280×720 on display 0 and redraws a moving ball.
5. GPU rendering preference: before `SDL_CreateRenderer`, call `SDL_SetHint(SDL_HINT_RENDER_DRIVER, "gpu,software")` so SDL picks the GPU-backed driver with software fallback. In `Containerfile`, add `ENV SDL_RENDER_DRIVER=gpu` so the built image runs on the GPU by default. Log `SDL_GetRendererName(renderer)` on creation and destruction to confirm which backend is active.
   Completion: renderer creation log prints `gpu` (or `software` if the GPU backend is unavailable).
6. `include/render.h`/`src/render/render.cpp`: clear to black, compute 16:9 viewport from current `w,h`, scale ball into viewport, draw white ball; non-viewport area stays black.
   Completion: resizing window to non-16:9 shows black bars, not stretched game.
7. Build to host-visible `build/` via compose. Bind-mount `./:/src` (source) and `./build:/src/build` (build output) in `podman-compose.yml`, set `user: "1000:1000"` so rootless podman can write to host-owned mounts, and run cmake directly into the mounted dir via compose `command`:
   ```yaml
   volumes:
     - ./:/src
     - ./build:/src/build
   user: "1000:1000"
   command: sh -c "mkdir -p /src/build && cmake -S /src -B /src/build && cmake --build /src/build --target pong"
   ```
   Do NOT append `exec /src/build/pong` (or any GUI-launching command) to the compose `command` or Containerfile `CMD`: a build-only container has no display, so `SDL_Init` fails with `x11 not available` (or the Wayland equivalent). Then `podman compose -f podman-compose.yml up -d --build`. The binary lands on `build/pong` on the host; run it there against a real display: `./build/pong [--target-fps N] [--pacer MODE] [--duration S]`.
   Completion: `build/pong` exists on the host, is executable, and `ldd`/`file` confirm dynamic linkage.
   Alternative (no bind mounts): `podman compose -f podman-compose.yml build`, then `podman create --name pong-extract `, `podman cp :/pong build/pong`, `podman rm `. Extract before concluding anything about linkage; a stale host `build/pong` can make a fix look ineffective.
8. Verify: run `SDL_VIDEODRIVER=wayland SDL_RENDER_DRIVER=gpu ./build/pong` on Wayland; confirm no leftover processes/containers afterward with `pgrep -af 'build/pong'` and `podman ps`.
   Completion: process exits cleanly and nothing remains.
9. Inspect the produced artifact before concluding anything about static vs dynamic linkage: `file /src/build/pong`, `ldd /src/build/pong`, `readelf -d /src/build/pong | grep NEEDED`. Confirm `dynamically linked` and NEEDED entries such as `libSDL3.so.0`, `libstdc++.so.6`, `libm.so.6`, `libgcc_s.so.1`, `libc.so.6` resolved at runtime — no static `.a` archives baked in, no dependencies embedded into `pong`. Use ELF inspection rather than executing when there is no display available.
   Completion: binary is ELF, dynamically linked, with runtime shared-library deps; linkage claim is backed by `readelf`/`ldd` output, not by reading CMakeLists.txt.

- **Keep the codebase clean.** Before finishing, remove scratch files, unused stubs, commented-out blocks, debug artifacts, and obsolete TODOs created during the session; delete scratch docs/research artifacts from the repo once their content is incorporated into AGENTS.md or SKILL files. Never leave "just in case" files behind — git history preserves them.
   Completion: `git status` shows only intended source/AGENTS.md changes; no leftover scratch files remain.

## Pitfalls
- SDL2 uses `SDL_WINDOWEVENT` with `event.window.event == SDL_WINDOWEVENT_RESIZED`, not `SDL_EVENT_WINDOW_RESIZED` (that is SDL3).
- `${SDL2_INCLUDE_DIRS}` must be added to `target_include_directories`; `target_link_libraries` alone does not make `<SDL.h>` found.
- Do not force window size in the resize handler; that fights the compositor. Keep fixed game coordinates and letterbox in the renderer.
- On Wayland, `xdotool`/X11 capture may not enumerate SDL windows; verify rendering with headless `SDL_VIDEODRIVER=dummy` pixel checks or native screenshot/video tools (see `references/wayland-capture.md`).
- Always stop/remove containers and kill launched GUI processes before finishing; no dangling processes.
- Do not rely on `SDL_WINDOWPOS_CENTERED` to guarantee the window starts on the primary monitor in multi-monitor setups; SDL2 may center relative to a different display. Query `SDL_GetDisplayBounds(0)` and place the window centered within those bounds instead.
- `build/` is gitignored and a host `build/pong` can be stale; after a container rebuild, extract the fresh binary with `podman create` + `podman cp` and test that, not a leftover host build. Stale binaries can make a fix look ineffective.
- SDL3 returns `bool` from display/window queries (`SDL_GetDisplayBounds`, `SDL_GetWindowSize`) and allocates display IDs via `SDL_GetDisplays(&count)` + `SDL_free()`; do not use SDL2-style zero/non-zero idioms or removed `SDL_GetNumVideoDisplays`/`SDL_GetDisplayID`. On XWayland/nested compositors the primary display ID may not resolve even though display enumeration works, so fall back to the first display with usable bounds.
- `SDL_GetDisplayBounds(primary, nullptr)` fails in SDL3 with "Parameter 'rect' is invalid"; always pass a real `SDL_Rect*`, even when only validity is needed.
- SDL3 GPU backend does not work with `SDL_VIDEODRIVER=dummy`: `SDL_RENDER_DRIVER=gpu` fails with "No supported SDL_GPU backend found!" because there is no GPU API backend on the dummy driver. For headless/dummy testing use `SDL_RENDER_DRIVER=software`; `gpu` requires an actual display/GPU backend.
- MangoHud reports per-app FPS to the overlay, not stdout. `MANGOHUD=1` alone only works if the preload/lib is present; use the `mangohud <program>` wrapper for reliable LD_PRELOAD setup. Its overlay strip can cover a top-left in-game FPS counter, so position game overlays below the strip or capture/adjust layout accordingly. An overlay's API label reflects which library produced the presented frames, not the backend the app intended — confirm the real backend from the app's own structured lifecycle logs before concluding anything (e.g. run with `DEBUG_MODE=1` and grep the renderer/device creation records such as `renderer_created`, `gpu_fan_device_created` with its `driver` field, and `gpu_init_failed`).
- **In-repo `.worktree/` needs `.gitignore` first.** Add `.worktree/` (trailing slash, directories only) to `.gitignore` before creating any worktree inside the repo; otherwise `git add -A` commits the worktree as a gitlink (160000 entry) and breaks clones. Verify with `git check-ignore -q -- .worktree/`.
- **Worktree lifecycle.** Create with an explicit `-b <branch>` and a flattened dir name (slashes → dashes, e.g. `.worktree/feature-login`); when done, `git worktree remove <path>`, `git branch -d <branch>`, then `git worktree prune`. `git worktree remove` takes exactly one path and refuses dirty trees unless `--force`.
- **Never leave scratch artifacts in the repo.** Research/probe docs you incorporate into AGENTS.md or a skill belong in the skill's references/, not loose in the repo root; delete them after merging so `git status` stays clean. See `references/repo-cleanup-and-worktree.md` for the full cleanup + worktree lifecycle recipe.
- **Containerfile `FROM scratch` runtime cannot run SDL3 binaries.** The final `scratch` stage has no shared libraries (`libSDL3.so.0` missing), so `podman run` on the committed image fails with "missing dynamic library". To test, mount the host `build/` into a `gcc:13` container with `LD_LIBRARY_PATH=/usr/local/lib` and the needed SDL env vars, rather than executing the scratch image directly.
- **`std::clog` is buffered and may not flush before process exit.** Renderer lifecycle logs (creation/destruction) use `std::cerr` so they appear in console output even if the process exits abruptly. Follow AGENTS.md: `std::cerr` for fatal/unbuffered, `std::clog` only for buffered high-volume.
- **A headless run failure is not a linkage failure.** A service that exits `(1)` with `SDL_Init failed: x11 not available` in a headless container is missing a display, not broken or statically linked. To inspect the built artifact anyway, bypass the service command: `podman compose -f podman-compose.yml run --rm --entrypoint sh <service> -lc 'file /src/build/pong; ldd /src/build/pong; readelf -d /src/build/pong | grep NEEDED'`.
- **Build-only containers do not run the GUI.** Never set a Containerfile `CMD` or compose `command` that executes `/src/build/pong` (or any GUI binary) inside the container — the build image has no display and `SDL_Init` will fail. Build only; run the produced binary on the host where a display exists. If you see `SDL_Init failed` right after a successful image build, check both the Containerfile `CMD` and the compose `command` for a stray binary launch before investigating SDL or linkage.
- **Verify the artifact before editing build config.** When asked to change build output (static→dynamic, embed→external deps), run the build and inspect the ELF first; if it already produces a dynamically linked binary with runtime NEEDED deps, report the evidence and make no no-op edit to CMakeLists.txt or the Containerfile.
- **Rootless podman bind mounts need `user: "1000:1000"` for host write access.** Rootless podman maps container UID 0 to a different host UID (subuid range); without `user: "1000:1000"` in compose, the container cannot write to host-owned directories like `./build/`. Error manifests as "Permission denied" on `mkdir`/`touch` inside `/src/build` even with `chmod 777` on host.
- **Bind-mount both source and build dir for host-visible artifacts.** To get CMake output onto the host `build/` without `podman cp`, bind-mount `./:/src` (so cmake reads host source) and `./build:/src/build` (build output) in `podman-compose.yml`. If you only mount `./build:/src/build` but the container `COPY`ed source at image build time, cmake will use the baked-in source and the host mount only receives output — missing source changes after the image build. Mounting both ensures cmake sees live source and writes live output.

- **Do not wipe the host build dir in the compose runtime command.** Never put `rm -rf build/*` (or any host-directory wipe) in the compose `command`. It destructively clears the host `./build/` on every run, and cmake incremental rebuilds already handle stale artifacts via source-change tracking. Destructive wipes were not requested; prefer incremental rebuilds over host-dir deletion.

- **Drop runtime-only env defaults once the container is build-only.** `SDL_VIDEO_DRIVER`, `SDL_RENDER_DRIVER`, and `LD_LIBRARY_PATH` only existed to launch the GUI inside the container. Once the Containerfile has no `CMD` and the compose `command` no longer runs `/src/build/pong`, those runtime env defaults are dead configuration — remove them alongside the launch command.

- **`podman compose up -d --build` awaits the image-build stage and fails loudly on source breakage.** The `up --build` step runs the image `RUN cmake ... && cmake --build ...` before starting the container, so a broken source exits non-zero with compiler diagnostics surfaced (e.g. exit 2). Do not accept claims that detached compose swallows build failures; verify against actual exit codes/logs, and note runtime-stage failures surface only via logs, not via compose exit code.

## Verification
- Container build completes with `-- Found sdl3, version 3.4.20 --` and links `pong`.
- Run the freshly extracted container binary on the host against a real display (`DISPLAY=:0` or `WAYLAND_DISPLAY=wayland-1`) with `SDL_AUDIODRIVER=dummy`, `timeout`, `--duration`, and grep `renderer_created` for `renderer":"gpu`; on dummy/headless expect `software` fallback.
- Non-16:9 window renders black bars around a 16:9 viewport; headless dummy renderer shows white ball center and black corners (use `SDL_RENDER_DRIVER=software` with dummy — `gpu` is unsupported there).
- `git status` clean except intended source/CI files; `build/` is gitignored and not committed.
