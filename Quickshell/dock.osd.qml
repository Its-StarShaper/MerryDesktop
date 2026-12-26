import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Widgets

import "Colors"

Scope {
	id: dockRoot
	
	property real lastTrackPos: 0
	property bool mediaPopupOpen: false
	
	readonly property var activePlayer: {
		const players = Mpris.players.values;
		for (let i = 0; i < players.length; i++) {
			if (players[i].playbackState === MprisPlaybackState.Playing) {
				return players[i];
			}
		}
		return players.length > 0 ? players[0] : null;
	}

	readonly property real trackRatio: (activePlayer && activePlayer.length > 0)
		? Math.max(0, Math.min(1, activePlayer.position / activePlayer.length))
		: 0

	readonly property var sinkNode: Pipewire.defaultAudioSink
	readonly property var sinkAudio: sinkNode?.audio ?? null
	readonly property bool sinkMuted: sinkAudio?.muted ?? false
	readonly property real sinkVolume: sinkAudio?.volume ?? 0

	readonly property var micNode: Pipewire.defaultAudioSource
	readonly property var micAudio: micNode?.audio ?? null
	readonly property bool micMuted: micAudio?.muted ?? false
	readonly property real micVolume: micAudio?.volume ?? 0

	
	property list<MprisPlayer> activePlayers: []

	PwObjectTracker {
		objects: [ dockRoot.sinkNode, dockRoot.micNode ]
	}

	function updateActivity(player) {
        activePlayers = activePlayers.filter(p => p !== player)
        if (player.playbackState !== MprisPlaybackState.Stopped)
            activePlayers.unshift(player)
	}
	
	function setSinkVolume(val: real): void {
		if (!sinkAudio) return;
		sinkAudio.volume = Math.max(0, Math.min(1, val));
	}

	function toggleSinkMute(): void {
		if (!sinkAudio) return;
		sinkAudio.muted = !sinkAudio.muted;
	}

	function setMicVolume(val: real): void {
		if (!micAudio) return;
		micAudio.volume = Math.max(0, Math.min(1, val));
	}

	function toggleMicMute(): void {
		if (!micAudio) return;
		micAudio.muted = !micAudio.muted;
	}

	// Normalized 0.0 to 1.0
	property real brightness: 0.5

	Process {
		id: readBrightnessProc
		command: [ "brightnessctl", "-m" ]
		running: true

		stdout: SplitParser {
			onRead: (line) => {
				const parts = line.trim().split(",");
				if (parts.length >= 4 && !brightDrag.pressed) {
					const pct = Number(parts[3].replace("%", ""));
					if (!Number.isNaN(pct)) {
						const clamped = Math.max(0, Math.min(1, pct / 100));
						if (Math.abs(clamped - dockRoot.brightness) > 0.005) {
							dockRoot.brightness = clamped;
							dockRoot.triggerOsd();
						}
					}
				}
			}
		}
	}

	Process {
		id: writeBrightnessProc
		onExited: () => dockRoot.refreshBrightness()
	}

	function refreshBrightness(): void {
		readBrightnessProc.running = false;
		readBrightnessProc.running = true;
	}

	function setBrightnessRatio(ratio: real): void {
		const clamped = Math.max(0, Math.min(1, ratio));
		const pct = Math.round(clamped * 100);
		dockRoot.brightness = clamped;
		dockRoot.triggerOsd();
		writeBrightnessProc.running = false;
		writeBrightnessProc.command = [ "brightnessctl", "set", pct + "%" ];
		writeBrightnessProc.running = true;
	}

	property bool osdPopped: false

	Timer {
		id: osdTimer
		interval: 1250
		repeat: false
		onTriggered: dockRoot.osdPopped = false
	}

	function triggerOsd(): void {
		dockRoot.osdPopped = true;
		osdTimer.restart();
	}

	Connections {
		target: dockRoot.sinkAudio
		function onVolumeChanged() { dockRoot.triggerOsd(); }
		function onMutedChanged() { dockRoot.triggerOsd(); }
	}

	Connections {
		target: dockRoot.micAudio
		function onVolumeChanged() { dockRoot.triggerOsd(); }
		function onMutedChanged() { dockRoot.triggerOsd(); }
	}

	PanelWindow {
			id: dockWindow
			anchors.bottom: true
			margins.bottom: 5
			exclusiveZone: 0
	
			property bool isEdgeHovered: false
			property bool isPillHovered: false
			property bool isDragging: false
	
			readonly property bool expanded:
				dockRoot.osdPopped ||
				isEdgeHovered ||
				isPillHovered ||
				isDragging ||
				brightDrag.pressed ||
				mediaDrag.pressed
	
			implicitWidth: 820
			implicitHeight: 36
			color: "transparent"
	
			MouseArea {
				anchors.fill: parent
				hoverEnabled: true
				propagateComposedEvents: true
				acceptedButtons: Qt.NoButton
				onEntered: {
					dockWindow.isEdgeHovered = true;
					dockRoot.triggerOsd();
				}
				onExited: {
					dockWindow.isEdgeHovered = false;
				}
			}
	
			Rectangle {
				id: pill
				anchors {
					bottom: parent.bottom
					horizontalCenter: parent.horizontalCenter
				}
				width: dockWindow.expanded ? 820 : 144
				height: parent.height
				radius: height / 2
				clip: true
				color: Colors.pineTree
				border.color: Colors.boldGold
				border.width: 1
	
				Behavior on width {
					NumberAnimation {
						duration: 180
						easing.type: Easing.OutCubic
					}
				}
	
				HoverHandler {
					id: dockHover
					onHoveredChanged: {
						dockWindow.isPillHovered = hovered;
						if (hovered) {
							dockRoot.triggerOsd();
						}
					}
				}

			RowLayout {
				anchors {
					fill: parent
					leftMargin: 14
					rightMargin: 24
				}
				spacing: 6

				// --- Output Volume Section ---
				Rectangle {
					Layout.preferredWidth: 24
					Layout.preferredHeight: 24
					radius: 12
					color: dockRoot.sinkMuted ? Colors.boldRed : "transparent"

					Text {
						anchors.centerIn: parent
						font.family: "JetBrainsMono Nerd Font"
						font.pixelSize: 16
						text: dockRoot.sinkMuted ? "󰝟" : ""
						color: dockRoot.sinkMuted ? Colors.snow : Colors.boldGold
					}

					MouseArea {
						anchors.fill: parent
						cursorShape: Qt.PointingHandCursor
						onClicked: {
							dockRoot.toggleSinkMute();
							dockRoot.triggerOsd();
						}
					}
				}

				Item {
					visible: dockWindow.expanded
					opacity: dockWindow.expanded ? 1 : 0
					Layout.fillWidth: true
					Layout.preferredHeight: 16

					Behavior on opacity {
						NumberAnimation { duration: 140 }
					}

					Rectangle {
						anchors.verticalCenter: parent.verticalCenter
						width: parent.width
						height: 8
						radius: height / 2
						color: Colors.redBow

						Rectangle {
							anchors {
								left: parent.left
								top: parent.top
								bottom: parent.bottom
							}
							width: parent.width * (sinkDrag.pressed ? sinkDrag.dragRatio : dockRoot.sinkVolume)
							radius: parent.radius
							color: dockRoot.sinkMuted ? Colors.boldRed : Colors.boldGold
						}
					}

					MouseArea {
						id: sinkDrag
						anchors.fill: parent
						cursorShape: Qt.PointingHandCursor
						property real dragRatio: dockRoot.sinkVolume

						function updateFromX(xPos: real): void {
							const ratio = Math.max(0, Math.min(1, xPos / width));
							dragRatio = ratio;
							dockRoot.setSinkVolume(ratio);
						}

						onPressed: (mouse) => {
							dockWindow.isDragging = true;
							updateFromX(mouse.x);
						}
						onPositionChanged: (mouse) => {
							if (pressed) updateFromX(mouse.x);
						}
						onReleased: () => dockWindow.isDragging = false
						onCanceled: () => dockWindow.isDragging = false
					}
				}

				Text {
					visible: dockWindow.expanded
					Layout.preferredWidth: 36
					horizontalAlignment: Text.AlignRight
					font.family: "JetBrainsMono Nerd Font"
					font.pixelSize: 11
					color: dockRoot.sinkMuted ? Colors.boldRed : Colors.snow
					text: dockRoot.sinkMuted ? "MUTE" : Math.round(dockRoot.sinkVolume * 100) + "%"
				}

				// --- Mic Section ---
				Rectangle {
					Layout.preferredWidth: 24
					Layout.preferredHeight: 24
					radius: 12
					color: dockRoot.micMuted ? Colors.boldRed : "transparent"

					Text {
						anchors.centerIn: parent
						font.family: "JetBrainsMono Nerd Font"
						font.pixelSize: 16
						text: dockRoot.micMuted ? "" : ""
						color: dockRoot.micMuted ? Colors.snow : Colors.boldGold
					}

					MouseArea {
						anchors.fill: parent
						cursorShape: Qt.PointingHandCursor
						onClicked: {
							dockRoot.toggleMicMute();
							dockRoot.triggerOsd();
						}
					}
				}

				Item {
					visible: dockWindow.expanded
					opacity: dockWindow.expanded ? 1 : 0
					Layout.fillWidth: true
					Layout.preferredHeight: 16

					Behavior on opacity {
						NumberAnimation { duration: 140 }
					}

					Rectangle {
						anchors.verticalCenter: parent.verticalCenter
						width: parent.width
						height: 8
						radius: height / 2
						color: Colors.redBow

						Rectangle {
							anchors {
								left: parent.left
								top: parent.top
								bottom: parent.bottom
							}
							width: parent.width * (micDrag.pressed ? micDrag.dragRatio : dockRoot.micVolume)
							radius: parent.radius
							color: dockRoot.micMuted ? Colors.boldRed : Colors.boldGold
						}
					}

					MouseArea {
						id: micDrag
						anchors.fill: parent
						cursorShape: Qt.PointingHandCursor
						property real dragRatio: dockRoot.micVolume

						function updateFromX(xPos: real): void {
							const ratio = Math.max(0, Math.min(1, xPos / width));
							dragRatio = ratio;
							dockRoot.setMicVolume(ratio);
						}

						onPressed: (mouse) => {
							dockWindow.isDragging = true;
							updateFromX(mouse.x);
						}
						onPositionChanged: (mouse) => {
							if (pressed) updateFromX(mouse.x);
						}
						onReleased: () => dockWindow.isDragging = false
						onCanceled: () => dockWindow.isDragging = false
					}
				}

				Text {
					visible: dockWindow.expanded
					Layout.preferredWidth: 36
					horizontalAlignment: Text.AlignRight
					font.family: "JetBrainsMono Nerd Font"
					font.pixelSize: 11
					color: dockRoot.micMuted ? Colors.boldRed : Colors.snow
					text: dockRoot.micMuted ? "MUTE" : Math.round(dockRoot.micVolume * 100) + "%"
				}

				// --- Brightness Section ---
				Text {
					Layout.preferredWidth: 24
					horizontalAlignment: Text.AlignHCenter
					font.family: "JetBrainsMono Nerd Font"
					font.pixelSize: 16
					text: "󰃠"
					color: Colors.boldGold
				}

				Item {
					visible: dockWindow.expanded
					opacity: dockWindow.expanded ? 1 : 0
					Layout.fillWidth: true
					Layout.preferredHeight: 16

					Behavior on opacity {
						NumberAnimation { duration: 140 }
					}

					Rectangle {
						anchors.verticalCenter: parent.verticalCenter
						width: parent.width
						height: 8
						radius: height / 2
						color: Colors.redBow

						Rectangle {
							anchors {
								left: parent.left
								top: parent.top
								bottom: parent.bottom
							}
							width: parent.width * (brightDrag.pressed ? brightDrag.dragRatio : dockRoot.brightness)
							radius: parent.radius
							color: Colors.boldGold
						}
					}

					MouseArea {
						id: brightDrag
						anchors.fill: parent
						cursorShape: Qt.PointingHandCursor
						property real dragRatio: dockRoot.brightness

						function updateFromX(xPos: real): void {
							const ratio = Math.max(0, Math.min(1, xPos / width));
							dragRatio = ratio;
							dockRoot.setBrightnessRatio(ratio);
						}

						onPressed: (mouse) => {
							dockWindow.isDragging = true;
							updateFromX(mouse.x);
						}
						onPositionChanged: (mouse) => {
							if (pressed) updateFromX(mouse.x);
						}
						onReleased: () => dockWindow.isDragging = false
						onCanceled: () => dockWindow.isDragging = false
					}
				}

				Text {
					visible: dockWindow.expanded
					Layout.preferredWidth: 36
					horizontalAlignment: Text.AlignRight
					font.family: "JetBrainsMono Nerd Font"
					font.pixelSize: 11
					color: Colors.snow
					text: Math.round(dockRoot.brightness * 100) + "%"
				}

				// --- Media Section ---
				Rectangle {
					Layout.preferredWidth: 24
					Layout.preferredHeight: 24
					radius: 12
					color: "transparent"

					Text {
						anchors.centerIn: parent
						font.family: "JetBrainsMono Nerd Font"
						font.pixelSize: 16
						text: ""
						color: Colors.boldGold
					}
					MouseArea {
						anchors.fill: parent
						cursorShape: Qt.PointingHandCursor
						onClicked: {
							dockRoot.mediaPopupOpen = !dockRoot.mediaPopupOpen;
							dockRoot.triggerOsd();
						}
					}
				}

				Rectangle {
					visible: dockWindow.expanded
					Layout.preferredWidth: 24
					Layout.preferredHeight: 24
					radius: 12
					color: (dockRoot.activePlayer?.isPlaying ?? false) ? "transparent" : Colors.redBow

					Text {
						anchors.centerIn: parent
						font.family: "JetBrainsMono Nerd Font"
						font.pixelSize: 16
						text: (dockRoot.activePlayer?.isPlaying ?? false) ? "" : ""
						color: Colors.boldGold
					}

					MouseArea {
						anchors.fill: parent
						enabled: dockRoot.activePlayer?.canTogglePlaying ?? false
						cursorShape: Qt.PointingHandCursor
						onClicked: {
							dockRoot.activePlayer?.togglePlaying();
							dockRoot.triggerOsd();
						}
					}
				}

				Item {
					visible: dockWindow.expanded
					opacity: dockWindow.expanded ? 1 : 0
					Layout.fillWidth: true
					Layout.preferredHeight: 16

					Behavior on opacity {
						NumberAnimation { duration: 140 }
					}

					Connections {
						target: dockRoot.activePlayer
						function onPositionChanged() {
							const p = dockRoot.activePlayer;
							if (!p) {
								dockRoot.lastTrackPos = 0;
								mediaDrag.dragRatio = 0;
								return;
							}
							if (p.position + 1500000 < dockRoot.lastTrackPos) {
								mediaDrag.dragRatio = mediaDrag.pressed ? mediaDrag.dragRatio : 0;
							}
							dockRoot.lastTrackPos = p.position;
						}
						function onSeeked() {
							if (!mediaDrag.pressed && dockRoot.activePlayer) {
								dockRoot.lastTrackPos = dockRoot.activePlayer.position;
								mediaDrag.dragRatio = dockRoot.trackRatio;
							}
						}
					}

					Timer {
						interval: 1000
						repeat: true
						running: dockWindow.expanded && (dockRoot.activePlayer?.isPlaying ?? false)
						onTriggered: {
							if (dockRoot.activePlayer) {
								dockRoot.activePlayer.positionChanged();
							}
						}
					}

					Rectangle {
						anchors.verticalCenter: parent.verticalCenter
						width: parent.width
						height: 8
						radius: height / 2
						color: Colors.redBow

						Rectangle {
							anchors {
								left: parent.left
								top: parent.top
								bottom: parent.bottom
							}
							width: parent.width * (mediaDrag.pressed ? mediaDrag.dragRatio : dockRoot.trackRatio)
							radius: parent.radius
							color: Colors.boldGold
						}
					}

					MouseArea {
						id: mediaDrag
						anchors.fill: parent
						enabled: dockRoot.activePlayer?.canSeek ?? false
						cursorShape: Qt.PointingHandCursor
						property real dragRatio: dockRoot.trackRatio

						function seekToRatio(ratio: real): void {
							const clamped = Math.max(0, Math.min(1, ratio));
							dragRatio = clamped;
							if (dockRoot.activePlayer && dockRoot.activePlayer.canSeek && dockRoot.activePlayer.length > 0) {
								dockRoot.activePlayer.position = clamped * dockRoot.activePlayer.length;
							}
						}

						onPressed: (mouse) => {
							dockWindow.isDragging = true;
							seekToRatio(mouse.x / width);
						}
						onPositionChanged: (mouse) => {
							if (pressed) seekToRatio(mouse.x / width);
						}
						onReleased: () => dockWindow.isDragging = false
						onCanceled: () => dockWindow.isDragging = false
					}
				}
			}
		}
	}
	PanelWindow {
		id: mediaPlayerRoot
		visible: dockRoot.mediaPopupOpen
		color: "transparent"
		implicitWidth: 400
		implicitHeight: 600
		anchors.bottom: true
		margins.bottom: 48
		exclusiveZone: 0
		Rectangle {
			id: mediaPlayerPopup
			visible: dockRoot.mediaPopupOpen
			anchors.fill: parent
			color: Colors.pineTree
			radius: 25
			border.color: Colors.boldGold
			border.width: 1
			
			Column {
			    spacing: 3
    			anchors {
    				fill: parent
    				margins: 24
                    // topMargin: 15
    			}
                // I don't need this now playing section :)
    			// Text {anchors.verticalCenter: parent.left;font.family: "JetBrainsMono Nerd Font";font.pixelSize: 18;text: " Now Playing";color: Colors.boldGold;}
                ClippingRectangle { // the album art
                	width: parent.width
                	height: width
                	radius: 16
                	color: Colors.redBow
                    border.color: Colors.boldGold
                	Image {
                		anchors.fill: parent
                		source: dockRoot.activePlayer?.trackArtUrl ?? ""
                		fillMode: Image.PreserveAspectCrop
                		visible: status === Image.Ready
                	}
                }
           
    			Text {
    				width: parent.width
    				wrapMode: Text.Wrap
    				font.family: "JetBrainsMono Nerd Font"
    				font.pixelSize: 15
    				text: dockRoot.activePlayer?.trackAlbum || "Unknown Album"
    				color: Colors.boldGold
    			}
           
    			Text {
    				width: parent.width
    				wrapMode: Text.Wrap
    				font.family: "JetBrainsMono Nerd Font"
    				font.pixelSize: 25
    				text: dockRoot.activePlayer?.trackTitle || "Nothing Playing"
    				color: Colors.boldGold
    			}
           
    			Text {
    				width: parent.width
    				wrapMode: Text.Wrap
    				font.family: "JetBrainsMono Nerd Font"
    				font.pixelSize: 20
    				text: dockRoot.activePlayer?.trackArtist || "Unknown Artist"
    				color: Colors.boldGold
    			}
                Row {
                    Rectangle {
                        color: "transparent"
                        width: 24
                        height: 36
                        Text {
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 20
                            text: "󰒫"
                            color: (dockRoot.activePlayer?.canGoPrevious ?? false) ? Colors.boldGold : Colors.redBow
                        }
                       
                        MouseArea {
                            anchors.fill: parent
                            enabled: dockRoot.activePlayer?.canGoPrevious ?? false
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                dockRoot.activePlayer?.previous();
                            }
                        }
                    }
                    Rectangle {
    					color: "transparent"
                        width: 24
                        height: 36
    					Text {
    						font.family: "JetBrainsMono Nerd Font"
    						font.pixelSize: 20
    						text: (dockRoot.activePlayer?.isPlaying ?? false) ? "" : ""
    						color: Colors.boldGold
    					}
           
    					MouseArea {
    						anchors.fill: parent
    						enabled: dockRoot.activePlayer?.canTogglePlaying ?? false
    						cursorShape: Qt.PointingHandCursor
    						onClicked: {
    							dockRoot.activePlayer?.togglePlaying();
    						}
    					}
    				}
                    Rectangle {
                        color: "transparent"
                        width: 24
                        height: 36
                        Text {
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 20
                            text: "󰒬"
                            color: (dockRoot.activePlayer?.canGoNext ?? false) ? Colors.boldGold : Colors.redBow
                        }
                       
                        MouseArea {
                            anchors.fill: parent
                            enabled: dockRoot.activePlayer?.canGoNext ?? false
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                dockRoot.activePlayer?.next();
                            }
                        }
                    }
                }
                Item {
                	width: parent.width
                	height: 16
                                
                	Connections {
                		target: dockRoot.activePlayer
                		function onPositionChanged() {
                			const p = dockRoot.activePlayer;
                			if (!p) {
                				dockRoot.lastTrackPos = 0;
                				mediaDragPopup.dragRatio = 0;
                				return;
                			}
                			if (p.position + 1500000 < dockRoot.lastTrackPos) {
                				mediaDragPopup.dragRatio = mediaDragPopup.pressed ? mediaDragPopup.dragRatio : 0;
                			}
                			dockRoot.lastTrackPos = p.position;
                		}
                		function onSeeked() {
                			if (!mediaDragPopup.pressed && dockRoot.activePlayer) {
                				dockRoot.lastTrackPos = dockRoot.activePlayer.position;
                				mediaDragPopup.dragRatio = dockRoot.trackRatio;
                			}
                		}
                	}
                                
                	Timer {
                		interval: 1000
                		repeat: true
                		running: dockRoot.mediaPopupOpen && (dockRoot.activePlayer?.isPlaying ?? false)
                		onTriggered: {
                			if (dockRoot.activePlayer) {
                				dockRoot.activePlayer.positionChanged();
                			}
                		}
                	}
                                
                	Rectangle {
                		anchors.verticalCenter: parent.verticalCenter
                		width: parent.width
                		height: 8
                		radius: height / 2
                		color: Colors.redBow
                                
                		Rectangle {
                			anchors {
                				left: parent.left
                				top: parent.top
                				bottom: parent.bottom
                			}
                			width: parent.width * (mediaDragPopup.pressed ? mediaDragPopup.dragRatio : dockRoot.trackRatio)
                			radius: parent.radius
                			color: Colors.boldGold
                		}
                	}
                                
                	MouseArea {
                		id: mediaDragPopup
                		anchors.fill: parent
                		enabled: dockRoot.activePlayer?.canSeek ?? false
                		cursorShape: Qt.PointingHandCursor
                		property real dragRatio: dockRoot.trackRatio
                                
                		function seekToRatio(ratio: real): void {
                			const clamped = Math.max(0, Math.min(1, ratio));
                			dragRatio = clamped;
                			if (dockRoot.activePlayer && dockRoot.activePlayer.canSeek && dockRoot.activePlayer.length > 0) {
                				dockRoot.activePlayer.position = clamped * dockRoot.activePlayer.length;
                			}
                		}
                                
                		onPressed: (mouse) => {
                			dockWindow.isDragging = true;
                			seekToRatio(mouse.x / width);
                		}
                		onPositionChanged: (mouse) => {
                			if (pressed) seekToRatio(mouse.x / width);
                		}
                		onReleased: () => dockWindow.isDragging = false
                		onCanceled: () => dockWindow.isDragging = false
                	}
                }
			}
		}	
	}
}