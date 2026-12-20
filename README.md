# Omarchy Radial Spiral

Right-click the wallpaper for a spiral launcher. Hold **Super + Alt + right-click** over an app to aim at one of eight actions. A quick click leaves the menu open. Ordinary right-clicks inside applications keep their native menus, including app-specific editing and file commands. Super + right-click keeps Omarchy's window resize binding.

## Install

Tested on Omarchy 4.6.1, Hyprland 0.57.2 with Lua bindings, and Omarchy Quickshell 0.3.2. Requires Omarchy's shell utilities, Bash, wl-clipboard and a terminal. Individual tools such as lazygit and coding agents are optional.

```sh
git clone https://github.com/DancingBlood/omarchy-radial-spiral.git
cd omarchy-radial-spiral
./install.sh
```

Use `./install.sh --thumb` to also bind mouse button 276. Check whether another app needs that button first. The installer links this checkout into `~/.config/quickshell/omarchy-radial`, links the user theme template, appends a paired binding and an autostart command, reloads Hyprland and starts the daemon. Keep the checkout in place. Older .conf configurations require manual integration.

## Use the menu

| Input | Result |
| --- | --- |
| Flick and release | Run the aimed action or open its branch |
| Hold and release in the hub | Cancel |
| Quick right-click without moving | Pin the menu |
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

The first character reserves j, k and digits 1–4 for shortcuts. Once a query starts, those characters become text. Scroll backward from the start to reach additional actions such as Agents and Quick Capture.

Desktop actions cover terminals, screenshots, themes, display settings and power. Terminal actions use Omarchy's terminal working-directory helper. Editor detection uses the app class and terminal title. A GUI editor's process directory can differ from its project. Browser actions include reviewing a selection, cleaning a selected URL and opening a private window.

Set `RADIAL_AGENT` in the daemon environment to choose an executable. The default is `claude`. The selection action reads primary selection first and falls back to clipboard text. Review the escaped preview in the terminal before approving the first 8,192 characters. Approved text is passed as an argument to the agent and may be visible to local process inspection. Avoid sending secrets.

## Architecture

One Quickshell daemon owns CLOSED, FAST_PULL, PINNED and BRANCH_LOCKED. Each output has a background input surface and a prewarmed transparent overlay. Closed overlays have an empty input region and no keyboard focus. Omarchy's bind_hold pairs press and release even when modifiers change. Cursor lookup runs asynchronously. The hub clamps in logical output coordinates while a tether marks the original click.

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
```

The Node tests exercise sector boundaries, wheel normalization and 900 branch layouts. The installer test uses a temporary home with stubbed compositor commands. For live verification, check a pinned menu and a held flick on each monitor, switch between light and dark themes, and launch an app twice to check promotion. Verify app-specific right-clicks separately.

The development machine recorded 7–8 ms from IPC handling to the first Qt frame swap over five prewarmed opens with keyboard focus disabled. This excludes starting the IPC client and display scanout. Physical trackpad behavior, end-to-end latency and sustained 120 fps remain unverified. Some installed SVG icons produced Qt path warnings.

After changing QML, restart the daemon with the following commands.

```sh
qs -c omarchy-radial kill
sleep 1
qs -c omarchy-radial -d -n
```

## Uninstall

Run `./uninstall.sh` from this checkout. It stops the daemon, removes the matching bindings, autostart line and links, then reloads Hyprland. Launch history stays in place. The generated theme JSON expires on a subsequent theme change.
