pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import "Geometry.js" as G

Item {
    id: menu
    required property var theme
    required property var items
    required property int contextCount
    required property int phase
    required property point pointer
    required property point origin
    required property real hx
    required property real hy
    required property string contextName
    required property string primaryTitle
    signal activate(var entry)
    signal hubAction(int index)
    signal dismiss()
    signal lock(bool locked)

    property real target: 0
    property real offset: target
    Behavior on offset { NumberAnimation { duration: 145; easing.type: Easing.OutCubic } }
    property string query: ""
    property int keyboard: -1
    property var parentEntry: null
    property point anchorPoint
    property int childIndex: 0
    readonly property real dx: pointer.x-hx
    readonly property real dy: pointer.y-hy
    readonly property real distance: Math.hypot(dx,dy)
    readonly property bool armed: Math.hypot(pointer.x-origin.x,pointer.y-origin.y)>22
    readonly property int aim: distance>82 && armed ? G.sector(dx,dy) : -1
    readonly property int slotIndex: phase === Interaction.FAST_PULL ? aim :
        keyboard >= 0 ? keyboard : armed && distance>82 && distance<240 ? G.sector(dx,dy) : -1
    readonly property int index: slotIndex<0 || noMatch ? -1 : G.wrap(Math.round(keyboard>=0 ? target : offset)+slotIndex,items.length)
    readonly property bool noMatch: query.length>0 && keyboard<0
    readonly property var current: items[index] ?? null
    readonly property bool locked: phase === Interaction.BRANCH_LOCKED
    onPointerChanged: if (!query && !locked) keyboard = -1
    Timer {
        id: settle
        interval: 110
        onTriggered: menu.target = Math.round(menu.target)
    }
    Timer {
        id: dwell
        interval: 140
        onTriggered: if (menu.phase === Interaction.PINNED && menu.current?.children && menu.keyboard < 0)
                         menu.select(menu.current)
    }
    onCurrentChanged: {
        dwell.stop()
        if (current?.children && phase === Interaction.PINNED && keyboard<0) dwell.restart()
    }
    function reset(): void {
        settle.stop()
        dwell.stop()
        query = ""
        keyboard = -1
        parentEntry = null
        target = 0
    }
    function back(): void {
        lock(false)
        parentEntry = null
    }
    function select(entry: var): void {
        if (!entry) return
        if (!entry.children) { activate(entry); return }
        settle.stop()
        target = Math.round(target)
        const u = Math.max(0,slotIndex)
        anchorPoint = Qt.point(hx+G.radius(u)*Math.cos(G.angle(u)),hy+G.radius(u)*Math.sin(G.angle(u)))
        childIndex = 0
        parentEntry = entry
        lock(true)
    }
    function filter(value: string): void {
        settle.stop()
        query = value
        keyboard = -1
        if (!value) return
        let best = Infinity
        for (let i=0;i<items.length;i++) {
            const score = items[i].title.toLowerCase().indexOf(value.toLowerCase())
            if (score>=0 && score<best) {
                best = score
                target = i
                keyboard = 0
            }
        }
    }
    function key(e: var): void {
        e.accepted = true
        if (e.key === Qt.Key_Escape) {
            if (locked) back()
            else if (query) filter("")
            else dismiss()
            return
        }
        if (phase === Interaction.FAST_PULL) return
        const enter = e.key===Qt.Key_Return || e.key===Qt.Key_Enter || e.key===Qt.Key_Right
        const step = e.key===Qt.Key_Up || e.key===Qt.Key_Left ? -1 : e.key===Qt.Key_Down ? 1 : 0
        if (locked) {
            if (enter) activate(parentEntry.children[childIndex])
            else if (e.key===Qt.Key_Left || e.key===Qt.Key_Backspace) back()
            else childIndex = G.wrap(childIndex+step,parentEntry.children.length)
        } else if (enter) {
            if (!noMatch) select(current ?? items[G.wrap(Math.round(target),items.length)])
        } else if (e.key===Qt.Key_Backspace) filter(query.slice(0,-1))
        else if (!query && /^[1-4]$/.test(e.text)) hubAction(Number(e.text))
        else if (!query && (step || e.text==="j" || e.text==="k")) {
            keyboard = 0
            target = Math.round(target)+(step || (e.text==="j" ? 1 : -1))
        } else if (e.text && e.text>=" " && query.length<48) filter(query+e.text)
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: e => {
            const hit = hub.hit(e.x-menu.hx,e.y-menu.hy)
            if (menu.locked) menu.back()
            else if (menu.phase === Interaction.PINNED) {
                if (e.button!==Qt.LeftButton) menu.dismiss()
                else if (hit>=0) menu.hubAction(hit)
                else if (menu.distance<=240 && menu.current) menu.select(menu.current)
                else menu.dismiss()
            }
        }
        onWheel: e => {
            if (menu.locked) { menu.back(); return }
            if (menu.phase !== Interaction.PINNED) return
            menu.filter("")
            menu.target += G.delta(e)
            settle.restart()
        }
    }
    Repeater {
        model: 11
        delegate: Item {
            id: badge
            required property int index
            readonly property int number: Math.floor(menu.offset)+index-1
            readonly property real u: number-menu.offset
            readonly property var entry: menu.items[G.wrap(number,menu.items.length)]
            readonly property bool active: menu.index>=0 && number===Math.round(menu.keyboard>=0 ? menu.target : menu.offset)+menu.slotIndex && !menu.locked
            readonly property real tail: Math.max(0,(u-7)/2)
            readonly property real exitAmount: Math.max(0,-u)
            readonly property real blurSize: tail ? 2+8*tail : 14*exitAmount
            property real lift: active ? 1.15 : 1
            Behavior on lift { SpringAnimation { spring: 4; damping: .32 } }
            width: 58
            height: width
            x: menu.hx+G.radius(u)*Math.cos(G.angle(u))-29
            y: menu.hy+G.radius(u)*Math.sin(G.angle(u))-29
            visible: !!entry && u>=-1 && u<=9
            opacity: tail ? .65*(1-tail) : u<0 ? 1-exitAmount : 1-.35*u/7
            scale: lift*(tail ? .62-.32*tail : u<0 ? 1+.18*exitAmount : 1-.38*u/7)
            z: active ? 2 : 1
            layer.enabled: blurSize>0 && visible
            layer.effect: MultiEffect { blurEnabled: true; blurMax: 16; blur: badge.blurSize/16 }
            Rectangle {
                visible: G.wrap(badge.number,menu.items.length)===menu.contextCount
                x: 26; y: -9; width: 6; height: 6; radius: 3
                color: menu.theme.accent
                layer.enabled: visible
                layer.effect: MultiEffect { shadowEnabled: true; shadowColor: menu.theme.accent; shadowBlur: .7 }
            }
            Rectangle {
                anchors.fill: parent
                radius: 29
                color: menu.theme.glass
                border.color: badge.active || Math.abs(badge.u)<.2 ? menu.theme.accent : menu.theme.line
                border.width: badge.active ? 2 : 1
                layer.enabled: badge.active
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: menu.theme.accent
                    shadowBlur: .8
                    shadowOpacity: .8
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 40; height: 40; radius: 20
                    color: Qt.alpha(menu.theme.fg, .15)
                }
                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 31
                    source: Quickshell.iconPath(badge.entry?.icon || "application-x-executable","application-x-executable")
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    color: menu.theme.fg
                    text: badge.entry?.children ? "•••" : ""
                    font.pixelSize: 9
                }
            }
        }
    }
    CenterHub {
        id: hub
        x: menu.hx-82
        y: menu.hy-82
        theme: menu.theme
        phase: menu.phase
        pointer: Qt.point(menu.dx,menu.dy)
        hovered: menu.current
        contextName: menu.contextName
        primaryTitle: menu.primaryTitle
    }
    Rectangle {
        z: 3
        visible: !menu.locked && (!!menu.current || !!menu.query)
        width: 200
        height: 49
        radius: 16
        x: Math.max(16,Math.min(menu.width-width-16,menu.hx-width/2))
        y: Math.max(16,Math.min(menu.height-height-16,menu.hy>300 ? menu.hy-285 : menu.hy+236))
        color: menu.theme.glass
        border.color: menu.theme.line
        Column {
            anchors.centerIn: parent
            Repeater {
                model: [menu.current?.title ?? "No matches", menu.query || menu.current?.hint || ""]
                Text {
                    required property int index
                    required property string modelData
                    width: 180
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: modelData
                    textFormat: Text.PlainText
                    color: menu.theme.fg
                    font.bold: index===0
                    font.pixelSize: index===0 ? 14 : 12
                }
            }
        }
    }
    Loader {
        anchors.fill: parent
        z: 4
        active: menu.locked && !!menu.parentEntry
        sourceComponent: FractalBranch {
            theme: menu.theme
            anchorPoint: menu.anchorPoint
            hubPoint: Qt.point(menu.hx,menu.hy)
            pointer: menu.pointer
            entries: menu.parentEntry?.children ?? []
            selectedIndex: menu.childIndex
            onChoose: i => menu.activate(entries[i])
            onCollapse: menu.back()
        }
    }
}
