pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.core
import Material3

SearchBar {
    Binding {
        target: root
        property: "implicitSearchBarHeight"
        value: _popup.searchBar.implicitHeight
    }
    radius: _popup.radius
    elevation: 6
    focus: true
    focusedMargin: 0
    implicitWidth: 480 + leftPadding + rightPadding
    horizontalPadding: 12
    leftPadding: undefined
    rightPadding: undefined
    // backgroundColor: Theme.colorScheme.surfaceContainerLow
    trailing: IconButton {
        icon.name: "clear"
        contentColor: Theme.colorScheme.onSurfaceVariant
        Theme.iconSize: _popup.searchBar.Theme.iconSize
        visible: _popup.searchBar.activeFocus
    }

    // Keys.onEscapePressed: function (event): void {
    //     root.close();
    // }
    //
    // Keys.onUpPressed: function(event): void {
    //
    // }

    Keys.onPressed: event => {
        if (event.key == Qt.Key_Escape) {
            root.close();
        }
        console.log(highlightedIndex);
    // if (event.key === Qt.Key_Down) {
    //     listView.forceActiveFocus()
    //
    //     if (listView.currentIndex < 0)
    //         listView.currentIndex = 0
    //
    //     event.accepted = true
    // } else if (event.key === Qt.Key_Up) {
    //     listView.forceActiveFocus()
    //
    //     if (listView.currentIndex < 0)
    //         listView.currentIndex = listView.count - 1
    //
    //     event.accepted = true
    // }
    }
}
