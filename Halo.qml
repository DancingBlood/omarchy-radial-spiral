import QtQuick

Canvas {
    id: halo
    required property color energy
    width: 138
    height: width
    onEnergyChanged: requestPaint()
    onPaint: {
        const c=getContext("2d")
        c.reset()
        c.translate(width/2,height/2)
        const glow=c.createRadialGradient(0,0,18,0,0,width/2)
        glow.addColorStop(0,Qt.alpha(energy,.1))
        glow.addColorStop(.22,Qt.alpha(energy,.62))
        glow.addColorStop(.45,Qt.alpha(energy,.18))
        glow.addColorStop(1,Qt.alpha(energy,0))
        c.fillStyle=glow
        c.fillRect(-69,-69,138,138)
        for (let i=0;i<4;i++){
            c.rotate(Math.PI/2)
            c.beginPath()
            c.arc(0,0,35,.43,1.14)
            c.lineWidth=1.8
            c.strokeStyle=energy
            c.stroke()
        }
    }
}
