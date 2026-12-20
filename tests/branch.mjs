import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"

const source = readFileSync(new URL("../Branch.js", import.meta.url), "utf8")
const {layout, corridor, inside, cardWidth:w, cardHeight:h} =
    vm.runInNewContext(source + "\n;({layout, corridor, inside, cardWidth, cardHeight})")
for (const [width, height] of [[800,600],[1600,1000],[1920,1080]]) {
    for (const x of [0,31,width/2,width-31,width]) {
        for (const y of [0,31,height/2,height-31,height]) {
            for (let n = 1; n <= 12; n++) {
                const hub = {x:Math.max(235,Math.min(width-235,x)), y:Math.max(235,Math.min(height-235,y))}
                const cards = layout({x,y},n,width,height,hub)
                const entry = {x:hub.x+110,y:hub.y-40}
                const hull = corridor({x,y}, cards,entry)
                assert.equal(cards.length,n)
                assert(!inside(hull,{x:-100,y:-100}))
                cards.forEach((a,i) => {
                    assert(Math.abs(a.x+w/2-hub.x)>=82+w/2 || Math.abs(a.y+h/2-hub.y)>=82+h/2)
                    assert(a.x >= 16 && a.x+w <= width-16 && a.y >= 16 && a.y+h <= height-16)
                    for (const b of cards.slice(i+1))
                        assert(Math.abs(a.x-b.x) >= w || Math.abs(a.y-b.y) >= h)
                    for (const u of [a.x,a.x+w])
                        for (const v of [a.y,a.y+h])
                            for (let t = 0; t <= 1; t += .125)
                                for (const p of [{x,y},entry])
                                    assert(inside(hull,{x:p.x+t*(u-p.x), y:p.y+t*(v-p.y)}))
                })
            }
        }
    }
}
