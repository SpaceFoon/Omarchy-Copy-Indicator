import QtQuick
import Quickshell.Io
import qs.Ui

BarWidget {
    id: root
    moduleName: "io.github.spacefoon.copy-indicator"

    property bool flash: false
    property bool primed: false
    // Only fixed event markers reach QML. Never pass clipboard data as arguments.
    readonly property string eventCommand: "cat >/dev/null || exit 0; case \"${CLIPBOARD_STATE:-data}\" in data|sensitive) printf 'copy\\n';; nil|clear) printf 'empty\\n';; *) printf 'empty\\n';; esac"

    visible: flash
    // Collapse along the bar's layout axis when the indicator is hidden.
    implicitWidth: root.vertical || flash ? indicator.implicitWidth : 0
    implicitHeight: !root.vertical || flash ? indicator.implicitHeight : 0

    function startWatcher() {
        if (watcher.running) return
        primed = false
        watcher.running = true
    }

    function handleEvent(event) {
        if (event !== "copy" && event !== "empty") return
        // The first selection notification is the existing clipboard snapshot.
        if (!primed) {
            primed = true
            return
        }
        if (event !== "copy") return
        flash = true
        hideTimer.restart()
    }

    Component.onCompleted: startWatcher()

    Process {
        id: watcher
        command: ["wl-paste", "--watch", "sh", "-c", root.eventCommand]
        stdout: SplitParser {
            onRead: function(data) { root.handleEvent(data) }
        }
        stderr: SplitParser {
            onRead: function(data) { /* Do not log clipboard-related data. */ }
        }
    }

    Timer {
        interval: 5000
        repeat: true
        running: !watcher.running
        onTriggered: root.startWatcher()
    }

    Timer {
        id: hideTimer
        interval: 2000
        onTriggered: root.flash = false
    }

    WidgetButton {
        id: indicator
        anchors.fill: parent
        bar: root.bar
        text: "✓ Copied!"
        // Reserve the full rotated label length along the vertical bar.
        textRotation: root.vertical ? (root.bar.position === "left" ? -90 : 90) : 0
        fixedHeight: root.vertical ? Math.ceil(labelWidth + 2 * scaledHorizontalMargin) : -1
        foreground: "#7fbf7f"
        tooltipText: "Copied!"
    }
}
