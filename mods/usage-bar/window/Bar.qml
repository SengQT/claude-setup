import QtQuick

Rectangle {
    id: bar
    property real value: 0
    property color fill: Theme.sakuraDk
    property bool moving: false
    property int frame: 0

    implicitHeight: 6
    radius: height / 2
    color: Theme.haze
    clip: true

    Rectangle {
        height: parent.height
        radius: height / 2
        color: bar.fill
        width: parent.width * Math.min(1, Math.max(0, bar.value))
        clip: true

        Rectangle {
            visible: bar.moving
            width: 14
            height: parent.height
            x: (bar.frame * 5) % (bar.width + width) - width
            color: Theme.mist
            opacity: 0.5
        }
    }
}
