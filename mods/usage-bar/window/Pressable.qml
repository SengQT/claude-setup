import QtQuick
import QtQuick.Layouts

Rectangle {
    id: button
    property string about: ""
    property alias label: caption.text
    readonly property bool lit: mouse.containsMouse || activeFocus
    signal pressed()
    signal pointed(string about)

    function press() {
        pressed()
        focus = false
    }

    implicitWidth: caption.implicitWidth + 20
    implicitHeight: caption.implicitHeight + 10
    radius: 8
    color: lit ? Theme.haze : Qt.alpha(Theme.haze, 0.45)
    border.width: activeFocus ? 2 : 0
    border.color: Theme.sakuraDk
    activeFocusOnTab: true
    onLitChanged: pointed(lit ? about : "")
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.description: about
    Accessible.onPressAction: press()
    Keys.onReturnPressed: press()
    Keys.onSpacePressed: press()

    Text {
        id: caption
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 10 }
        color: Theme.slate
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font { family: Theme.textFont; pixelSize: 13 }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.press()
    }
}
