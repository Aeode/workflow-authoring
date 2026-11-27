# Wayland capture and verification

On Wayland, X11 introspection/capture tools (`xdotool`, `x11grab`) may not enumerate or capture SDL windows.

Preferred verification order:
1. Headless render check: `SDL_VIDEODRIVER=dummy` with `SDL_RENDER_READ_PIXELS` or equivalent; assert expected ball pixel color and black corners for non-16:9 windows.
2. Human-visible verification: use the compositor's native tool. On KDE Wayland, `spectacle -b -a -n -S -o <file>` captures the active window without shadows (include `-S`; it produces window-only frames). `import -window <id> png:<path>` and `ffmpeg -f x11grab` against the XWayland display return black frames or only the cursor even when `xwininfo` reports the window `IsViewable` — those are X root pixels, not composited window contents. Never treat such a black frame as evidence that rendering failed.
   For motion or collision-position checks, capture a burst of active-window frames, locate the moving object by thresholding bright pixels outside the title bar, and inspect frames where its centroid is nearest an edge; a single screenshot can miss the event.
3. Do not use `xdotool search --name Pong` as the sole proof of a Wayland window; it may return nothing even when the window is running.

Always stop the captured process and remove temporary containers after verification.
