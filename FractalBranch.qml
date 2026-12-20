pragma ComponentBehavior: Bound
import QtQuick
import "Branch.js" as Branch

Item {
    id: fan
    required property var theme
    required property point anchorPoint
    required property point hubPoint
    required property point pointer
    required property var entries
    required property int selectedIndex
    signal choose(int index)
    signal collapse()
    readonly property var cards: Branch.layout(anchorPoint, entries.length, width, height, hubPoint)
    readonly property var hull: Branch.corridor(anchorPoint, cards)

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
            readonly property bool active: hover.hovered || (fan.selectedIndex === index && !fan.cards.some(c => fan.pointer.x>=c.x && fan.pointer.x<=c.x+card.width && fan.pointer.y>=c.y && fan.pointer.y<=c.y+card.height))
            x: modelData.x
            y: modelData.y
            width: Branch.cardWidth
            height: Branch.cardHeight
            radius: 15
            color: active ? Qt.tint(fan.theme.glass, Qt.alpha(fan.theme.accent, .2)) : fan.theme.glass
            border.color: active ? fan.theme.accent : fan.theme.line
            HoverHandler { id: hover }
            MouseArea { anchors.fill: parent; onClicked: fan.choose(card.index) }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                x: 12
                width: parent.width - 24
                spacing: 2
                Text {
                    width: parent.width
                    text: fan.entries[card.index]?.title ?? ""
                    color: fan.theme.fg
                    font.bold: true
                    font.pixelSize: 14
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: fan.entries[card.index]?.hint ?? ""
                    color: fan.theme.fg
                    opacity: .82
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
        }
    }
}
