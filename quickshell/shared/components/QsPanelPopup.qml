pragma ComponentBehavior: Bound
import QtQuick
import Material3
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

QsAbstractPopup {
    id: root

    property color color: 'transparent'

    function open() {
        loading = true;
    }

    function close() {
        if (active) {
            const popup = (item as BasePanelWindow).popup;
            popup.close();
        }
    }

    default final property Component popup

    component: BasePanelWindow {}

    component BasePanelWindow: PanelWindow {
        id: window
        focusable: true
        mask: root.mask

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        implicitHeight: root.implicitHeight
        implicitWidth: root.implicitWidth
        anchors.top: true
        anchors.left: true
        margins {
            top: root.y
            left: root.x
        }

        Binding {
            root {
                implicitPopupWidth: window.popup.implicitWidth ?? 0
                implicitPopupHeight: window.popup.implicitHeight ?? 0
            }
        }

        visible: true
        color: root.color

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
            windows: window
            onActiveChanged: {
                if (!active && loader.popup) {
                    loader.popup.close();
                }
            }
        }
    }
}
