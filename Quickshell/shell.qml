// Import Paradise
import Quickshell
import Quickshell.Bluetooth // bluetooth
import Quickshell.Hyprland // hyprland
import Quickshell.Networking // wifi
import Quickshell.Services.Mpris // music
import Quickshell.Services.Pam // auth
import Quickshell.Services.Pipewire // sound
import Quickshell.Services.Polkit // UAC
import Quickshell.Services.SystemTray // tray
import Quickshell.Services.UPower // power
import Quickshell.Wayland // wayland
import Quickshell.Widgets // widgets
import Quickshell.WindowManager
import Quickshell.Io // Input Output
import QtQuick

// Import styles
import "Colors"

Scope {
    Variants {
        model: Quickshell.screens;

        delegate: Component {
            PanelWindow {
                // the screen from the screens list will be injected into this
                // property
                required property var modelData

                color: "#00000000" // transperent
                
                margins.top: 5
                margins.left: 5
                margins.right: 5
                

                Rectangle {
                    color: Colors.pineTree
                    radius: height / 2
                    height: parent.height
                    width: parent.width
                    border.color: Colors.boldGold
                    anchors.left: parent.left
                    Rectangle {
                        // Left bubble (workspaces and hypr-stuff idk)
                        id: leftBubble
                        color: Colors.redBow
                        radius: height / 2
                        height: parent.height * 2 / 3
                        width: parent.width * 5/16
                        anchors.rightMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: left
                        Text {
                            id: hyprWorkspaces
                        }
                    }
                    Rectangle {
                        // Center bubble (date and time)
                        id: centerBubble
                        color: Colors.redBow
                        radius: height / 2
                        height: parent.height * 2 / 3
                        width: parent.width * 5/18
                        Text {
                            id: clock
                            anchors.centerIn: parent
                            color: Colors.boldGold
        
                            Process {
                                id: dateProc
                                command: ["date"]
                                running: true
        
                                stdout: StdioCollector {
                                    onStreamFinished: clock.text = this.text
                                }
                            }
        
                            Timer {
                                interval: 1000
                                running: true
                                repeat: true
                                onTriggered: dateProc.running = true
                            }
                        }
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Rectangle {
                        id: rightBubble
                        color: Colors.merryGreen // after setting this to merryGreen, I was right, quickshell just doesn't want to move this bubble to the right.
                        radius: height / 2
                        height: parent.height * 2 / 3
                        width: parent.width * 5/16
                        
                        anchors.verticalCenter: parent.verticalCenter
                        // anchors.horizontalCenter: right // stop being stubborn quickshell move this bubble to the right >:(
                        // anchors.left: parent.width * 2/3
                        anchors.right: parent.right
                        anchors.rightMargin: 5 // optional spacing from the right edge
                    }
                    Text {
                        id: battery
                        anchors.centerIn: parent
                        Process {
                            id: batteryCheck
                            command: ["acpi -b"]
                        }
                    }
                }

                // we can then set the window's screen to the injected property
                screen: modelData

                anchors {
                    top: true
                    left: true
                    right: true
                }

                implicitHeight: 30
            }
        }
    }
}