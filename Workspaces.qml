import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    readonly property string compositor:
        Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ? "hyprland"
        : Quickshell.env("NIRI_SOCKET") ? "niri"
        : ""
    readonly property bool isNiri: root.compositor === "niri"

    function findRow(wsId: int): int {
        for (let i = 0; i < niriModel.count; i++)
            if (niriModel.get(i).id === wsId) return i
        return -1
    }

    // Diff incoming workspaces into the ListModel by id so existing
    // delegates survive and their Behaviors animate.
    function applyNiri(list: var): void {
        if (!Array.isArray(list)) return
        const sorted = list.slice().sort((a, b) => a.idx - b.idx)
        const seen = []
        for (const w of sorted) {
            const entry = {
                id: w.id,
                idx: w.idx,
                output: w.output ?? "",
                name: w.name ?? String(w.idx),
                active: !!w.is_active
            }
            const rowIdx = root.findRow(w.id)
            if (rowIdx === -1)
                niriModel.append(entry)
            else
                niriModel.set(rowIdx, entry)
            seen.push(w.id)
        }
        for (let i = niriModel.count - 1; i >= 0; i--)
            if (!seen.includes(niriModel.get(i).id))
                niriModel.remove(i)
    }

    function activateNiri(wsId: int): void {
        const row = root.findRow(wsId)
        if (row === -1) {
            refreshProc.running = true
            return
        }
        const output = niriModel.get(row).output
        for (let i = 0; i < niriModel.count; i++) {
            if (niriModel.get(i).output !== output) continue
            const want = i === row
            if (!!niriModel.get(i).active !== want)
                niriModel.setProperty(i, "active", want)
        }
    }

    function handleNiriEvent(line: string): void {
        let ev
        try {
            ev = JSON.parse(line)
        } catch (e) {
            return
        }
        if (ev.WorkspacesChanged)
            root.applyNiri(ev.WorkspacesChanged.workspaces)
        else if (ev.WorkspacesUpdated)
            root.applyNiri(ev.WorkspacesUpdated.workspaces)
        else if (ev.WorkspaceActivated)
            root.activateNiri(ev.WorkspaceActivated.id)
    }

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 30
    radius: height / 2
    color: "#282828"

    Component.onCompleted: {
        if (root.isNiri)
            refreshProc.running = true
    }

    ListModel { id: niriModel }

    // Live event stream: instant updates, no polling.
    Process {
        id: eventStream
        command: ["niri", "msg", "--json", "event-stream"]
        running: root.isNiri
        stdout: SplitParser {
            onRead: data => root.handleNiriEvent(data.trim())
        }

        onExited: reconnectTimer.restart()
    }

    // Restart the stream if niri restarts.
    Timer {
        id: reconnectTimer
        interval: 2000
        onTriggered: eventStream.running = root.isNiri
    }

    // One-shot seed at startup.
    Process {
        id: refreshProc
        command: ["niri", "msg", "--json", "workspaces"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.applyNiri(JSON.parse(this.text.trim()))
                } catch (e) {}
            }
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: root.isNiri ? niriModel : Hyprland.workspaces

            Rectangle {
                readonly property bool isActive: root.isNiri
                    ? active === true
                    : modelData.active === true

                visible: index < 11
                implicitWidth: isActive ? 40 : 15
                implicitHeight: 15
                radius: height / 2
                color: isActive ? "#83a598" : "#505050"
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
