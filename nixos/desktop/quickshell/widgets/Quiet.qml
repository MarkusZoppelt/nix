import QtQuick
import ".."
import "../ui"

Chip {
    id: root
    visible: Dnd.known
    color: Dnd.on ? Theme.orange : Theme.fgDark
    text: Dnd.on ? "󰂛" : "󰂚"
    tip: (Dnd.on ? "do not disturb on" : "notifications on") + "\nright-click: Hokum settings"
    onClicked: button => {
        if (button === Qt.RightButton)
            Dnd.settings();
        else
            Dnd.toggle();
    }
}
