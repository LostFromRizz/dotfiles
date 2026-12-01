pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

LazyLoader {
    id: root

    final property real x
    final property real y

    final property real implicitWidth: implicitPopupWidth
    final property real implicitHeight: implicitPopupHeight

    final property real implicitPopupWidth
    final property real implicitPopupHeight

    final property Region mask
}
