// Config originally done by Google AI but I modified it _and_ I understand the code.
// I did some of the comments.

// Import Heaven (patent pending lol)
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

// The MerryDesktop palette (I forgot Linux was case sensitive lol my bad been a windows user for too long)
import "Colors"

ShellRoot {
    id: root
    property bool launcherOpen: false

    // Here, Hyprland, you can toggle it from your config. :>
    IpcHandler {
        target: "launcher"
        function toggle(): void {
            root.launcherOpen = !root.launcherOpen;
            if (root.launcherOpen) {
                searchInput.text = "";
                appList.currentIndex = 0;
                searchInput.forceActiveFocus();
            }
        }
    }

    PanelWindow {
        id: overlay
        visible: root.launcherOpen
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.launcherOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        color: "#00000000" // I know Andrew hates transperent full-length flyouts but what other choice do I have..
        MouseArea {
            anchors.fill: parent
            onClicked: root.launcherOpen = false // No, Quickshell, the launcher has to close.
        }

        // FINALLY WE CAN SEE THE ACTUAL LAUNCHER
        Rectangle {
            width: 500
            height: 400
            anchors.centerIn: parent
            color: Colors.pineTree
            radius: height / 16
            border.color: Colors.boldGold
            border.width: 2
            MouseArea { 
                anchors.fill: parent 
            }
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                TextField {
                    id: searchInput
                    Layout.fillWidth: true
                    padding : 3
                    placeholderText: "Search " // there should be a search icon but ChromeOS hates me (I also hate ChromeOS can't wait for the day the school lets us use Arch)
                    placeholderTextColor: Colors.boldGold
                    color: Colors.boldGold
                    font.pixelSize: 16
                    background: Rectangle {
                        color: Colors.redBow
                        radius: height / 2
                        border.color: Colors.boldGold
                    }

                    Keys.onEscapePressed: root.launcherOpen = false // close the launcher
                    Keys.onDownPressed: appList.incrementCurrentIndex()
                    Keys.onUpPressed: appList.decrementCurrentIndex()
                    Keys.onReturnPressed: {
                        if (appList.currentItem) {
                            appList.currentItem.launch();
                        }
                    }
                }

                // Filter desktop entries dynamically
                ScriptModel {
                    id: filteredApps
                    values: {
                        const q = searchInput.text.trim().toLowerCase();
                        const apps = [...DesktopEntries.applications.values];
                        if (q === "") return apps;
                        return apps.filter(app => 
                            app.name && app.name.toLowerCase().includes(q)
                        );
                    }
                }

                ListView {
                    id: appList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: filteredApps
                    highlightMoveDuration: 0

                    delegate: Rectangle {
                        id: itemDelegate
                        required property var modelData
                        required property int index

                        width: appList.width
                        height: 44
                        radius: height / 2
                        color: ListView.isCurrentItem ? Colors.redBow : "transparent"
                        border.color: ListView.isCurrentItem ? Colors.boldGold : "transparent"
                        
                        function launch() {
                            modelData.execute();
                            root.launcherOpen = false;
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 12

                            IconImage {
                                source: Quickshell.iconPath(itemDelegate.modelData.icon, true)
                                implicitWidth: 24
                                implicitHeight: 24
                            }

                            Text {
                                Layout.fillWidth: true
                                text: itemDelegate.modelData.name
                                color: Colors.boldGold
                                font.pixelSize: 14
                                elide: Text.ElideRight
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: appList.currentIndex = itemDelegate.index
                            onClicked: itemDelegate.launch()
                        }
                    }
                }
            }
        }
    }
}