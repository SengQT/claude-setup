import QtQuick
import QtQuick.Layouts

Item {
    id: row
    property string who
    property string job
    property string status
    property string task: ""
    property string detail: ""
    property string activity: "resting"
    property int frame: 0
    property int percent: -1
    readonly property bool off: activity === "off"
    readonly property string percentText: percent >= 0 ? `~${percent}%`
        : activity === "done" ? "100%"
        : activity === "off" || activity === "resting" ? "0%" : ""
    property string about: ""
    signal pressed()

    function press() { if (!off) pressed() }

    signal pointed(string about)
    readonly property bool working: activity === "working"
    readonly property var fills: ({ done: Theme.leaf, failed: Theme.sun, stopped: Theme.steel, ended: Theme.steel })

    implicitHeight: content.implicitHeight
    activeFocusOnTab: true
    Accessible.role: off ? Accessible.StaticText : Accessible.Button
    Accessible.name: `${who}, ${job}, ${status}`
    Accessible.description: about
    Accessible.onPressAction: press()
    Keys.onReturnPressed: press()
    Keys.onSpacePressed: press()

    Rectangle {
        anchors { fill: parent; margins: -6 }
        radius: 10
        visible: mouse.containsMouse || row.activeFocus
        color: Qt.alpha(Theme.haze, 0.45)
        border.width: row.activeFocus ? 2 : 0
        border.color: Theme.sakuraDk
        onVisibleChanged: row.pointed(visible ? row.about : "")
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: row.off ? Qt.ArrowCursor : Qt.PointingHandCursor
        onClicked: row.press()
    }

    RowLayout {
        id: content
        width: parent.width
        spacing: 12

        Character {
            who: row.who
            frame: row.frame
            working: row.working
            Layout.alignment: Qt.AlignTop
        }

        ColumnLayout {
            spacing: 3
            Layout.fillWidth: true

            RowLayout {
                spacing: 6
                Text { text: row.who; color: Theme.slate; font { family: Theme.textFont; pixelSize: 15; bold: true } }
                Text {
                    text: row.job
                    color: Theme.slate
                    opacity: 0.8
                    elide: Text.ElideRight
                    font { family: Theme.textFont; pixelSize: 13 }
                    Layout.fillWidth: true
                }
                Text { text: row.status; color: Theme.slate; font { family: Theme.textFont; pixelSize: 13 } }
            }
            Text {
                visible: row.task !== ""
                text: row.task
                textFormat: Text.PlainText
                color: Theme.slate
                elide: Text.ElideRight
                maximumLineCount: 2
                wrapMode: Text.Wrap
                font { family: Theme.textFont; pixelSize: 13 }
                Layout.fillWidth: true
            }
            RowLayout {
                spacing: 8
                Bar {
                    moving: row.working
                    frame: row.frame
                    value: row.activity in row.fills ? 1 : Math.max(0, row.percent) / 100
                    fill: row.fills[row.activity] ?? Theme.sakuraDk
                    Layout.fillWidth: true
                }
                Text {
                    visible: row.percentText !== ""
                    text: row.percentText
                    color: Theme.slate
                    font { family: Theme.textFont; pixelSize: 13; bold: true }
                }
                Text {
                    visible: row.detail !== ""
                    text: row.detail
                    color: Theme.slate
                    opacity: 0.8
                    font { family: Theme.textFont; pixelSize: 12 }
                }
            }
        }
}
}
