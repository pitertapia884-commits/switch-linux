import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

Window {
    id: root

    visible: true
    visibility: Window.FullScreen
    title: "Switch Linux — HOME"
    color: palette.background

    property bool darkTheme: true
    property int selectedIndex: 0
    property int focusedArea: 0 // 0 = software row, 1 = lower navigation
    property int selectedDestination: 0

    QtObject {
        id: palette

        readonly property color background: root.darkTheme ? "#050505" : "#e9e9e9"
        readonly property color surface: root.darkTheme ? "#151515" : "#f7f7f7"
        readonly property color surfaceRaised: root.darkTheme ? "#222222" : "#ffffff"
        readonly property color foreground: root.darkTheme ? "#f3f3f3" : "#202020"
        readonly property color muted: root.darkTheme ? "#969696" : "#777777"
        readonly property color outline: root.darkTheme ? "#383838" : "#c9c9c9"
        readonly property color accent: root.darkTheme ? "#8b1e32" : "#e85b22"
        readonly property color tileIdle: root.darkTheme ? "#292929" : "#d1d1d1"
    }

    ListModel {
        id: softwareModel
        ListElement { title: "Biblioteca"; symbol: "▦"; tint: "#545454" }
        ListElement { title: "Juego"; symbol: "◇"; tint: "#8b3b45" }
        ListElement { title: "Multimedia"; symbol: "♫"; tint: "#46636c" }
        ListElement { title: "Galería"; symbol: "▧"; tint: "#7b6447" }
        ListElement { title: "Ajustes"; symbol: "⚙"; tint: "#555b68" }
        ListElement { title: "Navegador"; symbol: "◎"; tint: "#476b58" }
        ListElement { title: "Favoritos"; symbol: "☆"; tint: "#806d48" }
    }

    ListModel {
        id: destinationModel
        ListElement { title: "Noticias"; symbol: "▤" }
        ListElement { title: "Tienda"; symbol: "▣" }
        ListElement { title: "Álbum"; symbol: "▧" }
        ListElement { title: "Mandos"; symbol: "⌘" }
        ListElement { title: "Configuración"; symbol: "⚙" }
        ListElement { title: "Suspender"; symbol: "◌" }
    }

    function moveSoftware(delta) {
        selectedIndex = Math.max(0, Math.min(softwareModel.count - 1, selectedIndex + delta))
        focusedArea = 0
    }

    function moveDestination(delta) {
        selectedDestination = Math.max(0, Math.min(destinationModel.count - 1, selectedDestination + delta))
        focusedArea = 1
    }

    function activateSelection() {
        if (focusedArea === 0) {
            statusText.text = softwareModel.get(selectedIndex).title + " — prototipo: acción aún no implementada"
        } else {
            var destination = destinationModel.get(selectedDestination).title
            if (destination === "Configuración") {
                darkTheme = !darkTheme
                statusText.text = "Tema cambiado"
            } else if (destination === "Suspender") {
                statusText.text = "La suspensión manual se integrará en una etapa posterior"
            } else {
                statusText.text = destination + " — destino pendiente de implementación"
            }
        }
    }

    Keys.priority: Keys.BeforeItem
    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Left) {
            if (focusedArea === 0) moveSoftware(-1)
            else moveDestination(-1)
            event.accepted = true
        } else if (event.key === Qt.Key_Right) {
            if (focusedArea === 0) moveSoftware(1)
            else moveDestination(1)
            event.accepted = true
        } else if (event.key === Qt.Key_Up) {
            focusedArea = 0
            event.accepted = true
        } else if (event.key === Qt.Key_Down) {
            focusedArea = 1
            event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            activateSelection()
            event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
            focusedArea = 0
            statusText.text = "HOME"
            event.accepted = true
        } else if (event.key === Qt.Key_F10) {
            darkTheme = !darkTheme
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        color: palette.background
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Math.max(28, root.width * 0.055)
        anchors.rightMargin: Math.max(28, root.width * 0.055)
        anchors.topMargin: Math.max(22, root.height * 0.055)
        anchors.bottomMargin: Math.max(18, root.height * 0.035)
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(42, root.height * 0.075)

            Rectangle {
                width: 42
                height: 42
                radius: 21
                color: palette.surfaceRaised
                border.color: palette.outline
                Text {
                    anchors.centerIn: parent
                    text: "P"
                    color: palette.foreground
                    font.pixelSize: 19
                    font.bold: true
                }
            }

            ColumnLayout {
                spacing: 1
                Text {
                    text: "HOME"
                    color: palette.foreground
                    font.pixelSize: 19
                    font.weight: Font.DemiBold
                }
                Text {
                    text: "Switch Linux"
                    color: palette.muted
                    font.pixelSize: 12
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: Qt.formatDateTime(new Date(), "ddd d MMM")
                color: palette.muted
                font.pixelSize: 14
            }
            Text {
                text: "  ◉  ⋮"
                color: palette.foreground
                font.pixelSize: 18
            }
        }

        Item { Layout.fillHeight: true; Layout.maximumHeight: root.height * 0.12 }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 18

            Text {
                text: "Programas"
                color: palette.foreground
                font.pixelSize: Math.max(17, Math.min(23, root.width * 0.018))
                font.weight: Font.Medium
                Layout.leftMargin: 4
            }

            Item {
                id: softwareViewport
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(root.height * 0.34, 250)
                clip: true

                Row {
                    id: softwareRow
                    spacing: Math.max(16, root.width * 0.018)
                    y: 0

                    x: {
                        var tileWidth = Math.min(softwareViewport.height * 0.78, 190)
                        var gap = spacing
                        var stride = tileWidth + gap
                        var centerOffset = (softwareViewport.width - tileWidth) / 2
                        return centerOffset - root.selectedIndex * stride
                    }

                    Behavior on x {
                        NumberAnimation {
                            duration: 230
                            easing.type: Easing.OutCubic
                        }
                    }

                    Repeater {
                        model: softwareModel

                        delegate: Item {
                            required property int index
                            required property string title
                            required property string symbol
                            required property string tint

                            width: Math.min(softwareViewport.height * 0.78, 190)
                            height: softwareViewport.height

                            Rectangle {
                                id: tile
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width
                                height: parent.width
                                radius: 9
                                color: palette.tileIdle
                                border.width: root.selectedIndex === index ? 3 : 1
                                border.color: root.selectedIndex === index
                                              ? palette.accent : palette.outline
                                scale: root.selectedIndex === index ? 1.0 : 0.91

                                Behavior on scale {
                                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    radius: 5
                                    color: tint
                                    opacity: root.darkTheme ? 0.72 : 0.82
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: symbol
                                    color: "#ffffff"
                                    font.pixelSize: parent.width * 0.42
                                }

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    height: 4
                                    color: palette.accent
                                    visible: root.selectedIndex === index
                                }
                            }

                            Text {
                                anchors.top: tile.bottom
                                anchors.topMargin: 10
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width + 12
                                text: title
                                color: root.selectedIndex === index ? palette.foreground : palette.muted
                                font.pixelSize: 14
                                font.weight: root.selectedIndex === index ? Font.DemiBold : Font.Normal
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    root.selectedIndex = index
                                    root.focusedArea = 0
                                }
                            }
                        }
                    }
                }
            }

            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 7
                Repeater {
                    model: softwareModel.count
                    delegate: Rectangle {
                        required property int index
                        width: root.selectedIndex === index ? 18 : 6
                        height: 6
                        radius: 3
                        color: root.selectedIndex === index ? palette.accent : palette.muted
                        opacity: root.selectedIndex === index ? 1 : 0.45
                        Behavior on width { NumberAnimation { duration: 150 } }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true; Layout.maximumHeight: root.height * 0.13 }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: palette.outline
            opacity: 0.75
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 18
            Layout.preferredHeight: Math.max(58, root.height * 0.105)
            spacing: Math.max(12, root.width * 0.018)

            Repeater {
                model: destinationModel

                delegate: Item {
                    required property int index
                    required property string title
                    required property string symbol

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    implicitWidth: 80

                    Column {
                        anchors.centerIn: parent
                        spacing: 5

                        Rectangle {
                            width: 42
                            height: 34
                            radius: 5
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: root.focusedArea === 1 && root.selectedDestination === index
                                   ? palette.accent : palette.surfaceRaised
                            border.color: palette.outline
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: symbol
                                color: root.focusedArea === 1 && root.selectedDestination === index
                                       ? "#ffffff" : palette.foreground
                                font.pixelSize: 19
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: title
                            color: root.focusedArea === 1 && root.selectedDestination === index
                                   ? palette.foreground : palette.muted
                            font.pixelSize: 11
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.selectedDestination = index
                            root.focusedArea = 1
                            root.activateSelection()
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 14

            Text {
                text: "← →  Navegar     ↑ ↓  Cambiar sección     Enter  Aceptar     Esc  Volver"
                color: palette.muted
                font.pixelSize: 11
            }

            Item { Layout.fillWidth: true }

            Text {
                id: statusText
                text: "Prototipo de HOME"
                color: palette.muted
                font.pixelSize: 11
            }
        }
    }

    Component.onCompleted: forceActiveFocus()
}
