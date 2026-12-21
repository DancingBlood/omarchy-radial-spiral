import QtQuick
import "Geometry.js" as G

Canvas {
    id: orbit
    required property ThemeManager theme
    width: 560
    height: 560
    property color trace: theme.ion
    property color base: theme.bg
    onTraceChanged: requestPaint()
    onBaseChanged: requestPaint()
    Connections {
        target: orbit.theme
        function onPaletteDataChanged() { orbit.requestPaint() }
    }
    onPaint: {
        const c=getContext("2d")
        c.reset()
        c.translate(280,280)
        const veil=c.createRadialGradient(0,0,55,0,0,278)
        veil.addColorStop(0,Qt.alpha(theme.bg,.98))
        veil.addColorStop(.52,Qt.alpha(theme.bg,.85))
        veil.addColorStop(.8,Qt.alpha(theme.bg,.47))
        veil.addColorStop(1,Qt.alpha(theme.bg,0))
        c.fillStyle=veil
        c.fillRect(-280,-280,560,560)
        function arc(r,start,end,w,color) {
            c.beginPath()
            c.arc(0,0,r,start,end)
            c.strokeStyle=color
            c.lineWidth=w
            c.stroke()
        }
        for (let i=0;i<180;i++) {
            const a=2.39996323*i
            const r=104+((i*67)%130)
            const size=i%9===0 ? 1.7 : .95
            c.fillStyle=Qt.alpha(theme.ion,i%9===0 ? .72 : .32)
            c.fillRect(r*Math.cos(a),r*Math.sin(a),size,size)
        }
        for (let i=0;i<3;i++) {
            const start=-.88+i*.46
            arc(218,start,start+.32,1,Qt.alpha(theme.ion,.27))
            for (let k=0;k<17;k++) {
                const a=start+.018*k
                arc(223,a,a+.005,k%4 ? 2 : 5,Qt.alpha(theme.ion,k%4 ? .4 : .77))
            }
        }
        for (let k=0;k<4;k++) {
            const a=k*Math.PI/2
            arc(87,a+.14,a+1.43,1,Qt.alpha(theme.ion,.6))
            arc(90,a+.53,a+.79,2,theme.ion)
            arc(90,a+.83,a+1.04,2,theme.field)
            for(let i=0;i<13;i++)
                arc(96,a+.43+i*.059,a+.445+i*.059,1.7,Qt.alpha(theme.ion,.65))
        }
        for (let line=0;line<3;line++) {
            c.beginPath()
            for(let n=-45;n<=840;n++) {
                const u=n/100
                const r=G.radius(u)+(line-1)*(4+2*Math.cos(u*5))
                const a=G.angle(u)
                const x=r*Math.cos(a), y=r*Math.sin(a)
                if (n===-45) c.moveTo(x,y)
                else c.lineTo(x,y)
            }
            c.lineWidth=line===1 ? 1.3 : .75
            c.strokeStyle=Qt.alpha(line===1 ? theme.ion : theme.field,line===1 ? .53 : .38)
            c.stroke()
        }
        for(let i=0;i<8;i++) {
            const u=i+.5
            c.save()
            c.rotate(G.angle(u))
            c.translate(G.radius(u),0)
            c.rotate(Math.PI/4)
            c.fillStyle=theme.ion
            c.fillRect(-1.6,-1.6,3.2,3.2)
            c.restore()
        }
    }
}
