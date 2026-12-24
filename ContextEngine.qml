import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Item {
    id: engine
    property string section: "Apps"
    property bool terminalInput: false
    function option(id,title,hint,glyph) {
        return {id,title,hint,glyph:glyph || id}
    }
    readonly property var history: option("clipboard","Clipboard History","Choose a recent item","paste")
    readonly property var folderActions: [
        option("files","Open Folder",cwd || "Current folder"),
        option("createFolder","New Folder","Choose a name","newFolder"),
        option("createFile","New Text File","Create an empty document","rename"),
        option("copy","Copy Folder Path",cwd || "Current folder","copy"),
        option("details","Properties","Folder size and permissions","preview"),
        option("downloads","Downloads","Open in Files","files"),
        option("home","Home","Open in Files","files"),
        terminal
    ]
    readonly property var folioMore: [
        option("duplicate","Duplicate","Ctrl+Shift+D","copy"),
        option("filePath","Copy as Path","Ctrl+Shift+C","url"),
        option("sort","Sort By","Cycle sort order","sort"),
        option("all","Select All","Ctrl+A","all"),
        option("trash","Move to Trash…","Confirm first","trash"),
        option("createFile","New Text File","Create here","rename"),
        option("details","Folder Properties","Permissions and size","preview")
    ]
    readonly property var editing: {
        if (!originalWindow) return [history,capture,option("url","Copy Clean URL","Remove tracking keys"),option("ask","Ask Agent","Review clipboard","agent"),...folderActions]
        if (terminalInput) return [option("termCopy","Copy","Ctrl+Shift+C","copy"),option("termPaste","Paste","Ctrl+Shift+V","paste"),history,...actions,...extras]
        if (contextName==="Files") return [actions[1],actions[2],actions[6],history,...folioMore]
        const base = [
            option("editCopy","Copy","Ctrl+C","copy"),option("paste","Paste","Ctrl+V"),
            option("cut","Cut","Ctrl+X"),option("all","Select All","Ctrl+A"),
            option("undo","Undo","Ctrl+Z"),option("redo","Redo","Ctrl+Shift+Z"),
            option("find","Find","Ctrl+F"),history,
            option("plainPaste","Paste as Plain Text","Ctrl+Shift+V","paste"),
            option("native","App Menu","Shift+F10 · where supported","more")
        ]
        if (contextName==="Browser") base.push(option("back","Back","Alt+Left","undo"),option("forward","Forward","Alt+Right","redo"),option("reload","Refresh","Ctrl+R","reload"),option("save","Save Page","Ctrl+S","save"))
        return base.concat(actions,extras)
    }
    function catalog(applications) {
        if (section==="Edit") return editing
        if (section==="Files") return contextName==="Files" ? actions.concat(folioMore) : folderActions
        return actions.concat(applications,extras)
    }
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
        case "Roughdraft": return [
            option("rd-words","Word Tools","Synonyms and spelling · W","find"),
            option("rd-write","Write Here","Caret at this word · Ctrl+E","rename"),
            option("rd-rephrase","Rephrase","New take · Tab","reload"),
            option("rd-reimagine","Reimagine","Bolder take · Ctrl+Tab","agent"),
            option("rd-toggleLock","Lock or Unlock","Keep this text · Shift+Enter","lock"),
            option("rd-takePrev","Earlier Take","Step back · Left","undo"),
            option("rd-outline","Outline","Review the outline · Ctrl+R","sort"),
            option("rd-commit","Commit","Review and merge · Ctrl+M","save")]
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
    function inspect(desktop, address="",pid=0,appClass="") {
        generation++
        pending = ""
        cwd = home
        const cached = address ? Hyprland.toplevels.values.find(w=>w.lastIpcObject?.address===address)?.lastIpcObject : activeWindow
        const win = desktop ? null : pid ? {address,pid,"class":appClass,title:cached?.pid===pid ? cached.title : ""} : cached
        originalWindow = win?.address || ""
        originalPid = win?.pid || 0
        const app = (win?.["class"] || "").toLowerCase()
        const term = /ghostty|foot|alacritty|kitty|^org\.omarchy\.(agent|codex)$/.test(app)
        contextName = app==="folio" ? "Files" : app==="roughdraft" ? "Roughdraft" : /(^|[.\-])(nvim|neovim|code|zed|helix|plain|cursor|codium)([.\-]|$)/.test(app) || (term && /\b(nvim|neovim|helix)\b/i.test(win.title)) ? "Editor" :
            term ? "Terminal" : /chromium|firefox|brave|chrome/.test(app) ? "Browser" : app ? "Window" : "Desktop"
        terminalInput=term
        section = !address || desktop ? "Apps" : contextName==="Files" ? "Files" : "Edit"
        browser = app
        if (contextName==="Browser")
            probe.createObject(engine,{serial:generation,kind:"types",command:["sh","-c","wl-paste -p --list-types; wl-paste --list-types"],running:true})
        if ((term || contextName==="Editor" || contextName==="Files") && win.pid) {
            cwd = ""
            probe.createObject(engine,{serial:generation,kind:"cwd",command:[Quickshell.shellDir+"/directory.sh",term ? "shell" : "process",String(win.pid),contextName],running:true})
        }
    }
    function run(id: string): void {
        if (id.startsWith("rd-")) {
            Quickshell.execDetached([Quickshell.shellDir+"/launch.sh","roughdraft","--action",id.slice(3)])
            return
        }
        if (["fileCopy","paste","cut","rename","preview","openWith","newFolder","duplicate","sort","trash","filePath","editCopy","all","undo","redo","find","native","plainPaste","termCopy","termPaste","save","back","forward","reload"].includes(id)) {
            Quickshell.execDetached([Quickshell.shellDir+"/folio.sh",originalWindow,String(originalPid),id,contextName])
            return
        }
        if (!cwd && (id.startsWith("run-") || ["terminal","git","diff","agent","ask","copy","files","createFolder","createFile","details"].includes(id))) {
            if (cwd===null) {
                Quickshell.execDetached(["notify-send","Directory unavailable","Reopen the menu to retry"])
                return
            }
            pending = id
            return
        }
        const shell = ["omarchy-launch-terminal","--dir="+cwd]
        const commands = {
            home:["folio",home],downloads:["folio",home+"/Downloads"],
            createFolder:[Quickshell.shellDir+"/folder.sh",id,cwd],
            createFile:[Quickshell.shellDir+"/folder.sh",id,cwd],
            details:[Quickshell.shellDir+"/folder.sh",id,cwd],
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
