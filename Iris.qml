import QtQuick

Item {
    id: iris
    required property ThemeManager theme
    required property bool engaged
    required property bool running
    required property real bearing
    width: 164
    height: 164
    Canvas {
        id: base
        anchors.fill: parent
        property color ion: iris.theme.ion
        onIonChanged: requestPaint()
        property color field: iris.theme.field
        onFieldChanged: requestPaint()
        onPaint: {
            const c=getContext("2d")
            c.reset()
            c.translate(82,82)
            const g=c.createRadialGradient(0,0,24,0,0,82)
            g.addColorStop(0,iris.theme.bg)
            g.addColorStop(.2,Qt.tint(iris.theme.bg,Qt.alpha(ion,.34)))
            g.addColorStop(.46,Qt.tint(iris.theme.bg,Qt.alpha(field,.26)))
            g.addColorStop(.78,iris.theme.bg)
            g.addColorStop(1,Qt.tint(iris.theme.bg,Qt.alpha(ion,.13)))
            c.fillStyle=g
            c.beginPath()
            c.arc(0,0,82,0,Math.PI*2)
            c.fill()
            for(let j=0;j<4;j++) {
                c.rotate(Math.PI/2)
                for(let i=0;i<=12;i++) {
                    const t=i/12
                    c.beginPath()
                    c.moveTo(32+27*t,10+20*t)
                    c.bezierCurveTo(43+22*t,32+10*t,41+4*t,48+17*t,11+20*t,32+27*t)
                    c.lineWidth=.8
                    c.strokeStyle=Qt.alpha(ion,.16+.45*t)
                    c.stroke()
                }
                c.fillStyle=ion
                c.beginPath()
                c.moveTo(55,55)
                c.lineTo(51,47)
                c.lineTo(47,51)
                c.closePath()
                c.fill()
            }
        }
    }
    Canvas {
        id: corona
        anchors.centerIn: parent
        width: 96
        height: 96
        property color energy: iris.engaged ? iris.theme.signalColor : iris.theme.ion
        onEnergyChanged: requestPaint()
        onPaint: {
            const c=getContext("2d")
            c.reset()
            c.translate(48,48)
            for(let i=0;i<144;i++) {
                c.rotate(Math.PI/72)
                const power=Math.pow(Math.cos(i*Math.PI/36),8)
                c.fillStyle=Qt.alpha(energy,.42+.5*power)
                c.fillRect(32,-.45,2+power*6,.9)
            }
        }
        RotationAnimator on rotation {
            from: 0; to: 360; duration: 25000
            loops: Animation.Infinite
            running: iris.running && iris.visible
        }
    }
    Item {
        anchors.fill: parent
        rotation: iris.bearing
        visible: iris.engaged
        Rectangle {
            x: 160; y: 79; width: 6; height: 6
            rotation: 45
            color: iris.theme.signalColor
        }
    }
}
