import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: apps
    property var recent: []
    readonly property var entries: {
        const rank = new Map(recent.map((id,i)=>[id,i]))
        return DesktopEntries.applications.values.filter(a=>a.name && !a.noDisplay)
            .map(a=>({title:a.name,hint:a.genericName || "Launch application",icon:a.icon,app:a}))
            .sort((a,b)=>((rank.get(a.app.id) ?? Infinity)-(rank.get(b.app.id) ?? Infinity)) || a.title.localeCompare(b.title))
    }
    FileView {
        id: file
        path: Quickshell.env("HOME")+"/.local/state/omarchy-radial/mru.json"
        printErrors: false
        atomicWrites: true
        onSaveFailed: Quickshell.execDetached(["notify-send","Radial menu","Could not save launch history"])
        onLoaded: {
            try {
                const data = JSON.parse(text())
                if (Array.isArray(data)) apps.recent = data.filter(x=>typeof x==="string")
            } catch (_) { console.warn("Ignoring malformed radial launch history") }
        }
    }
    function launch(app: var): void {
        app.execute()
        recent = [app.id,...recent.filter(id=>id!==app.id)].slice(0,100)
        file.setText(JSON.stringify(recent))
    }
}
