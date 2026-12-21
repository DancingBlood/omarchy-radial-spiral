import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    id: root
    property int phase: Interaction.CLOSED
    property var output: null
    property point origin
    property point pointer
    property double started
    property var request: null
    readonly property var catalog: contextEngine.catalog(apps.entries)
    property var activeMenu: null
    Timer { id: warmup; interval: 450; running: true }
    ThemeManager { id: paletteManager }
    AppModel { id: apps }
    ContextEngine { id: contextEngine }

    function closeMenu(): void {
        phase = Interaction.CLOSED
        output = null
        activeMenu = null
        if (request) {
            const old = request
            request = null
            old.destroy()
        }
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
    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (root.phase!==Interaction.CLOSED && !root.request && !Quickshell.screens.includes(root.output))
                root.closeMenu()
        }
    }
    Timer {
        interval: 350
        running: root.request!==null
        onTriggered: root.closeMenu()
    }
    Component {
        id: lookup
        Socket {
            id: socket
            path: Hyprland.requestSocketPath
            parser: StdioCollector { id: reply; waitForEnd: false }
            onConnectionStateChanged: {
                if (connected) {
                    write("/cursorpos")
                    flush()
                } else finishLookup()
            }
            onError: finishLookup()
            function finishLookup(): void {
                if (root.request!==socket) return
                root.request=null
                const match=/^(-?\d+),\s*(-?\d+)$/.exec(reply.text.trim())
                const x=Number(match?.[1]), y=Number(match?.[2])
                const screen=Quickshell.screens.find(m=>x>=m.x && y>=m.y && x<m.x+m.width && y<m.y+m.height)
                if (screen) root.place(screen,x-screen.x,y-screen.y)
                else root.closeMenu()
                socket.destroy()
            }
        }
    }
    IpcHandler {
        target: "radial"
        function open(mode: string): void {
            const click=/^click:(-?\d+):(-?\d+):(desktop|0x[0-9a-f]+)(?::(\d+):([a-z0-9_.-]*))?$/i.exec(mode)
            if (click) {
                if (root.phase!==Interaction.CLOSED) { root.closeMenu(); return }
                const x=Number(click[1]), y=Number(click[2])
                const output=Quickshell.screens.find(m=>x>=m.x && y>=m.y && x<m.x+m.width && y<m.y+m.height)
                if (!output) return
                root.begin(true)
                contextEngine.inspect(click[3]==="desktop",click[3],Number(click[4]),click[5])
                root.place(output,x-output.x,y-output.y)
                return
            }
            root.begin(mode === "fastpull")
            contextEngine.inspect(false)
            root.request = lookup.createObject(root)
            root.request.connected = true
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
            readonly property real hx: width<470 ? width/2 : Math.max(235,Math.min(width-235,root.origin.x))
            readonly property real hy: height<470 ? height/2 : Math.max(235,Math.min(height-235,root.origin.y))
            SpiralMenu {
                id: menu
                visible: overlay.opened || warmup.running
                opacity: overlay.opened ? 1 : 0.001
                scale: Math.min(1,overlay.width/470,overlay.height/470)
                transformOrigin: Item.TopLeft
                width: overlay.width/scale
                height: overlay.height/scale
                theme: paletteManager
                items: root.catalog
                section: contextEngine.section
                onSwitchSection: value => contextEngine.section=value
                contextName: contextEngine.contextName
                primaryTitle: items[0]?.title || ""
                hx: overlay.hx/scale
                hy: overlay.hy/scale
                phase: overlay.opened ? root.phase : Interaction.CLOSED
                pointer: Qt.point(root.pointer.x/scale,root.pointer.y/scale)
                origin: Qt.point(root.origin.x/scale,root.origin.y/scale)
                focus: true
                Keys.onPressed: e => key(e)
                onActivate: entry => {
                    root.closeMenu()
                    if (entry.app) apps.launch(entry.app)
                    else contextEngine.run(entry.id)
                }
                onHubAction: i => {
                    if (i===0) menu.select(menu.items[0])
                    else if (i===3) menu.select(contextEngine.extras[0],null,Qt.point(menu.hx,menu.hy+56))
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
