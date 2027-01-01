import QtQuick
import QtQuick.Layouts
import "format.mjs" as Format

Item {
    id: team
    property var chat: null
    property double now: 0
    property int frame: 0
    property string problem: ""
    property string about: ""
    readonly property var usage: chat?.usage ?? null
    readonly property var agents: chat?.agents ?? []
    readonly property var notes: chat?.notes ?? []
    readonly property var pins: chat?.pins ?? []
    readonly property bool moving: chat?.state === "busy" || agents.some(a => a.state === "working")
    signal fill(string text)
    signal done(string id)
    readonly property var mainWords: ({ busy: "working", waiting: "needs you", idle: "resting" })

    component Label: Text {
        color: Theme.slate
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        font { family: Theme.textFont; pixelSize: 13 }
        Layout.fillWidth: true
    }
    component Heading: Label { font { family: Theme.textFont; pixelSize: 15; bold: true } }

    Flickable {
        id: scroll
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: hint.top }
        contentHeight: page.implicitHeight + 32
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        ColumnLayout {
            id: page
            x: 16; y: 16
            width: scroll.width - 32
            spacing: 22

            Label { visible: team.problem !== ""; text: team.problem; color: Theme.sun }

            ColumnLayout {
                visible: team.chat !== null
                spacing: 14
                Layout.fillWidth: true

                TeamRow {
                    who: "Main AI"
                    job: "Lead"
                    status: team.mainWords[team.chat?.state] ?? ""
                    activity: team.chat?.state === "busy" ? "working" : "resting"
                    percent: team.chat?.busySince ? Format.guess(team.chat.busySince, team.chat.usualMs, team.now) : -1
                    task: Format.shortFolder(team.chat?.folder ?? "")
                    frame: team.frame
                    about: `${team.chat?.folder ?? ""}\nGo back to the main chat. The % is a guess from how long answers usually take.`
                    onPressed: team.fill("/team")
                    onPointed: text => team.about = text
                    Layout.fillWidth: true
                }
                Repeater {
                    model: team.agents.length
                    TeamRow {
                        required property int index
                        readonly property var agent: team.agents[index] ?? null
                        who: agent?.who ?? ""
                        job: agent?.job ?? ""
                        status: agent?.state === "working" ? Format.ran(agent.startedAt, team.now) : agent?.state === "off" ? "not working" : agent?.state ?? ""
                        activity: agent?.state ?? "resting"
                        percent: ["working", "waiting"].includes(agent?.state) ? Format.guess(agent.startedAt, agent.usualMs, team.now) : -1
                        task: agent?.task ?? ""
                        detail: agent?.tokens > 0 ? Format.tokens(agent.tokens) + " tokens" : ""
                        frame: team.frame
                        about: activity === "off" ? `${who} is not working right now. Main AI starts them when a job needs it.` : `Open the chat of ${who}. The % is a guess from how long this kind of agent usually takes.`
                        onPressed: team.fill(`/team ${who}`)
                        onPointed: text => team.about = text
                        Layout.fillWidth: true
                        Layout.leftMargin: 20
                    }
                }
            }

            ColumnLayout {
                spacing: 6
                Layout.fillWidth: true
                Heading { text: "Next up" }
                Label { visible: team.notes.length === 0; text: "Nothing saved. Type /next <text> in Claude."; opacity: 0.8 }
                Repeater {
                    model: team.notes
                    RowLayout {
                        id: note
                        required property var modelData
                        spacing: 6
                        Layout.fillWidth: true
                        Pressable {
                            label: note.modelData.title
                            about: note.modelData.info
                            onPressed: team.fill(note.modelData.info)
                            onPointed: text => team.about = text
                            Layout.fillWidth: true
                        }
                        Pressable {
                            label: "✓"
                            about: `Done, remove "${note.modelData.title}"`
                            onPressed: team.done(note.modelData.id)
                            onPointed: text => team.about = text
                        }
                    }
                }
            }

            ColumnLayout {
                visible: team.usage !== null
                spacing: 10
                Layout.fillWidth: true
                Heading { text: "Usage" }
                Meter {
                    visible: team.usage?.percent !== undefined
                    name: "Context"
                    percent: team.usage?.percent ?? 0
                    note: [
                        `${Format.tokens(team.usage?.tokens ?? 0)} of ${Format.tokens(team.usage?.window ?? 0)} tokens`,
                        team.usage?.usd === undefined ? "" : `about $${team.usage.usd.toFixed(2)}`
                    ].filter(part => part).join(", ")
                }
                Repeater {
                    model: team.usage?.limits ?? []
                    Meter {
                        required property var modelData
                        name: Format.limitName(modelData.kind)
                        percent: modelData.percentUsed
                        note: modelData.resetsAt === undefined ? "" : "Resets in " + Format.until(Date.parse(modelData.resetsAt), team.now)
                    }
                }
                Label {
                    readonly property var cache: team.usage?.cache ?? null
                    readonly property bool warm: (cache?.expiresAt ?? 0) > team.now
                    visible: cache !== null
                    text: (warm ? `Cache warm for ${Format.until(cache.expiresAt, team.now)}` : "Cache cold")
                        + (cache?.recacheTokens === undefined ? "" : `, a cold start reads about ${Format.tokens(cache.recacheTokens)} tokens again`)
                    opacity: 0.8
                }
            }

            Choices { title: "Pinned skills"; empty: "None. Type /pin <skill> in Claude."; items: team.pins }
            Choices { title: "Pinned projects"; items: team.chat?.projects ?? [] }
        }
    }

    Rectangle {
        id: hint
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 64
        color: Theme.haze
        Text {
            anchors { fill: parent; leftMargin: 16; rightMargin: 16; topMargin: 6; bottomMargin: 6 }
            text: team.about || "Point at something to see what it does. A click types it in this chat, Enter sends it."
            textFormat: Text.PlainText
            color: Theme.slate
            wrapMode: Text.Wrap
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            font { family: Theme.textFont; pixelSize: 13 }
        }
    }

    component Meter: ColumnLayout {
        id: meter
        property string name
        property real percent
        property string note
        spacing: 4
        Layout.fillWidth: true
        RowLayout {
            Label { text: meter.name }
            Text {
                text: Math.round(meter.percent) + "%"
                color: Theme.slate
                font { family: Theme.textFont; pixelSize: 13; bold: true }
            }
        }
        Bar { value: meter.percent / 100; Layout.fillWidth: true }
        Label { visible: meter.note !== ""; text: meter.note; opacity: 0.8 }
    }

    component Choices: ColumnLayout {
        id: choices
        property string title
        property string empty: ""
        property var items: []
        spacing: 6
        Layout.fillWidth: true
        Heading { text: choices.title }
        Label { visible: choices.items.length === 0; text: choices.empty; opacity: 0.8 }
        Flow {
            spacing: 6
            Layout.fillWidth: true
            Repeater {
                model: choices.items
                Pressable {
                    required property var modelData
                    width: Math.min(implicitWidth, parent.width)
                    label: modelData.name
                    about: modelData.about || "No description."
                    onPressed: team.fill(modelData.fill)
                    onPointed: text => team.about = text
                }
            }
        }
    }
}
