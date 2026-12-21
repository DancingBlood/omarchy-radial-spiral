pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

Item {
    id: hub
    required property ThemeManager theme
    required property int phase
    required property var hovered
    required property string section
    required property int sectionIndex
    required property point pointer
    width: 164
    height: 164

    function compact(value: string): string {
        const labels = {"New Terminal":"Terminal","Open a shell here":"New shell","Folio actions · Alt+Enter":"Alt+Enter","Into this folder · Ctrl+V":"Ctrl+V","Selected files · Ctrl+C":"Ctrl+C","Edit name · F2":"F2","Selected files · Ctrl+X":"Ctrl+X","Create here · Ctrl+Shift+N":"Ctrl+⇧+N","Screenshot Region":"Capture","Select an area":"Region","Theme Switcher":"Themes","Choose an Omarchy theme":"Palette","Display & Power":"Power","Lock or system menu":"System","Launch application":"Launch","Inspect selection · Space":"Space","Launch Agent":"Agent","Send Selection":"Ask","Copy Clean URL":"Clean URL","Private Window":"Private","Project Terminal":"Shell"}
        return labels[value] || value
    }
    readonly property bool locked: phase === Interaction.BRANCH_LOCKED
    readonly property bool pulling: phase === Interaction.FAST_PULL
    readonly property int activeButton: hit(pointer.x, pointer.y)
    readonly property var buttons: [
        { x: 0, y: -56, label: "Agent", path: "M10 1 Q11 9 19 10 Q11 11 10 19 Q9 11 1 10 Q9 9 10 1 Z" },
        { x: 56, y: 0, label: "Launcher", path: "M2 2 H8 V8 H2 Z M12 2 H18 V8 H12 Z M2 12 H8 V18 H2 Z M12 12 H18 V18 H12 Z" },
        { x: 0, y: 56, label: "Window", path: "M2 3 H18 V17 H2 Z M9 3 V17 M9 10 H18" },
        { x: -56, y: 0, label: locked ? "Back" : "Clipboard", path: locked ? "M9 4 L3 10 L9 16 M3 10 H18" : "M7 4 H3 V18 H17 V4 H13 M7 2 H13 V6 H7 Z M7 10 H13 M7 14 H11" }
    ]

    function hit(x: real, y: real): int {
        if (pulling || phase === Interaction.CLOSED) return -1
        if (Math.hypot(x,y) <= 31) return 0
        for (let i = 0; i < buttons.length; i++) {
            const b = buttons[i]
            if (Math.hypot(x-b.x,y-b.y) <= 23) return i+1
        }
        return -1
    }

    Rectangle {
        anchors.fill: parent
        radius: 82
        color: Qt.tint(hub.theme.glass,Qt.alpha(hub.theme.fg,.04))
        border.color: hub.theme.line
    }

    Repeater {
        model: hub.buttons
        Rectangle {
            id: button
            required property var modelData
            required property int index
            readonly property bool highlighted: hub.activeButton === index + 1
            x: 61 + modelData.x
            y: 61 + modelData.y
            width: 42
            height: 42
            radius: 21
            color: Qt.alpha(hub.theme.fg,highlighted ? .22 : .065)
            border.color: Qt.alpha(hub.theme.fg,.055)
            scale: highlighted ? 1.09 : 1
            opacity: hub.pulling ? .36 : 1
            Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 90 } }
            Shape {
                width: 20
                height: 20
                anchors.centerIn: parent
                ShapePath {
                    strokeColor: hub.theme.fg
                    strokeWidth: 1.65
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"
                    PathSvg { path: button.modelData.path }
                }
            }
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 62
        height: width
        radius: 31
        color: Qt.tint(hub.theme.bg, Qt.alpha(hub.theme.fg, hub.activeButton === 0 ? .16 : .09))
        border.color: Qt.alpha(hub.theme.fg,.18)
        Behavior on color { ColorAnimation { duration: 110 } }

        Column {
            anchors.centerIn: parent
            spacing: 2
            readonly property bool modeLabel: !hub.pulling && (hub.activeButton===0 || (hub.activeButton<0 && (!hub.hovered || hub.locked)))
            onTitleChanged: reveal.restart()
            readonly property string title: hub.pulling ? "CANCEL" : modeLabel ? hub.section
                : hub.activeButton > 0 ? hub.buttons[hub.activeButton-1].label
                : hub.hovered?.title ?? hub.section
            NumberAnimation on scale {
                id: reveal
                from: .85
                to: 1
                duration: 145
                easing.type: Easing.OutCubic
            }
            Text {
                width: 54
                text: hub.compact(parent.title)
                font.pixelSize: parent.modeLabel ? 13 : 10
                font.weight: Font.DemiBold
                color: hub.theme.fg
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 8
                elide: Text.ElideRight
            }
            Text {
                width: 54
                visible: !hub.pulling && !parent.modeLabel
                text: hub.activeButton > 0 ? "Key " + hub.activeButton
                    : hub.compact(hub.hovered?.hint ?? "")
                font.pixelSize: 10
                color: hub.theme.fg
                opacity: .84
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 8
                elide: Text.ElideRight
            }
            Row {
                visible: parent.modeLabel
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4
                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        width: 4; height: 4; radius: 2
                        color: hub.theme.fg
                        opacity: index===hub.sectionIndex ? 1 : .3
                    }
                }
            }
        }
    }
}
