import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: theme
    readonly property string home: Quickshell.env("HOME")
    readonly property string current: home + "/.local/state/omarchy/current/theme/"
    property var paletteData: null
    readonly property color bg: paletteData?.background ?? "transparent"
    readonly property color fg: paletteData?.foreground ?? "transparent"
    readonly property color accent: paletteData?.accent ?? fg
    readonly property bool light: bg.r * .213 + bg.g * .715 + bg.b * .072 > .5
    readonly property color glass: Qt.alpha(bg, light ? .95 : .9)
    readonly property color line: Qt.alpha(fg, light ? .24 : .32)

    function parse(value: string): var {
        let p = {}
        if (value.trim().startsWith("{")) {
            try { p = JSON.parse(value) } catch (_) { return null }
        } else {
            const re = /^(\w+)\s*=\s*["'](#[\da-f]{6})["']/gmi
            let m
            while ((m = re.exec(value)) !== null)
                p[m[1]] = m[2]
        }
        return ["background","foreground","accent"].every(k => /^#[\da-f]{6}$/i.test(p[k])) ? p : null
    }
    component Watch: FileView {
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: refresh.restart()
        onLoadFailed: refresh.restart()
    }
    FileView {
        path: theme.home + "/.local/state/omarchy/current/theme.generation"
        watchChanges: true
        printErrors: false
        onFileChanged: { reload(); rendered.reload(); colors.reload() }
    }
    Watch { id: rendered; path: theme.current + "radial-spiral-theme.json" }
    Watch { id: legacy; path: theme.home + "/.config/omarchy/current/theme/radial-spiral-theme.json" }
    Watch { id: colors; path: theme.current + "colors.toml" }
    Timer {
        id: refresh
        interval: 16
        onTriggered: {
            for (const file of [rendered, legacy, colors]) {
                if (!file.loaded) continue
                const p = theme.parse(file.text())
                if (p) { theme.paletteData = p; return }
            }
        }
    }
}
