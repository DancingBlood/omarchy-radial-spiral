import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets

Item {
    id: lens
    required property ThemeManager theme
    required property var entry
    required property bool active
    required property bool focal
    readonly property color energy: active ? theme.signalColor : theme.ion
    Halo {
        anchors.centerIn: parent
        energy: lens.energy
        opacity: lens.active ? 1 : lens.focal ? .38 : 0
        Behavior on opacity { NumberAnimation { duration: 110 } }
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: -4
        radius: width/2
        color: "transparent"
        border.color: Qt.alpha(lens.energy,lens.active ? .98 : .52)
        visible: lens.focal || lens.active
        layer.enabled: visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: lens.energy
            shadowBlur: .55
            shadowOpacity: 1
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: width/2
        border.color: lens.active ? lens.energy : Qt.alpha(lens.theme.ion,.64)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.tint(lens.theme.bg,Qt.alpha(lens.theme.fg,.29)) }
            GradientStop { position: .42; color: Qt.tint(lens.theme.bg,Qt.alpha(lens.energy,lens.active ? .31 : .09)) }
            GradientStop { position: .67; color: lens.theme.bg }
            GradientStop { position: 1; color: Qt.tint(lens.theme.bg,Qt.alpha(lens.theme.field,.33)) }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 4
            radius: width/2
            color: Qt.alpha(lens.theme.bg,.32)
            border.color: Qt.alpha(lens.theme.fg,.14)
        }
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
                Rectangle { width: 3; height: 3; radius: 2; color: lens.energy }
            }
        }
    }
}
