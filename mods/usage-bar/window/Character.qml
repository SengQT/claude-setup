import QtQuick

Item {
    id: root
    property string who: ""
    property int frame: 0
    property bool working: false

    readonly property string kind: who.replace(/ \d+$/, "")
    readonly property var shirts: ({
        "Main AI": Theme.slate, "Scout": Theme.leaf, "Archie": Theme.sakuraDk, "Mason": "#f2b632",
        "Paige": Theme.branch, "Dash": Theme.bird, "Dot": "#f4f1ea"
    })
    readonly property color shirt: shirts[kind] ?? Theme.steel
    readonly property bool known: kind in shirts
    readonly property color skin: "#d97757"
    readonly property color ink: "#2b1d17"
    readonly property color wood: "#8a5a3c"
    readonly property color metal: "#5b6670"
    readonly property color paper: "#fdfbf6"

    readonly property int beat: working ? frame : 0
    readonly property int step: Math.floor(beat / 2) % 2
    readonly property int calm: frame === 0 ? 0 : frame + who.length * 7
    readonly property int bob: working ? step : Math.floor(calm / 5) % 2
    readonly property bool blink: working ? beat % 26 === 25 : calm % 19 === 18
    readonly property int look: working ? [0, 0, 1, 1, 0, 0, -1, -1][Math.floor(beat / 4) % 8] : [0, 0, 0, 1, 0, 0, -1, 0][Math.floor(calm / 6) % 8]

    implicitWidth: 64
    implicitHeight: 50

    Repeater {
        model: [11, 17, 29, 35]
        Block {
            required property int modelData
            required property int index
            readonly property bool up: root.working && index % 2 === root.step
            x: modelData + (root.kind === "Dash" && root.working ? (up ? 2 : -1) : 0)
            y: 38; width: 4; height: up ? 6 : 9
            color: root.skin
        }
    }

    Item {
        y: root.bob
        width: root.width; height: root.height

        Block { x: 3; y: 24; width: 6; height: 6; color: root.shirt }
        Block { x: 3; y: 28; width: 4; height: 4; color: root.skin }
        Block { x: 9; y: 12; width: 32; height: 28; color: root.skin }
        Block { x: 9; y: 27; width: 32; height: 12; color: root.shirt }
        Block { x: 41; y: 24; width: 5; height: 6; color: root.shirt }
        Block { x: 44; y: 25; width: 4; height: 5; color: root.skin }

        Block { x: 16 + root.look; y: root.blink ? 21 : 17; width: 3; height: root.blink ? 2 : 7; color: root.ink }
        Block { x: 31 + root.look; y: root.blink ? 21 : 17; width: 3; height: root.blink ? 2 : 7; color: root.ink }

        Item {
            visible: root.kind === "Main AI"
            Block { x: 20; y: 27; width: 10; height: 3; color: root.paper }
            Block { x: 23; y: 28; width: 4; height: 3; color: Theme.sun }
            Block { x: 24; y: 31; width: 2; height: 6; color: Theme.sun }
            Block { x: 9; y: 8; width: 32; height: 3; color: root.metal }
            Block { x: 6; y: 10; width: 4; height: 12; color: root.metal }
            Block { x: 40; y: 10; width: 4; height: 12; color: root.metal }
            Block { x: 45; y: 14; width: 12; height: 16; color: root.wood }
            Block { x: 46; y: 16; width: 10; height: 13; color: root.paper }
            Block { x: 49; y: 13; width: 4; height: 3; color: root.metal }
            Repeater {
                model: 3
                Block {
                    required property int index
                    x: 48; y: 18 + index * 4; width: 6; height: 2
                    color: root.working && Math.floor(root.beat / 5) % 4 > index ? Theme.leaf : "#c9c4ba"
                }
            }
        }

        Item {
            visible: root.kind === "Scout"
            Block { x: 13; y: 30; width: 7; height: 5; color: Qt.darker(root.shirt, 1.35) }
            Block { x: 30; y: 30; width: 7; height: 5; color: Qt.darker(root.shirt, 1.35) }
            Block { x: 5; y: 10; width: 40; height: 3; color: root.wood }
            Block { x: 14; y: 4; width: 22; height: 6; color: root.wood }
            Block { x: 14; y: 8; width: 22; height: 2; color: Theme.leaf }
            Item {
                x: root.working ? [0, -4, -9, -14, -14, -9, -4, 0][Math.floor(root.beat / 2) % 8] : 0
                Block { x: 48; y: 25; width: 3; height: 9; color: root.wood }
                Rectangle { x: 42; y: 11; width: 15; height: 15; radius: 7.5; color: "#80d8f1fb"; border.width: 3; border.color: root.metal }
            }
        }

        Item {
            visible: root.kind === "Archie"
            Block { x: 24; y: 27; width: 2; height: 12; color: root.paper }
            Block { x: 13; y: 30; width: 6; height: 5; color: root.paper }
            Block { x: 14; y: 28; width: 2; height: 4; color: Theme.sun }
            Block { x: 40; y: 32; width: 19; height: 15; color: "#2f6fa8" }
            Repeater {
                model: 3
                Block {
                    required property int index
                    x: 42; y: 35 + index * 4; height: 2; color: root.paper
                    width: root.working ? Math.max(0, Math.min(15, (root.beat % 36 - index * 9) * 2)) : 15
                }
            }
            Item {
                x: root.working ? Math.min(12, root.beat % 9 * 2) : 8
                y: root.working ? Math.min(2, Math.floor(root.beat % 36 / 9)) * 4 : 0
                Block { x: 43; y: 20; width: 4; height: 11; color: "#f2b632" }
                Block { x: 43; y: 18; width: 4; height: 3; color: Theme.sakura }
                Block { x: 44; y: 31; width: 2; height: 3; color: root.ink }
            }
        }

        Item {
            visible: root.kind === "Mason"
            Block { x: 14; y: 27; width: 3; height: 12; color: Theme.sun }
            Block { x: 33; y: 27; width: 3; height: 12; color: Theme.sun }
            Block { x: 9; y: 33; width: 32; height: 2; color: root.paper }
            Block { x: 6; y: 11; width: 38; height: 3; color: "#f2b632" }
            Block { x: 12; y: 4; width: 26; height: 7; color: "#f2b632" }
            Block { x: 23; y: 2; width: 4; height: 9; color: Qt.darker("#f2b632", 1.2) }
        }

        Item {
            visible: root.kind === "Paige"
            Block { x: 23; y: 27; width: 4; height: 12; color: root.paper }
            Block { x: 24; y: 30; width: 2; height: 2; color: root.ink }
            Block { x: 24; y: 34; width: 2; height: 2; color: root.ink }
            Rectangle { x: 12; y: 15; width: 11; height: 11; color: "transparent"; border.width: 2; border.color: root.ink }
            Rectangle { x: 27; y: 15; width: 11; height: 11; color: "transparent"; border.width: 2; border.color: root.ink }
            Block { x: 23; y: 19; width: 4; height: 2; color: root.ink }
            Block { x: 19; y: 6; width: 12; height: 6; color: root.wood }
            Block { x: 38; y: 28; width: 21; height: 15; color: Theme.sun }
            Block { x: 39; y: 27; width: 9; height: 14; color: root.paper }
            Block { x: 49; y: 27; width: 9; height: 14; color: root.paper }
            Repeater {
                model: 6
                Block {
                    required property int index
                    x: index < 3 ? 41 : 51; y: 30 + index % 3 * 3; width: 5; height: 1; color: root.metal
                }
            }
            Block {
                readonly property real turn: root.working ? 1 - root.beat % 12 / 5.5 : 0
                x: turn < 0 ? 48.5 + 9 * turn : 48.5; y: 26
                width: 9 * Math.abs(turn); height: 14; color: "#e4ddcf"
            }
        }

        Item {
            visible: root.kind === "Dash"
            Block { x: 9; y: 31; width: 32; height: 3; color: root.paper }
            Block { x: 10; y: 6; width: 28; height: 6; color: root.shirt }
            Block { x: 34; y: 10; width: 14; height: 3; color: Qt.darker(root.shirt, 1.3) }
            Block { x: 42; y: 26; width: 17; height: 14; color: "#c79a62" }
            Block { x: 49; y: 26; width: 3; height: 14; color: root.paper }
            Repeater {
                model: 3
                Block {
                    required property int index
                    visible: root.working
                    x: (index * 2 + 6 - root.beat % 6) % 6 - 3; y: 14 + index * 9
                    width: 7; height: 2; color: Theme.steel
                }
            }
        }

        Item {
            visible: root.kind === "Dot"
            Block { x: 13; y: 30; width: 4; height: 3; color: Theme.sun }
            Block { x: 21; y: 34; width: 4; height: 3; color: Theme.sakuraDk }
            Block { x: 31; y: 30; width: 5; height: 4; color: Theme.leaf }
            Block { x: 11; y: 7; width: 25; height: 5; color: Theme.sun }
            Block { x: 15; y: 4; width: 18; height: 3; color: Theme.sun }
            Block { x: 25; y: 2; width: 2; height: 2; color: Theme.sun }
        }

        Item {
            visible: !root.known
            Block { x: 28; y: 30; width: 8; height: 6; color: Qt.darker(root.shirt, 1.3) }
            Item {
                x: 47; y: 28; width: 1; height: 1
                rotation: root.working ? [-20, 0, 20, 0][Math.floor(root.beat / 2) % 4] : 0
                Block { x: -2; y: -12; width: 4; height: 16; color: root.metal }
                Block { x: -5; y: -19; width: 3; height: 8; color: root.metal }
                Block { x: 2; y: -19; width: 3; height: 8; color: root.metal }
                Block { x: -5; y: -13; width: 10; height: 3; color: root.metal }
            }
        }
    }

    Item {
        visible: root.kind === "Mason"
        Block { x: 48; y: 43; width: 5; height: 4; color: Theme.sun }
        Block { x: 54; y: 43; width: 5; height: 4; color: Theme.sun }
        Item {
            x: 46; y: 29; width: 1; height: 1
            rotation: root.working ? [0, -20, -35, -35, 10, 60, 60, 30][root.beat % 8] : 0
            Block { x: -1; y: -14; width: 3; height: 18; color: root.wood }
            Block { x: -5; y: -19; width: 12; height: 6; color: root.metal }
        }
    }

    Item {
        id: easel
        visible: root.kind === "Dot"
        readonly property int strokes: root.working ? Math.floor(root.beat / 4) % 5 : 4
        Block { x: 49; y: 13; width: 11; height: 20; color: root.wood }
        Block { x: 50; y: 14; width: 9; height: 17; color: root.paper }
        Block { x: 50; y: 33; width: 2; height: 14; color: root.wood }
        Block { x: 57; y: 33; width: 2; height: 14; color: root.wood }
        Repeater {
            model: [Theme.sun, Theme.sakuraDk, Theme.leaf, "#f2b632"]
            Block {
                required property var modelData
                required property int index
                visible: index < easel.strokes
                x: 51; y: 16 + index * 4; width: 7; height: 2; color: modelData
            }
        }
        Item {
            y: root.working ? easel.strokes * 3 - 4 : 0
            Block { x: 41; y: 24; width: 8; height: 2; color: root.wood }
            Block { x: 48; y: 23; width: 4; height: 4; color: Theme.sun }
        }
    }
}
