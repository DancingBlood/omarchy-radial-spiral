import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Item {
    id: engine
    readonly property var activeWindow: Hyprland.activeToplevel?.lastIpcObject
        ?? Hyprland.toplevels.values.find(w=>w.lastIpcObject?.focusHistoryID===0)?.lastIpcObject ?? null
    Component.onCompleted: Hyprland.refreshToplevels()
    property string contextName: "Desktop"
    property var cwd: home
    property string pending: ""
    property string originalWindow: ""
    property int originalPid: 0
    property string browser: ""
    property int generation: 0
    property string selectionHint: "Review before sending"
    readonly property string home: Quickshell.env("HOME")
    readonly property string agent: Quickshell.env("RADIAL_AGENT") || "claude"
    readonly property var windowActions: [
        action("Toggle Float","Tile or float","window-new","float"),
        action("Fullscreen","Toggle fullscreen","view-fullscreen","fullscreen"),
        action("Pin","Float on all workspaces","view-pin","pin"),
        action("Next Workspace","Switch workspace","go-next","workspace")
    ]
    readonly property var terminal: action("New Terminal","Open a shell here","utilities-terminal","terminal")
    readonly property var capture: action("Screenshot Region","Select an area","camera-photo","capture")
    readonly property var themes: action("Theme Switcher","Choose an Omarchy theme","preferences-desktop-theme","themes")
    readonly property var power: { return {glyph:"power",title:"Display & Power",hint:"Lock or system menu",icon:"system-shutdown",children:[
        action("Lock","Lock this session","system-lock-screen","lock"),
        action("Display","Monitor settings","video-display","display"),
        action("Power","Open system menu","system-shutdown","power")] } }
    readonly property var actions: {
        switch(contextName) {
        case "Files": return [
            action("Preview","Inspect selection · Space","preview","preview"),
            action("Copy","Selected files · Ctrl+C","copy","fileCopy"),
            action("Paste","Into this folder · Ctrl+V","paste","paste"),
            action("Rename","Edit name · F2","rename","rename"),
            action("Open With","Folio actions · Alt+Enter","openWith","openWith"),
            action("New Folder","Create here · Ctrl+Shift+N","newFolder","newFolder"),
            action("Cut","Selected files · Ctrl+X","cut","cut"),terminal]
        case "Terminal": return [
            action("Launch Agent","Run "+agent+" here","system-run","agent"),
            action("Lazygit Here","Git dashboard","git","git"),
            action("Open Folder Here","Browse files","folder","files"),
            action("Copy Path",cwd || "Finding directory","edit-copy","copy"),terminal]
        case "Editor": return [action("Send Selection","Review with "+agent,"system-run","ask"),
            action("Project Terminal",cwd || "Finding directory","utilities-terminal","terminal"),
            action("Git Diff",cwd || "Finding directory","git","diff"),windowActions[0]]
        case "Browser": return [action("Ask Agent",selectionHint,"system-run","ask"),
            action("Copy Clean URL","Strip tracking parameters","edit-copy","url"),
            action("Private Window","Browse privately","web-browser","private")]
        default: return [terminal,capture,themes,power]
        }
    }
    readonly property var extras: [
        {glyph:"float",title:"Window Layouts",hint:"Manage this window",icon:"view-grid",children:windowActions},
        {title:"Agents",hint:"Choose a coding agent",icon:"system-run",children:["claude","hermes","opencode"].map(a=>action(a,"Open here","system-run","run-"+a))},
        {glyph:"capture",title:"Quick Capture",hint:"Screen or region",icon:"camera-photo",children:[capture,action("Full Screen","Capture display","camera-photo","screen")]},
        action("Files","Browse this folder","folder","files"),
        action("Clipboard","Pick recent content","edit-paste","clipboard")
    ]
    function action(title,hint,icon,id) { return {title,hint,icon,id,glyph:({ask:"agent",fileCopy:"copy",diff:"git",clipboard:"paste"})[id] || id} }
    Component {
        id: probe
        Process {
            id: task
            required property int serial
            required property string kind
            stdout: StdioCollector {
                onStreamFinished: {
                    if (task.serial===engine.generation) {
                        if (task.kind==="cwd") {
                            engine.cwd = text.startsWith("/") ? text.replace(/\n$/,"") : ""
                            const action = engine.pending
                            engine.pending = ""
                            if (!engine.cwd) engine.cwd = null
                            if (action && engine.cwd) engine.run(action)
                            else if (!engine.cwd) Quickshell.execDetached(["notify-send","Could not resolve working directory"])
                        }
                        if (task.kind==="types") engine.selectionHint = text.includes("text/") ? "Review selected text" : "Open agent"
                    }
                    task.destroy()
                }
            }
        }
    }
    function inspect(desktop: bool): void {
        generation++
        pending = ""
        cwd = home
        const win = desktop ? null : activeWindow
        originalWindow = win?.address || ""
        originalPid = win?.pid || 0
        const app = (win?.["class"] || "").toLowerCase()
        const term = /ghostty|foot|alacritty|kitty/.test(app)
        contextName = app==="folio" ? "Files" : /(^|[.\-])(nvim|neovim|code|zed|helix|plain|cursor|codium)([.\-]|$)/.test(app) || (term && /\b(nvim|neovim|helix)\b/i.test(win.title)) ? "Editor" :
            term ? "Terminal" : /chromium|firefox|brave|chrome/.test(app) ? "Browser" : app ? "Window" : "Desktop"
        browser = app
        if (contextName==="Browser")
            probe.createObject(engine,{serial:generation,kind:"types",command:["sh","-c","wl-paste -p --list-types; wl-paste --list-types"],running:true})
        if ((term || contextName==="Editor" || contextName==="Files") && win.pid) {
            cwd = ""
            probe.createObject(engine,{serial:generation,kind:"cwd",command:[Quickshell.shellDir+"/directory.sh",term ? "shell" : "process",String(win.pid),contextName],running:true})
        }
    }
    function run(id: string): void {
        if (contextName==="Files" && ["fileCopy","paste","cut","rename","preview","openWith","newFolder"].includes(id)) {
            Quickshell.execDetached([Quickshell.shellDir+"/folio.sh",originalWindow,String(originalPid),id])
            return
        }
        if (!cwd && (id.startsWith("run-") || ["terminal","git","diff","agent","ask","copy","files"].includes(id))) {
            if (cwd===null) {
                Quickshell.execDetached(["notify-send","Directory unavailable","Reopen the menu to retry"])
                return
            }
            pending = id
            return
        }
        const shell = ["omarchy-launch-terminal","--dir="+cwd]
        const commands = {
            terminal:shell,git:shell.concat(["-e","lazygit"]),diff:shell.concat(["-e","git","diff"]),
            agent:shell.concat(["-e",agent]), ask:shell.concat(["-e",Quickshell.shellDir+"/selection.sh",agent]),
            copy:["wl-copy","--",cwd],files:["xdg-open",cwd],capture:["omarchy-capture-screenshot","region"],
            screen:["omarchy-capture-screenshot","fullscreen"],themes:["omarchy-theme-switcher"],
            lock:["omarchy-system-lock"],power:["omarchy-menu","summon","system"],
            display:["omarchy-shell","shell","toggle","omarchy.monitor"],clipboard:["omarchy-clipboard-open"],
            launcher:["omarchy-menu","summon","root"],
            url:[Quickshell.shellDir+"/selection.sh","--url"],
            private:browser.includes("firefox") ? ["firefox","--private-window"] : ["omarchy-launch-browser","--private"]
        }
        if (["float","fullscreen","pin"].includes(id)) {
            const win = Hyprland.toplevels.values.find(w=>w.lastIpcObject?.address===originalWindow)?.lastIpcObject
            if (!win || !/^0x[0-9a-f]+$/i.test(originalWindow)) {
                Quickshell.execDetached(["notify-send","Original window unavailable"])
                return
            }
            const target = 'window="address:'+originalWindow+'"'
            if (id==="pin" && !win.floating) Hyprland.dispatch('hl.dsp.window.float({'+target+',action="on"})')
            const options = id==="fullscreen" ? ',mode="fullscreen"' : id==="float" ? ',action="toggle"' : ""
            Hyprland.dispatch("hl.dsp.window."+id+"({"+target+options+"})")
        } else if (id==="workspace") Hyprland.dispatch('hl.dsp.focus({workspace="m+1"})')
        else if (id.startsWith("run-")) Quickshell.execDetached([Quickshell.shellDir+"/launch.sh"].concat(shell).concat(["-e",id.slice(4)]))
        else if (commands[id]) Quickshell.execDetached([Quickshell.shellDir+"/launch.sh"].concat(commands[id]))
    }
}
