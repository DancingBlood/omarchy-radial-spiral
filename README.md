# Omarchy Radial Spiral

![Desktop spiral with the terminal selected](docs/desktop.png)

**Right-click** on the desktop or over an app on any monitor. Use **Shift + right-click** to bypass the radial and send the modified click directly to the app. Some apps treat Shift differently. **Super + right-click** still resizes windows. **Super + Alt + right-click** opens the app launcher with context actions.

## Install

Tested on Omarchy 4.6.1, Hyprland 0.57.2 with Lua bindings, and Omarchy Quickshell 0.3.2. Requires Omarchy's shell utilities, Bash, wl-clipboard and a terminal. Individual tools such as lazygit and coding agents are optional.

```sh
git clone https://github.com/DancingBlood/omarchy-radial-spiral.git
cd omarchy-radial-spiral
./install.sh
```

For an upgrade from the initial release, `./install.sh --adopt` marks the exact original binding and autostart lines for removal on uninstall. Use this only for lines you want the installer to own. Use `./install.sh --thumb` to also bind mouse button 276. Check whether another app needs that button first. The installer links this checkout into `~/.config/quickshell/omarchy-radial`, links the user theme template, appends a paired binding and an autostart command, reloads Hyprland and starts the daemon. Keep the checkout in place. Older .conf configurations require manual integration.

## Use the menu

| Input | Result |
| --- | --- |
| Flick and release | Run the aimed action or open its branch |
| Hold and release in the hub | Cancel |
| Quick right-click without moving | Pin the menu |
| Apps, Files, Edit or Tab / Shift+Tab | Switch menus without losing the original target |
| Wheel or trackpad | Scroll, then settle to the closest slot |
| Hover a three-dot icon | Open its branch after 140 ms |
| Left-click an icon or card | Select it |
| 1 / 2 / 3 / 4 | Ask an agent, open Omarchy, manage windows, open clipboard |
| Center | Run the context's first action or return from a branch |
| j / k or arrows | Step through actions |
| Type a title | Move the best substring match to the focal slot |
| Enter or Right | Choose the selection |
| Escape | Back out of a branch, clear search, or dismiss |
| Click outside | Dismiss or back out of the branch |

The first character reserves j, k and digits 1–4 for shortcuts. Press `/` first to search for a title starting with a reserved key. Once a query starts, those characters become text. Scroll backward from the start to reach additional actions such as Agents and Quick Capture.

## Context actions

**Apps** opens by default on the wallpaper. It combines context actions with recent apps. **Edit** opens over most windows. It offers Copy, Paste, Cut, Select All, Undo, Redo, Find, clipboard history, plain-text paste and the app menu. Browser actions include Back, Forward, Refresh and Save Page. These commands use conventional shortcuts. Availability depends on the app and its focused control. Terminals use Ctrl+Shift+C and Ctrl+Shift+V.

**Files** opens by default in Folio. Select the item first. The radial acts on the current selection, even if the pointer is over a different file. It offers Preview, Copy, Paste, Rename, Open With, New Folder, Cut and Terminal. Scroll for Duplicate, Copy as Path, Sort By, Select All, Move to Trash, New Text File and Folder Properties. Trash asks for confirmation. For a native menu at a specific item or link, use Shift + right-click.

Outside Folio, Files works in the detected folder or Home. It can create a folder or text file, copy the path, show properties, open Home or Downloads and launch a terminal. Dialogs require Zenity. New items never overwrite existing files. The menu checks window address, process ID and focus before forwarding keyboard commands.

![Edit actions](docs/edit.png)

| Files | Display and power |
| --- | --- |
| ![Folio with Open With selected](docs/files.png) | ![Display and power submenu](docs/power.png) |

These previews use the live QML components with sample apps, a controlled backdrop and the Moonlit Ink theme.

Desktop actions cover terminals, screenshots, themes, display settings and power. Terminal actions use Omarchy's terminal working-directory helper. Editor detection uses the app class and terminal title. Editor actions resolve the Git root of the detected directory where possible. A GUI process directory can still differ from the open project. Browser actions include reviewing a selection, cleaning a selected URL and opening a private window.

Set `RADIAL_AGENT` in the daemon environment to choose an executable. The default is `claude`. The selection action reads primary selection first and falls back to clipboard text. Review the escaped preview in the terminal before approving the first 8,192 characters. For the default `claude` command, the selection goes to a one-shot review over stdin with built-in tools disabled. Other executables receive it as an argument visible to local process inspection. Avoid sending secrets.

## Architecture

One Quickshell daemon owns CLOSED, FAST_PULL, PINNED and BRANCH_LOCKED. Each output has a background input surface and a prewarmed transparent overlay. Closed overlays have an empty input region and no keyboard focus. Omarchy's bind_hold pairs press and release even when modifiers change. Bare right-click uses a compositor binding installed from `radial.lua` that captures the pointer and target at press time. Other triggers use the Hyprland request socket with a 350 ms timeout. Quickshell may log PeerClosedError when Hyprland closes a completed reply. The hub clamps in logical output coordinates.

Geometry.js computes the golden spiral and invisible angular sectors. Branch.js positions cards, separates overlapping rectangles and constructs the convex pointer corridor. ThemeManager watches rendered JSON and colors.toml. AppModel reads DesktopEntries and stores the last 100 requested app launches in `~/.local/state/omarchy-radial/mru.json`. ContextEngine uses Hyprland's active window and asynchronous probes. No Python service runs.

## Verify and troubleshoot

```sh
qs -c omarchy-radial ipc show
qs -c omarchy-radial ipc call radial toggle
qs -c omarchy-radial ipc call radial dismiss
hyprctl configerrors
node tests/geometry.mjs
node tests/branch.mjs
bash tests/install.sh
bash tests/interaction.sh
bash tests/selection.sh
bash tests/workflow.sh
```

The Node tests exercise sector boundaries, wheel normalization and 900 branch layouts. The installer test uses a temporary home with stubbed compositor commands. For live verification, check a pinned menu and a held flick on each monitor, switch between light and dark themes, and launch an app twice to check promotion. Verify Shift + right-click separately. The global binding replaces plain right-click and right-button drag in applications, including games, while installed.

Run `bash tests/timing.sh` for five visible test opens on the current monitor. Set `RADIAL_TEST_OUTPUT` to a monitor name and `RADIAL_TEST_SECONDS` to the desired duration per run for longer measurements. The isolated copy disables pointer and keyboard capture. Its frame counters cover the IPC handler through Qt frame swap. Command startup and physical display latency are outside this measurement. See [the specialist review](REVIEW.md) for results and limitations.

After changing QML, restart the daemon with the following commands.

```sh
qs -c omarchy-radial kill
sleep 1
qs -c omarchy-radial -d -n
```

## Uninstall

Run `./uninstall.sh` from this checkout. It stops the daemon, removes the managed bindings, autostart line and links, then reloads Hyprland. Launch history stays in place. The generated theme JSON expires on a subsequent theme change.
