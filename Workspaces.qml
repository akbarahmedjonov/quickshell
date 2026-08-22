import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

Rectangle {
    implicitWidth: row.implicitWidth + 22
    implicitHeight: 30
    radius: height / 2
    color: "#282828"

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: Hyprland.workspaces

            Rectangle {
                visible: index < 11
                implicitWidth: modelData.active ? 40 : 15
                implicitHeight: 15
                radius: height / 2
                color: modelData.active ? "#83a598" : "#505050"
                border.width: 0

                Behavior on implicitWidth {
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
