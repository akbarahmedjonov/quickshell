import Quickshell
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: bar
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 30
    margins {
        top: 5
    }
    color: "transparent"

    Poller {
        id: clock
        command: "date +%H:%M"
        interval: 1000
    }

    Poller {
        id: vol
        command: "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf\"%d\", $2*100}'"
        interval: 100
    }

    Poller {
        id: bat
        command: "cat /sys/class/power_supply/BAT1/capacity"
        interval: 30000
    }

    Poller {
        id: net
        command: "nmcli -t -f NAME connection show --active | head -n1"
        interval: 5000
    }

    RowLayout {
        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
            leftMargin: 14
        }
        spacing: 8

        Pill {
            icon: "time:"
            label: clock.value
            iconColor: "#8ec07c"
        }
    }

    RowLayout {
        id: centerGroup
        anchors.centerIn: parent
        spacing: 8
        Workspaces{}
    }

    RowLayout {
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
            rightMargin: 14
        }
        spacing: 8

        Pill {
            icon: "vol:"
            label: vol.value + "%"
            iconColor: "#fabd2f"
        }

        Pill {
            icon: "net:"
            label: net.value
            iconColor: "#d3869b"
        }

        Pill {
            icon: "bat:"
            label: bat.value + "%"
            iconColor: "#b8bb26"
        }
    }
}
