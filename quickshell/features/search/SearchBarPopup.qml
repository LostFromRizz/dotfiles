pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Material3
import Quickshell
import Quickshell.Io
import qs.shared.components
import qs.features.search.models

QsPanelPopup {
    id: root

    x: (Screen.width - implicitWidth) / 2
    y: ((Screen.height - implicitHeight) + gap + (shadowElevationSize.height * 2)) / 2

    readonly property real gap: 12
    readonly property real containerHeight: 48.0
    readonly property real maxSuggestionCount: 5
    readonly property real elevation: 6.0
    readonly property size shadowElevationSize: Material.shadowElevationSize(elevation)

    implicitWidth: implicitPopupWidth + shadowElevationSize.width * 2
    implicitHeight: implicitPopupHeight + gap + (containerHeight * maxSuggestionCount) + shadowElevationSize.height * 2

    property real __implicitSuggestionListHeight

    mask: Region {
        height: root.implicitHeight
        width: root.implicitWidth
        intersection: Intersection.Xor

        Region {
            width: root.implicitPopupWidth
            height: root.implicitPopupHeight + root.gap + root.__implicitSuggestionListHeight
            x: root.shadowElevationSize.width
            y: root.shadowElevationSize.height
            intersection: Intersection.Subtract
        }
    }

    popup: ThemedPopup {
        id: _popup

        // we are gonna use seperate elevation for both search bar and suggestions popup
        elevation: 0
        includeElevation: false
        verticalPadding: 0
        horizontalPadding: 0
        backgroundColor: "transparent"

        // center it
        x: root.shadowElevationSize.width
        y: root.shadowElevationSize.height

        focus: true

        SearchBarViewModel {
            id: viewModel
            query: (_popup.contentItem as SearchBar).text
        }

        contentItem: MSearchBar {
            onActiveFocusChanged: {
                contentItem.forceActiveFocus();
            }
            focus: true
            preferredHeight: root.containerHeight

            onExitSearch: {
                suggestionsList.close();
                _popup.close();
            }

            suggestionsList: SuggestionsList {
                y: _popup.contentItem.height + root.gap
                model: viewModel.suggestionModel
                // qmllint disable missing-property
                query: _popup.contentItem.text
                implicitWidth: _popup.contentItem.implicitWidth
                onSelected: function (entry) {
                    viewModel.select(entry);
                }
                Binding {
                    when: _popup.contentItem.suggestionsList.visible
                    root {

                        __implicitSuggestionListHeight: _popup.contentItem.suggestionsList.implicitHeight
                    }
                }
                // qmllint enable missing-property

                enter: EnterAnimation {}
                exit: ExitAnimation {}
            }
        }

        enter: EnterAnimation {}
        exit: ExitAnimation {}
    }

    component SuggestionsList: ThemedPopup {
        id: suggestions
        elevation: root.elevation
        includeElevation: false
        required property var model
        required property string query

        signal selected(entry: DesktopEntry)

        readonly property ListView listview: contentItem as ListView

        backgroundColor: Theme.colorScheme.surfaceContainerHigh

        onQueryChanged: {
            if (suggestions.model.count > 0 && suggestions.query.length > 0) {
                listview.currentIndex = -1;
                listview.incrementCurrentIndex();

                suggestions.open();
            } else {
                suggestions.close();
            }
        }

        Connections {
            target: suggestions.model
            function onCountChanged(): void {
                if (suggestions.model.count > 0 && suggestions.query.length > 0) {
                    suggestions.listview.currentIndex = -1;
                    suggestions.listview.incrementCurrentIndex();

                    suggestions.open();
                } else {
                    suggestions.close();
                }
            }
        }

        verticalPadding: 0
        horizontalPadding: 0

        function incrementCurrentIndex(): void {
            listview.incrementCurrentIndex();
        }

        function decrementCurrentIndex(): void {
            listview.decrementCurrentIndex();
        }

        function selectCurrent(): void {
            // qmllint disable missing-property
            if (listview.currentItem) {
                selected(listview.currentItem.modelData);
            }
            // qmllint enable missing-property
        }

        contentItem: ListView {
            model: suggestions.model

            implicitWidth: suggestions.implicitWidth
            clip: true

            implicitHeight: Math.min(contentHeight, root.containerHeight * root.maxSuggestionCount)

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
                    suggestions.selected(modelData);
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

    component MSearchBar: SearchBar {
        id: searchBar
        required property real preferredHeight
        elevation: root.elevation
        includeElevation: false
        implicitHeight: preferredHeight
        implicitWidth: 460
        focusedMargin: 0 // always focused
        leading: Item {
            implicitHeight: searchBar.preferredHeight
            implicitWidth: searchBar.preferredHeight
            Icon {
                anchors.centerIn: parent
                name: "search"
                size: Math.max(searchBar.Theme.iconSize.height, searchBar.Theme.iconSize.width)
                color: Theme.colorScheme.onSurfaceVariant
            }
        }
        trailing: IconButton {
            icon.name: "clear"
            containerHeight: searchBar.preferredHeight
            icon.height: searchBar.Theme.iconSize.height
            icon.width: searchBar.Theme.iconSize.width
            visible: searchBar.text.length > 0
            contentColor: Theme.colorScheme.onSurfaceVariant
        }

        signal exitSearch
        required property SuggestionsList suggestionsList

        Keys.onPressed: function (event): void {
            switch (event.key) {
            case Qt.Key_Escape:
                event.accepted = true;
                searchBar.exitSearch();
                break;
            case Qt.Key_Down:
                event.accepted = true;
                suggestionsList.incrementCurrentIndex();
                break;
            case Qt.Key_Up:
                event.accepted = true;
                suggestionsList.decrementCurrentIndex();
                break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
                event.accepted = true;
                suggestionsList.selectCurrent();
                break;
            default:
                event.accepted = false;
                break;
            }
        }
    }

    component EnterAnimation: Transition {
        NumberAnimation {
            property: "scale"
            from: 0.8
            to: 1.0
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionSpecs.easingStandardDecelerateCubicBezier
            duration: MotionSpecs.durationMedium1
        }
        NumberAnimation {
            property: "opacity"
            from: 0.0
            to: 1.0
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionSpecs.expressiveFastEffectsBezier
            duration: MotionSpecs.expressiveFastEffectsDuration
        }
    }

    component ExitAnimation: Transition {
        NumberAnimation {
            property: "scale"
            from: 1.0
            to: 0.9
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionSpecs.easingStandardAccelerateCubicBezier
            duration: MotionSpecs.durationShort4
        }
        NumberAnimation {
            property: "opacity"
            from: 1.0
            to: 0.0
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionSpecs.expressiveFastEffectsBezier
            duration: MotionSpecs.expressiveFastEffectsDuration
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
            if (root.active) {
                root.close();
            } else {
                root.open();
            }
        }
    }
}
