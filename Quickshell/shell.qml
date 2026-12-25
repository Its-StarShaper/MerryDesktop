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

                id: statusBar
                property real pad: 5
                
                margins.top: 5
                margins.left: 5
                margins.right: 5
                

                Rectangle {
                    id: barRoot
                    readonly property real pad: 6
                
                    color: Colors.pineTree
                    radius: height / 2
                    height: parent.height
                    width: parent.width
                    border.color: Colors.boldGold
                
                    Process {
                        id: dateProc
                        command: ["date"]
                        running: true
                
                        stdout: StdioCollector {
                            onStreamFinished: clock.text = this.text.trim()
                        }
                    }
                
                    Timer {
                        interval: 1000
                        running: true
                        repeat: true
                        onTriggered: {
                            dateProc.running = false
                            dateProc.running = true
                        }
                    }
                
                    Process {
                        id: batteryCheck
                        command: ["acpi", "-b"]
                        running: true
                
                        stdout: StdioCollector {
                            onStreamFinished: battery.text = this.text.trim()
                        }
                    }
                
                    Timer {
                        interval: 10000
                        running: true
                        repeat: true
                        onTriggered: {
                            batteryCheck.running = false
                            batteryCheck.running = true
                        }
                    }
                
                    Rectangle {
                        id: leftBubble
                        color: Colors.redBow
                        radius: height / 2
                        height: parent.height * 2 / 3
                        width: wsRow.implicitWidth + (barRoot.pad * 2)
                        anchors {
                            left: parent.left
                            leftMargin: 5
                            verticalCenter: parent.verticalCenter
                        }
                
                        Row {
                            id: wsRow
                            x: barRoot.pad
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 8
                
                            Repeater {
                                model: 10
                
                                Text {
                                    readonly property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                                    readonly property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
                                    text: index + 1
                                    color: isActive ? Colors.boldGold : (ws ? Colors.ice : Colors.boldRed)
                                    font {
                                        family: "JetBrainsMono Nerd Font"
                                        pixelSize: 13
                                        bold: isActive
                                    }
                
                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Hyprland.dispatch("workspace " + (index + 1))
                                    }
                                }
                            }
                        }
                    }
                
                    Rectangle {
                        id: centerBubble
                        color: Colors.redBow
                        radius: height / 2
                        height: parent.height * 2 / 3
                        width: Math.max(clock.implicitWidth + (barRoot.pad * 2), height)
                        anchors.centerIn: parent
                
                        Text {
                            id: clock
                            anchors.centerIn: parent
                            color: Colors.boldGold
                            font {
                                family: "JetBrainsMono Nerd Font"
                                pixelSize: 12
                            }
                        }
                    }
                
                    Rectangle {
                        id: rightBubble
                        color: Colors.redBow
                        radius: height / 2
                        height: parent.height * 2 / 3
                        width: Math.max(battery.implicitWidth + (barRoot.pad * 2), height)
                        anchors {
                            right: parent.right
                            rightMargin: 5
                            verticalCenter: parent.verticalCenter
                        }
                
                        Text {
                            id: battery
                            anchors.centerIn: parent
                            color: Colors.boldGold
                            font {
                                family: "JetBrainsMono Nerd Font"
                                pixelSize: 12
                            }
                            text: "..."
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