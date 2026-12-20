import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    property int phase: Interaction.CLOSED
    property var output: null
    property point origin
    property point pointer
    property double started
    property var request: null
    readonly property var catalog: contextEngine.actions.concat(apps.entries,contextEngine.extras)
    property var activeMenu: null
    Timer { id: warmup; interval: 450; running: true }
    ThemeManager { id: paletteManager }
    AppModel { id: apps }
    ContextEngine { id: contextEngine }

    function closeMenu(): void {
        phase = Interaction.CLOSED
        output = null
        activeMenu = null
        request = null
    }
    function place(s: var, x: real, y: real): void {
        origin = Qt.point(x,y)
        pointer = origin
        output = s
    }
    Timer {
        interval: 5000
        running: root.phase === Interaction.FAST_PULL
        onTriggered: root.closeMenu()
    }
    function begin(fast: bool): void {
        closeMenu()
        started = Date.now()
        phase = fast ? Interaction.FAST_PULL : Interaction.PINNED
    }
    function finish(): void {
        if (phase !== Interaction.FAST_PULL) return
        if (activeMenu?.armed) {
            if (activeMenu.aim>=0) activeMenu.select(activeMenu.current)
            else closeMenu()
            return
        }
        if (Date.now() - started < 240) phase = Interaction.PINNED
        else closeMenu()
    }
    Component {
        id: lookup
        Process {
            id: proc
            command: ["hyprctl","cursorpos"]
            stdout: StdioCollector {
                onStreamFinished: {
                    if (root.request === proc) {
                        const [x,y] = text.trim().split(",").map(Number)
                        const s = Quickshell.screens.find(m => x >= m.x && y >= m.y && x < m.x+m.width && y < m.y+m.height)
                        if (s) root.place(s,x-s.x,y-s.y)
                        else root.closeMenu()
                        root.request = null
                    }
                    proc.destroy()
                }
            }
        }
    }
    IpcHandler {
        target: "radial"
        function open(mode: string): void {
            root.begin(mode === "fastpull")
            contextEngine.inspect(false)
            root.request = lookup.createObject(root)
            root.request.running = true
        }
        function release(): void { root.finish() }
        function toggle(): void { if (root.phase) root.closeMenu(); else open("pinned") }
        function dismiss(): void { root.closeMenu() }
    }
    component Surface: PanelWindow {
        required property var modelData
        screen: modelData
        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
    }
    Variants {
        model: Quickshell.screens
        Surface {
            id: desktop
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "radial-desktop"
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: e => {
                    root.begin(true)
                    contextEngine.inspect(true)
                    root.place(desktop.screen,e.x,e.y)
                }
                onPositionChanged: e => root.pointer = Qt.point(e.x,e.y)
                onReleased: root.finish()
                onCanceled: root.closeMenu()
            }
        }
    }
    Variants {
        model: Quickshell.screens
        Surface {
            id: overlay
            mask: Region { item: overlay.opened ? menu : null }
            readonly property bool opened: root.phase !== Interaction.CLOSED && root.output === modelData
            WlrLayershell.namespace: "radial-overlay"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            readonly property real hx: Math.max(235,Math.min(width-235,root.origin.x))
            readonly property real hy: Math.max(235,Math.min(height-235,root.origin.y))
            Rectangle {
                visible: overlay.opened
                x: root.origin.x
                y: root.origin.y
                width: Math.hypot(overlay.hx-x,overlay.hy-y)
                height: 1
                transformOrigin: Item.Left
                rotation: Math.atan2(overlay.hy-y,overlay.hx-x)*180/Math.PI
                color: paletteManager.line
            }
            SpiralMenu {
                id: menu
                visible: overlay.opened || warmup.running
                opacity: overlay.opened ? 1 : 0.001
                anchors.fill: parent
                theme: paletteManager
                items: root.catalog
                contextCount: contextEngine.actions.length
                contextName: contextEngine.contextName
                primaryTitle: items[0]?.title || ""
                hx: overlay.hx
                hy: overlay.hy
                phase: overlay.opened ? root.phase : Interaction.CLOSED
                pointer: root.pointer
                origin: root.origin
                focus: true
                Keys.onPressed: e => key(e)
                onActivate: entry => {
                    root.closeMenu()
                    if (entry.app) apps.launch(entry.app)
                    else contextEngine.run(entry.id)
                }
                onHubAction: i => {
                    if (i===0) menu.select(menu.items[0])
                    else if (i===3) menu.select(contextEngine.extras[0])
                    else { root.closeMenu(); contextEngine.run(["","ask","launcher","","clipboard"][i]) }
                }
                onLock: locked => root.phase = locked ? Interaction.BRANCH_LOCKED : Interaction.PINNED
                onDismiss: root.closeMenu()
            }
            onOpenedChanged: { menu.reset(); if (opened) root.activeMenu = menu }
            HoverHandler {
                enabled: overlay.opened
                onPointChanged: if (hovered) root.pointer = point.position
            }
        }
    }
}
