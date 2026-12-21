function wrap(i,n) { return n ? ((i%n)+n)%n : -1 }
function angle(u) { return (u*45-30)*Math.PI/180 }
function radius(u) { return 101+95*Math.pow(1.61803398875,-u/2.65) }
function sector(x,y) {
    return wrap(Math.round((Math.atan2(y,x)*180/Math.PI+30)/45),8)
}
function delta(wheel) {
    const d = wheel.pixelDelta.y && Math.abs(wheel.angleDelta.y)<120 ? wheel.pixelDelta.y/65 : wheel.angleDelta.y/120
    return Math.max(-1,Math.min(1,-d))
}

function nearestTarget(index, offset, length) {
    return index + Math.round((offset-index)/length)*length
}

function displayedNumber(x,y,offset) {
    const distance = Math.hypot(x,y)
    if (distance<=82 || distance>radius(0)+36) return null
    const start = Math.round(offset)
    const position = (Math.atan2(y,x)*180/Math.PI+30)/45
    return start + wrap(Math.round(position+offset)-start,8)
}

function badgeNumber(index,offset) {
    const first=Math.floor(offset)-1
    return first+wrap(index-first,11)
}
