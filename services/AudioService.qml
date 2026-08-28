import QtQuick
import Quickshell.Services.Pipewire

QtObject {
    readonly property var sink: Pipewire.defaultAudioSink

    function search(query) {
        if (!sink || !sink.audio) return [{ id: "volume", title: "No audio output", subtitle: "PipeWire is unavailable", provider: "volume" }]
        var value = Math.round(sink.audio.volume * 100) + "%"
        return [{ id: "volume", title: sink.audio.muted ? "Muted" : "Output volume", subtitle: value, provider: "volume", native: sink }]
    }

    function activate(result) {
        if (result && result.native && result.native.audio) result.native.audio.muted = !result.native.audio.muted
    }
}
