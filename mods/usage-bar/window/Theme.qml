pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property string textFont: "Adwaita Sans"
    readonly property var roles: ["mist", "haze", "steel", "slate", "sakura", "sakuraDk", "accentText", "branch", "bird", "sun", "amber", "leaf"]

    property color mist: "#f2f2f0"
    property color haze: "#cdd3d8"
    property color steel: "#5e7181"
    property color slate: "#3d495b"
    property color sakura: "#f4a7b9"
    property color sakuraDk: "#d05474"
    property color accentText: "#a34660"
    property color branch: "#8a5a44"
    property color bird: "#1f8c8c"
    property color sun: "#c7543a"
    property color amber: "#a87416"
    property color leaf: "#4a8743"

    function reload() { colors.reload() }

    FileView {
        id: colors
        path: Quickshell.env("HOME") + "/.config/sakura-themes/current/colors.css"
        printErrors: false
        onLoaded: {
            for (const line of text().split("\n")) {
                const [, name, value] = /^@define-color\s+([\w-]+)\s+([^;]+);/.exec(line) ?? []
                if (!name) continue
                const role = name.replace(/-(\w)/g, (_, letter) => letter.toUpperCase())
                if (root.roles.includes(role)) root[role] = value
            }
        }
    }
}
