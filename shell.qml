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
    property var activeMenu: null
    ThemeManager { id: paletteManager }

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
            visible: root.phase !== Interaction.CLOSED && root.output === modelData
            WlrLayershell.namespace: "radial-overlay"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            readonly property real hx: Math.max(235,Math.min(width-235,root.origin.x))
            readonly property real hy: Math.max(235,Math.min(height-235,root.origin.y))
            Rectangle {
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
                anchors.fill: parent
                theme: paletteManager
                items: Array.from({length: 16}, (_,i) => ({title:"Slot "+i,hint:"Test",icon:"folder",children:i===0?[1,2,3,4].map(n=>({title:"Card "+n,hint:"Choose"})):null}))
                contextName: "Desktop"
                primaryTitle: "Open"
                hx: overlay.hx
                hy: overlay.hy
                phase: root.phase
                pointer: root.pointer
                origin: root.origin
                focus: true
                Keys.onPressed: e => key(e)
                onActivate: entry => { console.log("chosen",entry.title); root.closeMenu() }
                onHubAction: i => root.closeMenu()
                onLock: locked => root.phase = locked ? Interaction.BRANCH_LOCKED : Interaction.PINNED
                onDismiss: root.closeMenu()
            }
            onVisibleChanged: if (visible) { menu.reset(); root.activeMenu = menu }
            HoverHandler {
                onPointChanged: if (hovered) root.pointer = point.position
            }
        }
    }
}
