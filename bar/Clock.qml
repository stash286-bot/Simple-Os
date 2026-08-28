import QtQuick
import Quickshell

Text {
    color: "#e0e0e0"
    font.pixelSize: 13
    text: Qt.formatDateTime(clock.date, "HH:mm:ss")

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
}
