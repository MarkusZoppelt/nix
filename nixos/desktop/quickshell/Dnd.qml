pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Hokum's Do not disturb. One long-running watcher, no polling.
Singleton {
    id: root
    property bool on: false
    property bool known: false

    function toggle() {
        Quickshell.execDetached([Theme.hokum, "dnd", "toggle"]);
    }

    function settings() {
        Run.detached([Theme.hokum]);
    }

    Process {
        id: watch
        running: true
        command: [Theme.hokum, "dnd", "--watch", "--json"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    root.on = JSON.parse(data).dnd === true;
                    root.known = true;
                } catch (e) {
                }
            }
        }
        onRunningChanged: if (!running) {
            root.known = false;
            retry.restart();
        }
    }

    // Hokum restarts with the session; reconnect when it does.
    Timer {
        id: retry
        interval: 5000
        onTriggered: watch.running = true
    }
}
