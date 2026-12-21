import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: lens
    required property ThemeManager theme
    required property var entry
    required property bool active
    Rectangle {
        anchors.fill: parent
        radius: width/2
        color: Qt.tint(lens.theme.glass,Qt.alpha(lens.theme.fg,lens.active ? .18 : .045))
        border.color: lens.active ? lens.theme.fg : lens.theme.line
        Behavior on color { ColorAnimation { duration: 95 } }
        Loader {
            anchors.centerIn: parent
            sourceComponent: lens.entry?.app ? application : symbol
        }
        Component {
            id: application
            IconImage {
                implicitSize: 32
                asynchronous: source.toString().startsWith("file:")
                source: Quickshell.iconPath(lens.entry?.icon || "application-x-executable","application-x-executable")
            }
        }
        Component {
            id: symbol
            Glyph {
                name: lens.entry?.glyph || lens.entry?.id || "agent"
                ink: lens.theme.fg
                scale: 1.13
            }
        }
        Row {
            visible: !!lens.entry?.children
            anchors.horizontalCenter: parent.horizontalCenter
            y: 46
            spacing: 3
            Repeater {
                model: 3
                Rectangle { width: 3; height: 3; radius: 2; color: lens.theme.fg }
            }
        }
    }
}
