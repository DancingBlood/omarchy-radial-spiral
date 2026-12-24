import QtQuick
import QtQuick.Shapes

Shape {
    id: glyph
    required property string name
    required property color ink
    width: 24
    height: 24
    readonly property var paths: ({
        all:"M3 9 V3 H9 M15 3 H21 V9 M21 15 V21 H15 M9 21 H3 V15 M8 8 H16 V16 H8 Z",
        undo:"M9 5 L3 11 L9 17 M3 11 H15 Q21 11 21 19",
        redo:"M15 5 L21 11 L15 17 M21 11 H9 Q3 11 3 19",
        find:"M10 3 A7 7 0 1 0 10.01 3 M15 15 L21 21",
        more:"M4 11 H6 V13 H4 Z M11 11 H13 V13 H11 Z M18 11 H20 V13 H18 Z",
        reload:"M20 9 A8 8 0 1 0 20 15 M20 4 V9 H15",
        save:"M4 3 H17 L21 7 V21 H4 Z M8 3 V10 H16 V3 M8 21 V15 H17 V21",
        trash:"M3 6 H21 M9 6 V3 H15 V6 M6 6 L7 21 H17 L18 6 M10 10 V17 M14 10 V17",
        sort:"M4 6 H20 M4 12 H16 M4 18 H12",
        terminal:"M3 4 H21 V20 H3 Z M7 9 L10 12 L7 15 M13 15 H17",
        capture:"M3 9 V4 H8 M16 4 H21 V9 M21 15 V20 H16 M8 20 H3 V15 M12 8 A4 4 0 1 1 11.99 8",
        themes:"M12 2 L21 8 L18 19 L6 19 L3 8 Z M3 8 L12 12 L21 8 M12 12 V22 M12 2 V7",
        power:"M12 2 V11 M7 5 A9 9 0 1 0 17 5",
        agent:"M12 2 L15 9 L22 12 L15 15 L12 22 L9 15 L2 12 L9 9 Z M18 3 V7 M16 5 H20",
        git:"M6 5 V19 M6 16 Q18 16 18 6 M6 3 A2 2 0 1 0 6.01 3 M18 3 A2 2 0 1 0 18.01 3 M6 17 A2 2 0 1 0 6.01 17",
        files:"M2 6 H9 L12 9 H22 V20 H2 Z M3 11 H21",
        copy:"M8 8 H21 V21 H8 Z M4 16 H3 V3 H16 V4",
        cut:"M4 4 L17 17 M4 20 L17 7 M18 3 A3 3 0 1 0 18.01 3 M18 15 A3 3 0 1 0 18.01 15",
        paste:"M8 5 H4 V21 H20 V5 H16 M8 3 H16 V8 H8 Z M8 12 H16 M8 16 H14",
        rename:"M4 16 L17 3 L21 7 L8 20 L3 21 Z M14 6 L18 10 M13 20 H21",
        preview:"M2 12 Q12 -3 22 12 Q12 27 2 12 M12 9 A3 3 0 1 1 11.99 9",
        newFolder:"M2 6 H9 L12 9 H22 V21 H2 Z M12 12 V18 M9 15 H15",
        openWith:"M12 4 H4 V20 H20 V12 M11 13 L21 3 M14 3 H21 V10",
        private:"M3 12 L7 4 H17 L21 12 Z M7 14 A3 3 0 1 0 7.01 14 M17 14 A3 3 0 1 0 17.01 14 M10 17 H14",
        float:"M3 4 H17 V8 H21 V20 H8 V16 H3 Z M8 16 V8 H17",
        lock:"M5 11 H19 V21 H5 Z M8 11 V7 A4 4 0 0 1 16 7 V11 M12 15 V17",
        url:"M9 15 L15 9 M10 7 L13 4 A5 5 0 0 1 20 11 L17 14 M14 17 L11 20 A5 5 0 0 1 4 13 L7 10"
    })
    ShapePath {
        strokeWidth: 1.6
        strokeColor: glyph.ink
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        fillColor: "transparent"
        PathSvg { path: glyph.paths[glyph.name] || glyph.paths.agent }
    }
}
