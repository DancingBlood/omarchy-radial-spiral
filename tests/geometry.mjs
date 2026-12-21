import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"
const api = vm.runInNewContext(readFileSync(new URL("../Geometry.js", import.meta.url), "utf8")
    + "\n;({sector,angle,radius,wrap,delta})")
assert.equal(api.radius(0),196)
for (let i=0;i<8;i++) {
    for (const f of [-.499,0,.499]) {
        const a = api.angle(i+f)
        assert.equal(api.sector(Math.cos(a),Math.sin(a)),i)
    }
    assert(api.radius(i)>api.radius(i+1))
    assert(api.radius(i)-29*(1-.30*i/7)*1.08>82)
}
assert.equal(api.wrap(0,0),-1)
assert.equal(api.wrap(-1,8),7)
for (const [p,a,result] of [[0,-120,1],[0,10,-1/12],[6.5,0,-.1],[2000,0,-1]]) {
    assert.equal(api.delta({pixelDelta:{y:p},angleDelta:{y:a}}),result)
}
const {nearestTarget,displayedNumber} = vm.runInNewContext(readFileSync(new URL("../Geometry.js", import.meta.url), "utf8")
    + "\n;({nearestTarget,displayedNumber})")
assert.equal(nearestTarget(99,0,100),-1)
assert.equal(displayedNumber(1,2,0),null)
for (let tick=-100;tick<=100;tick++) {
    const offset=tick/10
    for (let n=Math.ceil(offset); n<=offset+7; n++) {
        const u=n-offset, r=api.radius(u), a=api.angle(u)
        assert.equal(displayedNumber(r*Math.cos(a),r*Math.sin(a),offset),n+0)
    }
}
const badgeNumber=vm.runInNewContext(readFileSync(new URL("../Geometry.js",import.meta.url),"utf8")+"\n;badgeNumber")
for(let i=-100;i<100;i++) {
    const before=Array.from({length:11},(_,k)=>badgeNumber(k,i))
    const after=before.map((_,k)=>badgeNumber(k,i+1))
    assert.equal(before.filter((n,k)=>n!==after[k]).length,1)
    assert.deepEqual(before.sort((a,b)=>a-b),Array.from({length:11},(_,k)=>i-1+k))
}
for (const direction of [-1,1]) {
    let total=0
    for(let tick=0;tick<65;tick++) total+=api.delta({pixelDelta:{y:direction},angleDelta:{y:0}})
    assert(Math.abs(total+direction)<1e-9)
}
