const phi = 1.61803398875
var cardWidth = Math.round(280 / phi)
var cardHeight = Math.round(88 / phi)
const gap = 8
const pad = 16

function clamp(x, lo, hi) {
    return Math.max(lo, Math.min(x, hi))
}

function layout(parent, count, width, height, hub) {
    if (!count) return []
    const dx = cardWidth + gap
    const dy = cardHeight + gap
    const limitX = width - pad - cardWidth
    const limitY = height - pad - cardHeight
    const inward = Math.atan2(height / 2 - parent.y, width / 2 - parent.x)
    const room = parent.x>265 && parent.x<width-265 && parent.y>200 && parent.y<height-200
    const direction = hub && room ? Math.atan2(parent.y-hub.y,parent.x-hub.x) : inward
    const step = Math.min(.55, Math.PI / Math.max(1, count - 1))
    const cards = []
    for (let i = 0; i < count; ++i) {
        const a = direction + (i - (count - 1) / 2) * step
        cards.push({
            x: clamp(parent.x + 148 * Math.cos(a) - cardWidth / 2, pad, limitX),
            y: clamp(parent.y + 148 * Math.sin(a) - cardHeight / 2, pad, limitY)
        })
    }
    for (let pass = 0; pass < 48; ++pass) {
        let clear = true
        for (let i = 0; i < count; ++i) {
            const a = cards[i]
            if (hub) {
                const x = a.x + cardWidth/2 - hub.x, y = a.y + cardHeight/2 - hub.y
                const ox = cardWidth/2 + 86 - Math.abs(x), oy = cardHeight/2 + 86 - Math.abs(y)
                if (ox>0 && oy>0) {
                    clear = false
                    if (ox<oy) a.x += x<0 ? -ox : ox
                    else a.y += y<0 ? -oy : oy
                    a.x = clamp(a.x,pad,limitX)
                    a.y = clamp(a.y,pad,limitY)
                }
            }
            for (let j = i + 1; j < count; ++j) {
                const b = cards[j]
                const ox = dx - Math.abs(a.x - b.x)
                const oy = dy - Math.abs(a.y - b.y)
                if (ox <= .5 || oy <= .5) continue
                clear = false
                const axis = ox < oy ? "x" : "y"
                const delta = Math.ceil(Math.min(ox, oy) / 2) * (a[axis] < b[axis] ? 1 : -1)
                const limit = axis === "x" ? limitX : limitY
                a[axis] = clamp(a[axis] - delta, pad, limit)
                b[axis] = clamp(b[axis] + delta, pad, limit)
            }
        }
        if (clear) return cards
    }
    if (hub) {
        const free = []
        for (let y=pad;y<=limitY;y+=dy) for (let x=pad;x<=limitX;x+=dx) {
            if (Math.abs(x+cardWidth/2-hub.x)>86+cardWidth/2 || Math.abs(y+cardHeight/2-hub.y)>86+cardHeight/2)
                free.push({x,y,d:Math.hypot(x+cardWidth/2-parent.x,y+cardHeight/2-parent.y)})
        }
        if (free.length>=count) return free.sort((a,b)=>a.d-b.d).slice(0,count)
    }
    const rows = Math.min(count, Math.floor((height - 2 * pad + gap) / dy))
    const cols = Math.ceil(count / rows)
    const x = clamp(parent.x + (Math.cos(direction) >= 0 ? 40 : -40 - cols * dx), pad, limitX - (cols - 1) * dx)
    const y = clamp(parent.y - rows * dy / 2, pad, limitY - (rows - 1) * dy)
    return cards.map((_, i) => ({x: x + Math.floor(i / rows) * dx, y: y + (i % rows) * dy}))
}

function cross(a, b, p) {
    return (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x)
}

function corridor(parent, cards, entry) {
    const points = []
    function corners(x, y, w, h) {
        for (const px of [x, x+w])
            for (const py of [y, y+h]) points.push({x:px, y:py})
    }
    corners(parent.x - 32, parent.y - 32, 64, 64)
    if (entry) corners(entry.x-6,entry.y-6,12,12)
    for (const c of cards) corners(c.x, c.y, cardWidth, cardHeight)
    points.sort((a,b) => a.x - b.x || a.y - b.y)
    function chain() {
        const side = []
        for (const p of points) {
            while (side.length > 1 && cross(side[side.length-2], side[side.length-1], p) <= 0)
                side.pop()
            side.push(p)
        }
        side.pop()
        return side
    }
    const bottom = chain()
    points.reverse()
    return bottom.concat(chain())
}

function inside(hull, p) {
    return hull.every((v,i) => cross(v, hull[(i+1)%hull.length], p) >= -1e-6)
}
