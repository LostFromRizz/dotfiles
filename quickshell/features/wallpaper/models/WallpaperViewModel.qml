pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import qs.shared
import qs.core

ViewModel {
    id: viewModel

    readonly property alias ready: listener.ready
    readonly property alias wallpaperPath: listener.wallpaperPath

    PreferencesListener {
        id: listener
        property string wallpaperPath: Paths.wallpaperDir + `/fusu-meiniang.png`
        property bool ready

        function onLoaded(): void {
            wallpaperPath = Preferences.getString("wallpaper", listener.wallpaperPath);
            ready = true;
        }
    }

    function resolvePath(path: string): var {
        if (!path || path.length <= 0) {
            console.error("Invalid wallpaper path:", path);
            return null;
        }
        return path;
    }

    IpcHandler {
        target: "wallpaper"

        function set(value: string): void {
            const path = viewModel.resolvePath(value);
            if (path) {
                Preferences.setString("wallpaper", value);
                genColors.exec(["matugen", "--quiet", "--source-color-index=0", "image", value]);
            }
        }
    }

    Process {
        id: genColors
        // stdout: StdioCollector {
        //     onStreamFinished: console.log(`${this.text}`)
        // }
        // stderr: StdioCollector {
        //     onStreamFinished: console.log(`${this.text}`)
        // }
    }
}
