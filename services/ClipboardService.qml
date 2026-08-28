import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: service
    property var history: []
    property var pinnedIds: []

    Component.onCompleted: {
        clipboardWatcher.running = true
        seedHistory.running = true
    }

    function refresh() {
        if (!historyLoad.running) historyLoad.running = true
    }

    function search(query) {
        var needle = String(query || "").toLowerCase()
        return history.filter(function(entry) {
            return !needle || entry.title.toLowerCase().indexOf(needle) !== -1
        }).sort(function(left, right) {
            return Number(right.pinned) - Number(left.pinned)
        })
    }

    function copy(result) {
        if (!result || !/^\d+$/.test(result.id)) return
        Quickshell.execDetached(["bash", "-c", "cliphist decode \"$1\" | wl-copy", "_", result.id])
    }

    function remove(result) {
        if (!result || !result.raw) return
        deleteEntry.exec(["bash", "-c", "printf '%s\\n' \"$1\" | cliphist delete", "_", result.raw])
    }

    function togglePin(result) {
        if (!result) return
        var next = pinnedIds.slice()
        var index = next.indexOf(result.id)
        if (index === -1) next.push(result.id)
        else next.splice(index, 1)
        pinnedIds = next
        rebuildResults(history.map(function(entry) { return entry.raw }))
    }

    function clear() { clearHistory.running = true }

    function rebuildResults(lines) {
        var next = []
        for (var i = 0; i < lines.length; i++) {
            var raw = lines[i]
            var separator = raw.indexOf("\t")
            if (separator <= 0) continue
            var id = raw.substring(0, separator)
            var title = raw.substring(separator + 1).replace(/\n/g, " ")
            next.push({ id: id, raw: raw, title: title || "Clipboard entry", subtitle: pinnedIds.indexOf(id) !== -1 ? "Pinned" : "Clipboard", provider: "clipboard", pinned: pinnedIds.indexOf(id) !== -1 })
        }
        history = next
    }

    property var clipboardWatcher: Process {
        command: ["wl-paste", "--watch", "cliphist", "store"]
    }

    property var seedHistory: Process {
        command: ["bash", "-c", "wl-paste | cliphist store"]
        onExited: service.refresh()
    }

    property var historyLoad: Process {
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: service.rebuildResults(text.trim() ? text.trim().split("\n") : [])
        }
    }

    property var deleteEntry: Process { onExited: service.refresh() }

    property var clearHistory: Process {
        command: ["cliphist", "wipe"]
        onExited: {
            service.pinnedIds = []
            service.history = []
        }
    }
}
