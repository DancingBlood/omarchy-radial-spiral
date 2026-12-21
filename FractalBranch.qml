pragma ComponentBehavior: Bound
import QtQuick
import "Branch.js" as Branch

Item {
    id: fan
    required property var theme
    required property point anchorPoint
    required property point entryPoint
    required property point hubPoint
    required property point pointer
    required property var entries
    required property int selectedIndex
    signal choose(int index)
    signal highlight(int index)
    signal collapse()
    readonly property var cards: Branch.layout(anchorPoint, entries.length, width, height, hubPoint)
    readonly property var hull: Branch.corridor(anchorPoint, cards, entryPoint)

    onPointerChanged: {
        if (!visible || Branch.inside(hull, pointer)) grace.stop()
        else if (!grace.running) grace.start()
    }
    onVisibleChanged: grace.stop()
    Timer {
        id: grace
        interval: 180
        onTriggered: if (fan.visible && !Branch.inside(fan.hull, fan.pointer)) fan.collapse()
    }
    Repeater {
        model: fan.cards
        Rectangle {
            id: card
            required property int index
            required property var modelData
            readonly property bool active: fan.selectedIndex === index
            x: modelData.x
            y: modelData.y
            width: Branch.cardWidth
            height: Branch.cardHeight
            radius: 12
            NumberAnimation on opacity { from: .3; to: 1; duration: 135; easing.type: Easing.OutCubic }
            Behavior on color { ColorAnimation { duration: 95 } }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 3; height: card.active ? 25 : 8; radius: 1.5
                color: card.active ? fan.theme.signalColor : fan.theme.ion
                Behavior on height { NumberAnimation { duration: 115 } }
            }
            color: active ? Qt.tint(fan.theme.glass, Qt.alpha(fan.theme.accent, .2)) : fan.theme.glass
            border.color: active ? fan.theme.signalColor : Qt.alpha(fan.theme.ion,.48)
            HoverHandler { onHoveredChanged: if (hovered) fan.highlight(card.index) }
            MouseArea { anchors.fill: parent; onClicked: fan.choose(card.index) }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                x: 18
                width: parent.width - 28
                spacing: 2
                Text {
                    width: parent.width
                    text: fan.entries[card.index]?.title ?? ""
                    textFormat: Text.PlainText
                    color: fan.theme.fg
                    font.bold: true
                    font.pixelSize: 14
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: fan.entries[card.index]?.hint ?? ""
                    textFormat: Text.PlainText
                    color: fan.theme.fg
                    opacity: .82
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
        }
    }
}
