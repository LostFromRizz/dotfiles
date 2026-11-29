pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Material3
import Quickshell
import Quickshell.Io
import qs.shared
import qs.shared.components
import qs.services
import qs.core
import QtQuick.Controls.Material as M3
import qs.features.search.models

QsPopup {
    id: root
    x: (Screen.width - implicitWidth) / 2
    y: (Screen.height - implicitHeight) / 2
    window: Overlay.window

    // color: 'red'

    readonly property size elevationSize: Material.shadowElevationSize(6)

    final property real suggestionsContainerHeight
    implicitWidth: implicitPopupWidth + elevationSize.width * 2
    implicitHeight: implicitPopupHeight + 12 + (48 * 5) + elevationSize.height * 2

    property bool opened: false

    ThemedPopup {
        id: _popup

        SearchBarViewModel {
            id: viewModel
            query: _popup.searchBar.text
            onCloseSearch: {
                _popup.close();
            }
        }

        onAboutToShow: {
            root.opened = true;
        }
        onClosed: {
            root.opened = false;
        }

        focus: true
        backgroundColor: "transparent"
        radius: 16
        elevation: 0
        spacing: 6
        x: root.elevationSize.width
        y: root.elevationSize.height

        readonly property SearchBar searchBar: contentItem as SearchBar

        contentItem: SearchBar {
            radius: _popup.radius
            elevation: 6
            focus: true
            focusedMargin: 0
            implicitWidth: 480 + leftPadding + rightPadding
            horizontalPadding: 12
            leftPadding: undefined
            rightPadding: undefined

            Keys.onPressed: event => viewModel.handleKeyPressed(event)

            onTextChanged: {
                if (text.length > 0) {
                    suggestionPopup.open();
                } else {
                    suggestionPopup.close();
                }
            }

            Popup {
                id: suggestionPopup
                closePolicy: Popup.NoAutoClose
                focus: false
                Binding {
                    target: root
                    when: _popup.searchBar.popup.visible
                    property: "suggestionsContainerHeight"
                    value: _popup.searchBar.popup.height
                }

                Binding {
                    target: viewModel
                    property: "suggestionListView"
                    value: suggestionPopup.contentItem
                }

                Theme.colorScheme: _popup.Theme.colorScheme
                y: _popup.searchBar.height + 12
                includeElevation: false
                width: _popup.width
                elevation: 6
                backgroundColor: Theme.colorScheme.surfaceContainerHigh

                readonly property ListView listview: contentItem as ListView

                contentItem: ListView {
                    implicitWidth: _popup.width
                    clip: true

                    implicitHeight: Math.min(contentHeight, 48 * 5)
                    model: viewModel.suggestionModel

                    keyNavigationEnabled: true
                    keyNavigationWraps: true
                    highlightFollowsCurrentItem: true
                    delegate: MenuItem {
                        id: delegateItem
                        required property int index
                        highlighted: ListView.view.currentIndex >= 0 && index >= 0 && ListView.view.currentIndex === index
                        backgroundColor: Theme.colorScheme.surfaceContainerHigh
                        required property DesktopEntry modelData
                        height: 48
                        width: ListView.view.width
                        text: modelData.name
                        icon.source: Quickshell.iconPath(modelData.icon, true)
                        onClicked: {
                            viewModel.select(modelData);
                        }

                        contentItem: RowLayout {
                            spacing: delegateItem.spacing
                            Loader {
                                active: delegateItem.icon.source.toString().length > 0
                                sourceComponent: Image {
                                    source: delegateItem.icon.source
                                    cache: delegateItem.icon.cache
                                    sourceSize: Qt.size(delegateItem.icon.width, delegateItem.icon.height)
                                    visible: status == Image.Ready
                                }

                                Layout.preferredWidth: delegateItem.icon.width
                                Layout.preferredHeight: delegateItem.icon.height
                            }

                            Text {
                                text: delegateItem.text
                                color: delegateItem.textColor
                                font: delegateItem.font
                            }
                            Item {
                                Layout.fillWidth: true
                            }
                        }
                    }
                    highlightMoveDuration: 0

                    ScrollIndicator.vertical: ScrollIndicator {}
                }
            }
        }
    }

    property IpcHandler ipcHandler: IpcHandler {
        target: "search"

        function open(): void {
            root.open();
        }

        function close(): void {
            root.close();
        }

        function toggle(): void {
            if (root.opened) {
                root.close();
            } else {
                root.open();
            }
        }
    }
}
