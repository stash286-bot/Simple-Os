import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root
    property var applications: []

    function search(query) {
        var needle = String(query || "").trim().toLowerCase()
        var matches = []
        for (var i = 0; i < applications.length; i++) {
            var app = applications[i]
            var name = app.title.toLowerCase()
            var subtitle = app.subtitle.toLowerCase()
            var score = 0
            if (!needle) score = 1
            else if (name === needle) score = 400
            else if (name.indexOf(needle) === 0) score = 300
            else if (name.indexOf(needle) !== -1) score = 200
            else if (subtitle.indexOf(needle) !== -1) score = 100
            if (score > 0) matches.push({ id: app.id, title: app.title, subtitle: app.subtitle, icon: app.icon, provider: "apps", score: score })
        }
        matches.sort(function(a, b) { return b.score - a.score || a.title.localeCompare(b.title) })
        if (matches.length === 0 && needle) {
            return [{ id: "google", title: "Search Google", subtitle: String(query), provider: "google", score: 1 }]
        }
        return matches.slice(0, 7)
    }

    function launch(result) {
        if (!result) return
        if (result.provider === "google") {
            Quickshell.execDetached(["xdg-open", "https://www.google.com/search?q=" + encodeURIComponent(result.subtitle)])
        } else if (result.id) {
            Quickshell.execDetached(["gtk-launch", result.id])
        }
    }

    property var applicationScan: Process {
        id: applicationScan
        running: true
        command: ["bash", "-lc", "for f in /usr/share/applications/*.desktop \"$HOME\"/.local/share/applications/*.desktop; do [ -f \"$f\" ] || continue; awk -v file=\"$f\" 'BEGIN{FS=\"=\"} /^\\[Desktop Entry\\]/{inside=1; next} /^\\[/{inside=0} inside && $1==\"Name\" && !name{name=substr($0,6)} inside && $1==\"Comment\" && !comment{comment=substr($0,9)} inside && $1==\"Icon\" && !icon{icon=substr($0,6)} inside && $1==\"NoDisplay\"{hidden=substr($0,11)} END{if(name && hidden != \"true\") {n=split(file, parts, \"/\"); printf \"%s\\t%s\\t%s\\t%s\\n\", parts[n], name, comment, icon}}' \"$f\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                var next = []
                var lines = text.trim().split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var fields = lines[i].split("\t")
                    if (fields.length >= 2) next.push({ id: fields[0], title: fields[1], subtitle: fields[2] || "Application", icon: fields[3] || "" })
                }
                root.applications = next
            }
        }
    }
}
