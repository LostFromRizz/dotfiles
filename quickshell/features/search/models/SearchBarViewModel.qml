import Quickshell
import qs.shared
import qs.core
import QtQuick

ViewModel {
    id: viewModel

    final property string query

    readonly property alias suggestionModel: _suggestionModel

    final property ListView suggestionListView

    ScriptModel {
        id: _suggestionModel
        values: {
            let preparedNames = DesktopEntries.applications.values.map(function (entry) {
                return {
                    entry: entry,
                    name: Utils.fuzzyPrepare(`${entry.name} `)
                };
            });

            return Utils.fuzzyGo(viewModel.query, preparedNames, {
                all: true,
                key: "name"
            }).map(r => {
                return r.obj.entry;
            });
        }
        onValuesChanged: {
            resetCurrentIndex();
        }

        function resetCurrentIndex(): void {
            if (!viewModel.suggestionListView) {
                return;
            }

            if (values.length > 0) {
                viewModel.suggestionListView.currentIndex = -1;
                viewModel.suggestionListView.incrementCurrentIndex();
            } else {
                viewModel.suggestionListView.currentIndex = -1;
            }
        }
    }

    onSuggestionListViewChanged: {
        _suggestionModel.resetCurrentIndex();
    }

    signal closeSearch

    function handleKeyPressed(event: KeyEvent) {
        switch (event.key) {
        case Qt.Key_Escape:
            viewModel.closeSearch();
            break;
        case Qt.Key_Down:
            viewModel.suggestionListView.incrementCurrentIndex();
            break;
        case Qt.Key_Up:
            viewModel.suggestionListView.decrementCurrentIndex();
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            select(_suggestionModel.values[suggestionListView.currentIndex]);
            break;
        }
    }

    function select(entry: DesktopEntry): void {
        if (!entry) {
            return;
        }

        if (!entry.runInTerminal) {
            entry.execute();
        } else {
            console.warn("TODO");
        }

        viewModel.closeSearch();
    }
}
