//@ pragma Env QT_QUICK_BACKEND=software
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root
    readonly property string chatId: Quickshell.env("AI_TEAM_CHAT") ?? ""

    function send(click) {
        console.log("AI_TEAM " + JSON.stringify(click))
        Quickshell.execDetached(["hyprctl", "eval", `if aiTeamFocusChat then aiTeamFocusChat(${Quickshell.processId}) end`])
    }

    property bool motion: true
    property string seen: ""

    FloatingWindow {
        title: "AI Team" + (team.chat ? `: ${team.chat.project}` : "")
        implicitWidth: 380
        implicitHeight: 900
        color: Qt.alpha(Theme.mist, 0.94)
        onVisibleChanged: if (!visible) Qt.quit()

        Team {
            id: team
            anchors.fill: parent
            now: Date.now()
            onFill: text => root.send({ fill: text })
            onDone: id => root.send({ done: id })
        }
    }

    Process {
        id: reader
        command: ["sh", "-c", '[ -n "$1" ] && [ -d "/proc/$1" ] || exit 3; cat "$XDG_RUNTIME_DIR/ai-team/$1.json"', "sh", root.chatId]
        stdout: StdioCollector {
            onStreamFinished: if (text && text !== root.seen) {
                root.seen = text
                team.chat = JSON.parse(text)
            }
        }
        onExited: code => {
            if (code === 3) Qt.quit()
            team.problem = code === 0 ? "" : "Could not read the status of this chat."
        }
    }

    Process {
        running: true
        command: ["gsettings", "get", "org.gnome.desktop.interface", "enable-animations"]
        stdout: StdioCollector { onStreamFinished: root.motion = text.trim() !== "false" }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            team.now = Date.now()
            reader.running = true
        }
    }
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: Theme.reload()
    }
    Timer {
        interval: team.moving ? 125 : 250
        running: root.motion
        repeat: true
        onTriggered: team.frame++
    }
}
