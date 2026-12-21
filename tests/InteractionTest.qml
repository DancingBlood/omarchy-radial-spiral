import QtQuick
import Quickshell

ShellRoot {
    ThemeManager { id: colors }
    ContextEngine { id: engine }
    SpiralMenu {
        id: menu
        width: 900
        height: 700
        hx: 450
        hy: 350
        phase: Interaction.PINNED
        theme: colors
        origin: Qt.point(450,350)
        pointer: origin
        section: "Apps"
        onSwitchSection: value => section=value
        items: ["Terminal","Kitty","Browser","Files","Editor","A","B","C","D","E","F","Zebra"].map(t=>({title:t,hint:"Launch",icon:"folder"}))
        property string launched: ""
        onActivate: entry => launched=entry.title
        onLock: locked => phase = locked ? Interaction.BRANCH_LOCKED : Interaction.PINNED
    }
    function check(ok,name) {
        if (!ok) throw new Error(name)
    }
    Timer {
        running: true
        interval: 30
        onTriggered: {
            menu.filter("Kitty")
            for (const expected of ["Files","Edit","Apps"]) {
                menu.clickAt(menu.hx,menu.hy)
                check(menu.section===expected && menu.phase===Interaction.PINNED && !menu.query && !menu.launched,"center cycle "+expected)
            }
            menu.key({key:Qt.Key_Tab,text:""})
            check(menu.section==="Files","switch to Files")
            menu.key({key:Qt.Key_Tab,text:""})
            check(menu.section==="Edit","switch to Edit")
            menu.key({key:Qt.Key_Backtab,text:""})
            check(menu.section==="Files","reverse switch")
            menu.pointer=Qt.point(450,550)
            menu.change("Edit")
            menu.pointer=Qt.point(627,248)
            check(menu.current?.title==="Terminal","hover after switching sections")
            menu.pointer=menu.origin
            menu.reset()
            engine.inspect(false,"0x1234",876543,"testapp")
            check(engine.section==="Edit" && engine.originalPid===876543 && engine.catalog([])[0].id==="editCopy","new window before IPC refresh")
            engine.section="Edit"
            engine.originalWindow="0xabc"
            check(engine.catalog([])[0].id==="editCopy","generic Copy")
            engine.terminalInput=true
            check(engine.catalog([])[0].id==="termCopy","terminal copy")
            engine.terminalInput=false
            engine.section="Files"
            check(engine.catalog([])[1].id==="createFolder","folder tools")
            engine.contextName="Files"
            check(engine.actions.length===8 && engine.actions[1].id==="fileCopy","Files compass")
            check(engine.actions[5].id==="newFolder","folder command")
            engine.contextName="Editor"
            check(engine.actions[1].id==="terminal","editor shell")
            engine.contextName="Desktop"
            check(engine.actions[3].glyph==="power","power branch")
            check(colors.bg.a===1,"system fallback")
            check(!colors.parse("{bad"),"invalid palette")
            colors.paletteData={background:"#888888",foreground:"#888888",accent:"#888888"}
            check(colors.contrast(colors.bg,colors.fg)>4.5,"contrast correction")
            menu.filter("Zebra")
            check(menu.target===-1,"shortest route")
            menu.clickAt(627,248)
            check(menu.launched==="Terminal","click during search animation")
            menu.key({key:Qt.Key_Return,text:""})
            check(menu.launched==="Zebra","Enter chooses search result")
            menu.filter("zzz")
            menu.key({key:Qt.Key_Return,text:""})
            check(menu.noMatch && menu.launched==="Zebra","zero matches")
            menu.reset()
            menu.key({key:Qt.Key_Slash,text:"/"})
            menu.key({key:Qt.Key_K,text:"k"})
            check(menu.current.title==="Kitty","reserved key")
            menu.reset()
            menu.phase=Interaction.FAST_PULL
            menu.clickAt(menu.hx,menu.hy)
            check(menu.phase===Interaction.FAST_PULL && menu.section==="Edit","fast pull ignores center")
            menu.pointer=Qt.point(560,350)
            menu.pointer=menu.origin
            check(menu.armed && menu.aim===-1,"out and back cancels")
            menu.hx=235; menu.hy=235
            menu.origin=Qt.point(10,10)
            menu.pointer=Qt.point(10,10)
            menu.reset()
            menu.pointer=Qt.point(80,10)
            check(menu.armed && menu.aim>=0,"corner flick arms")
            menu.pointer=Qt.point(12,10)
            check(menu.armed && menu.aim===-1,"corner return cancels")
            menu.select({children:menu.items.slice(0,2)},null,Qt.point(450,406))
            check(menu.locked && menu.anchorPoint.y===406,"hub anchor")
            menu.key({key:Qt.Key_Down,text:""})
            menu.key({key:Qt.Key_Return,text:""})
            check(menu.launched==="Kitty","branch keyboard")
            menu.clickAt(menu.hx,menu.hy)
            check(menu.section==="Apps" && !menu.locked && menu.launched==="Kitty","center exits branch and switches")
            console.log("interaction checks passed")
            Qt.quit()
        }
    }
}
