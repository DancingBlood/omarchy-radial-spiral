# Specialist review

Three independent AI reviewers took assigned roles before inspecting commit `03d648a`. Each reviewer graded its own area again after inspecting changes. These are expert-role assessments of code and tests. No human usability panel participated. A means excellent, B good, C material gaps, D unreliable and F absent.

| Specialist and feature | Before | After | Evidence or remaining concern |
| --- | --- | --- | --- |
| **Interaction design and accessibility** | | | |
| Spiral rendering | B | A− | Search wraps by the shortest route and skips long spins. |
| Hover labels | C | B+ | Labels follow the target. Query and hint have separate lines. |
| Center hub | B | B+ | Hovering the core reveals the primary action outside the small circle. |
| Fast Pull | B | B+ | A second review found an edge-return regression. Center and corner cancellation now have separate tests. |
| Scrolling | C | B+ | Moving badges use continuous angular positions. Dwell pauses during travel. |
| Filter and keyboard | D | A− | A click uses event coordinates. Enter uses the match. Slash starts literal search. |
| Branch layout | B | A− | The window branch starts at the south hub button. |
| Safe corridor | C | B+ | The hull includes the actual entry point. Tests trace both entry and parent to every card corner. |
| **Hyprland and Qt performance** | | | |
| Daemon and IPC | B | B+ | Bounded socket lookup with stale-reply protection. Normal disconnects can log a warning. |
| Native right-click and paired binds | B | B | Native routing preserved. Wallpaper restart and modifier-first release need more testing. |
| Multi-monitor and tether | B | A− | Small outputs scale and center on constrained axes. |
| Focus and state | C | B+ | Output removal dismisses the menu. Physical hot-unplug remains untested. |
| Latency and pacing | C | C+ | Socket lookup avoids spawning a process. End-to-end latency and sustained 120 fps remain unverified. |
| Theme adaptation | C | B+ | Missing files use the system palette. Contrast is checked against the base color. |
| Install and uninstall | C | B | Conflict preflight and managed markers protect existing lines. Older installs can explicitly adopt their lines. |
| **Developer workflow and privacy** | | | |
| Desktop actions | B | B | Native tools remain dependencies. Missing tools can still fail without feedback. |
| Terminal directory | C | B | Failed probes tell the user to reopen. Omarchy may fall back to Home. |
| Editor | C | B | Directory hints show the resolved path. A GUI process directory can differ from the project. |
| Browser and clean URL | D | B | Tests preserve fragments, duplicate keys, encoded delimiters and neighbors of bare tracking keys. |
| Agent handoff | C | B | Claude receives approved text through stdin. Other agents still receive arguments. |
| Clipboard | B | A | Confirmation identifies the source and discloses truncation. |
| Window commands | C | B | Float, fullscreen and pin target the captured window. Dispatcher construction passed without changing user windows. |
| Applications and history | B | B | Save failures trigger a notification. History records requested launches. |
| Documentation and tests | B | B | Added isolated interaction, selection, installer and timing checks. |

## Measurements

Ten alternating trials per cursor method returned ten valid coordinate pairs each. The process took 3–4 ms and the socket took 0–1 ms at millisecond resolution. The socket was selected. An initial socket prototype waiting for stream completion stalled, so the integrated reader buffers incoming data and validates the complete reply at disconnect.

Five isolated opens on the development machine took 8, 4, 4, 4 and 3 ms from daemon handling to Qt's first frame swap. The test saw 58–59 frame swaps per 771–772 ms run with repeated scroll input. A second five-run check on DP-5 measured 7, 3, 4, 3 and 4 ms. Both probes disabled input capture. These samples exclude Hyprland starting the IPC client and physical scanout. They cannot establish tail latency, physical trackpad feel or frame pacing at other refresh rates.
