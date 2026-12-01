pragma ComponentBehavior: Bound
import QtQuick
import Material3
import Quickshell
import Quickshell.Hyprland

QsAbstractPopup {
    id: root

    property color color: 'transparent'

    function open() {
        loading = true;
    }

    function close() {
        if (active) {
            // qmllint disable missing-property
            const popup = item.popup;
            // qmllint enable missing-property
            popup.close();
        }
    }

    final required property QtObject window

    default final property Component popup

    component: PopupWindow {
        id: popupWindow

        anchor.window: root.window
        anchor.rect.x: root.x
        anchor.rect.y: root.y
        mask: root.mask
        Binding {
            root {
                implicitPopupWidth: popupWindow.popup?.implicitWidth ?? 0
                implicitPopupHeight: popupWindow.popup?.implicitHeight ?? 0
            }
        }

        implicitHeight: root.implicitHeight
        implicitWidth: root.implicitWidth

        visible: true
        color: root.color
        // color: 'red'

        final readonly property alias popup: loader.popup

        Connections {
            target: loader.popup
            function onClosed(): void {
                root.active = false;
            }
        }

        Loader {
            id: loader
            final readonly property Popup popup: item instanceof Popup ? item as Popup : null
            sourceComponent: root.popup
            onLoaded: {
                if (popup) {
                    popupWindow.visible = true;
                    popup.open();
                }
            }
        }

        Connections {
            target: Hyprland
            function onRawEvent(event) {
                if (event.name === "openwindow" || event.name === "fullscreen") {
                    grab.active = false;
                }
            }
        }

        HyprlandFocusGrab {
            id: grab
            active: true
            windows: popupWindow
            onActiveChanged: {
                if (!active && loader.popup) {
                    loader.popup.close();
                }
            }
        }
    }
}
