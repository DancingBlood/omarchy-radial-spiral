import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: theme
    readonly property string home: Quickshell.env("HOME")
    readonly property string current: home + "/.local/state/omarchy/current/theme/"
    property var paletteData: null
    SystemPalette { id: systemColors }
    readonly property color bg: paletteData?.background ?? systemColors.window
    readonly property color candidate: paletteData?.foreground ?? systemColors.windowText
    readonly property color fg: contrast(bg,candidate)>=4.5 ? candidate :
        (luminance(bg)>.179 ? Qt.rgba(0,0,0,1) : Qt.rgba(1,1,1,1))
    readonly property color highlight: paletteData?.accent ?? systemColors.highlight
    readonly property color accent: contrast(bg,highlight)>=3 ? highlight : Qt.tint(highlight,Qt.alpha(fg,.55))

    function luminance(c: color): real {
        function linear(v) { return v<=.04045 ? v/12.92 : Math.pow((v+.055)/1.055,2.4) }
        return .2126*linear(c.r)+.7152*linear(c.g)+.0722*linear(c.b)
    }
    function contrast(a: color,b: color): real {
        const x=luminance(a), y=luminance(b)
        return (Math.max(x,y)+.05)/(Math.min(x,y)+.05)
    }
    readonly property bool light: bg.r * .213 + bg.g * .715 + bg.b * .072 > .5
    readonly property color ion: tone("color6",accent)
    readonly property color field: tone("color4",fg)
    readonly property color signalColor: Qt.tint(accent,Qt.alpha(fg,.22))
    function tone(key: string, fallback: color): color {
        const raw=paletteData?.[key]
        if (!/^#[0-9a-f]{6}$/i.test(raw)) return fallback
        return contrast(bg,raw)>=3 ? raw : Qt.tint(raw,Qt.alpha(fg,.55))
    }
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
