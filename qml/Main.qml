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
    property int selectedSystemIndex: -1
    property bool filterFocus: false

    QtObject {
        id: palette
        readonly property color background: root.darkTheme ? "#242424" : "#eeeeee"
        readonly property color foreground: root.darkTheme ? "#f5f5f5" : "#242424"
        readonly property color muted: root.darkTheme ? "#a4a4a4" : "#737373"
        readonly property color accent: "#39b8e8"
        readonly property color circle: root.darkTheme ? "#414141" : "#ffffff"
        readonly property color outline: root.darkTheme ? "#565656" : "#c9c9c9"
    }

    ListModel {
        id: systemModel
        ListElement { title: "Nintendo Switch Online"; symbol: "●"; tint: "#e52b45" }
        ListElement { title: "Noticias"; symbol: "▤"; tint: "#555555" }
        ListElement { title: "Tienda"; symbol: "▣"; tint: "#d6a72b" }
        ListElement { title: "Álbum"; symbol: "▧"; tint: "#3d9bdb" }
        ListElement { title: "Mandos"; symbol: "⌁"; tint: "#777777" }
        ListElement { title: "Configuración"; symbol: "⚙"; tint: "#777777" }
        ListElement { title: "Suspender"; symbol: "⏻"; tint: "#777777" }
    }

    function moveSoftware(delta) {
        if (applicationsModel.count === 0) return
        selectedIndex = Math.max(0, Math.min(applicationsModel.count - 1, selectedIndex + delta))
        selectedSystemIndex = -1
        filterFocus = false
    }

    function changeFilter(delta) {
        const next = (applicationsModel.filterMode + delta + 3) % 3
        applicationsModel.setFilterMode(next)
        selectedIndex = 0
        selectedSystemIndex = -1
        filterFocus = true
    }

    function moveSystem(delta) {
        selectedSystemIndex = Math.max(0, Math.min(systemModel.count - 1,
                                                   selectedSystemIndex + delta))
    }

    function activateSelection() {
        if (selectedSystemIndex >= 0)
            statusText.text = systemModel.get(selectedSystemIndex).title + " — pendiente de integración"
        else
            if (applicationsModel.count === 0) { statusText.text = "No se encontraron aplicaciones gráficas" } else { const opened = applicationsModel.launch(selectedIndex); statusText.text = opened ? "Abriendo " + applicationsModel.nameAt(selectedIndex) : "No se pudo abrir " + applicationsModel.nameAt(selectedIndex) }
    }

    FocusScope {
        id: keyScope
        anchors.fill: parent
        focus: true
        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Left) {
                if (selectedSystemIndex >= 0) moveSystem(-1)
                else if (filterFocus) changeFilter(-1)
                else moveSoftware(-1)
                event.accepted = true
            } else if (event.key === Qt.Key_Right) {
                if (selectedSystemIndex >= 0) moveSystem(1)
                else if (filterFocus) changeFilter(1)
                else moveSoftware(1)
                event.accepted = true
            } else if (event.key === Qt.Key_Up) {
                selectedSystemIndex = -1
                filterFocus = true
                event.accepted = true
            } else if (event.key === Qt.Key_Down) {
                if (filterFocus) filterFocus = false
                else selectedSystemIndex = 0
                event.accepted = true
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                if (filterFocus) {
                    filterFocus = false
                } else {
                    activateSelection()
                }
                event.accepted = true
            } else if (event.key === Qt.Key_Escape) {
                selectedSystemIndex = -1
                statusText.text = "HOME"
                event.accepted = true
            } else if (event.key === Qt.Key_F10) {
                darkTheme = !darkTheme
                event.accepted = true
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: palette.background
    }

    // Barra superior: perfil a la izquierda; hora y estado del equipo a la derecha.
    Row {
        id: topBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Math.max(24, root.width * 0.035)
        height: Math.max(42, root.height * 0.07)
        spacing: 12

        Rectangle {
            width: 42; height: 42; radius: 21
            color: "#777777"
            border.color: "#aaaaaa"
            Text {
                anchors.centerIn: parent
                text: "P"
                color: "#ffffff"
                font.pixelSize: 20
                font.bold: true
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                text: "HOME"
                color: palette.foreground
                font.pixelSize: 20
                font.weight: Font.DemiBold
            }
            Text {
                text: "Switch Linux"
                color: palette.muted
                font.pixelSize: 12
            }
        }

        Item { width: Math.max(0, root.width - 360); height: 1 }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(new Date(), "h:mm AP")
            color: palette.foreground
            font.pixelSize: 17
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "◉  ▰"
            color: palette.foreground
            font.pixelSize: 18
        }
    }

    Text {
        id: sectionLabel
        anchors.left: parent.left
        anchors.leftMargin: Math.max(30, root.width * 0.045)
        anchors.top: topBar.bottom
        anchors.topMargin: root.height * 0.045
        text: "Programas"
        color: palette.accent
        font.pixelSize: Math.max(18, Math.min(24, root.width * 0.018))
        font.weight: Font.Medium
    }


    Row {
        id: filterRow
        anchors.right: parent.right
        anchors.rightMargin: Math.max(30, root.width * 0.045)
        anchors.verticalCenter: sectionLabel.verticalCenter
        spacing: 8
        Repeater {
            model: [
                { label: "Todo", mode: 0 },
                { label: "Aplicaciones", mode: 1 },
                { label: "Juegos", mode: 2 }
            ]
            delegate: Rectangle {
                required property string label
                required property int mode
                width: filterText.implicitWidth + 26
                height: 30
                radius: 15
                color: applicationsModel.filterMode === mode
                       ? (root.darkTheme ? "#454545" : "#d2d2d2")
                       : "transparent"
                border.width: (applicationsModel.filterMode === mode || root.filterFocus) ? 1 : 0
                border.color: applicationsModel.filterMode === mode && root.filterFocus
                              ? palette.accent : palette.outline
                Text {
                    id: filterText
                    anchors.centerIn: parent
                    text: label
                    color: palette.foreground
                    font.pixelSize: 12
                    font.weight: applicationsModel.filterMode === mode ? Font.DemiBold : Font.Normal
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        applicationsModel.setFilterMode(mode)
                        root.selectedIndex = 0
                        root.selectedSystemIndex = -1
                        root.filterFocus = true
                        keyScope.forceActiveFocus()
                    }
                }
            }
        }
    }

    // Carrusel principal de software: la selección queda centrada.
    Item {
        id: softwareViewport
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: sectionLabel.bottom
        anchors.topMargin: root.height * 0.012
        height: Math.min(root.height * 0.40, root.width * 0.25)
        clip: true

        Row {
            id: softwareRow
            spacing: Math.max(8, root.width * 0.006)
            height: softwareViewport.height
            x: (softwareViewport.width - tileSize) / 2 - selectedIndex * (tileSize + spacing)

            property real tileSize: Math.min(softwareViewport.height * 0.88, root.width * 0.205)

            Behavior on x {
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }

            Repeater {
                model: applicationsModel
                delegate: Item {
                    required property int index
                    required property string name
                    required property string iconName
                    width: softwareRow.tileSize + 10
                    height: softwareViewport.height

                    Rectangle {
                        id: cover
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        width: softwareRow.tileSize
                        height: softwareRow.tileSize
                        radius: 5
                        color: root.darkTheme ? "#353535" : "#d8d8d8"
                        border.width: root.selectedIndex === index ? 4 : 1
                        border.color: root.selectedIndex === index ? palette.accent : palette.outline
                        scale: root.selectedIndex === index ? 1 : 0.94

                        Behavior on scale {
                            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                        }

                        Image {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            height: parent.height * 0.72
                            source: "image://appicon/" + encodeURIComponent(iconName)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            asynchronous: true
                        }

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 7
                            color: "transparent"
                            border.width: 1
                            border.color: "#55ffffff"
                            radius: 2
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.selectedIndex = index
                            root.selectedSystemIndex = -1
                            root.filterFocus = false
                            keyScope.forceActiveFocus()
                        }
                    }
                }
            }
        }
    }

    // Controles inferiores circulares, como la fila de funciones de la Switch.
    Row {
        id: systemRow
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.height * 0.085
        spacing: Math.max(14, root.width * 0.018)
        height: Math.max(58, root.height * 0.085)

        Repeater {
            model: systemModel
            delegate: Item {
                required property int index
                required property string title
                required property string symbol
                required property string tint
                width: systemButton.width
                height: systemRow.height

                Rectangle {
                    id: systemButton
                    width: Math.min(64, root.height * 0.075)
                    height: width
                    radius: width / 2
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: root.selectedSystemIndex === index ? "#626262" : (index >= 4 ? "#666666" : palette.circle)
                    border.width: root.selectedSystemIndex === index ? 3 : 1
                    border.color: root.selectedSystemIndex === index ? palette.accent : palette.outline

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 5
                        radius: width / 2
                        color: tint
                        visible: index < 4
                    }

                    Text {
                        anchors.centerIn: parent
                        text: symbol
                        color: "#ffffff"
                        font.pixelSize: parent.width * 0.43
                        font.bold: true
                        visible: index < 4
                    }

                    // Iconos dibujados en QML: no dependen de glifos Unicode instalados.
                    Canvas {
                        anchors.centerIn: parent
                        width: parent.width * 0.58
                        height: width
                        visible: index >= 4

                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = "#ffffff"
                            ctx.fillStyle = "#ffffff"
                            ctx.lineWidth = 2.4
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"

                            if (index === 4) {
                                // Mando: contorno, cruceta y botones.
                                ctx.beginPath()
                                ctx.moveTo(8, 12)
                                ctx.bezierCurveTo(5, 12, 4, 17, 3, 23)
                                ctx.bezierCurveTo(2, 28, 6, 29, 9, 25)
                                ctx.lineTo(12, 22)
                                ctx.lineTo(22, 22)
                                ctx.lineTo(25, 25)
                                ctx.bezierCurveTo(28, 29, 32, 28, 31, 23)
                                ctx.bezierCurveTo(30, 17, 29, 12, 26, 12)
                                ctx.closePath()
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(8, 15); ctx.lineTo(8, 21)
                                ctx.moveTo(5, 18); ctx.lineTo(11, 18)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.arc(23, 16, 1.5, 0, Math.PI * 2)
                                ctx.arc(27, 20, 1.5, 0, Math.PI * 2)
                                ctx.fill()
                            } else if (index === 5) {
                                // Engranaje simplificado.
                                ctx.save()
                                ctx.translate(17, 17)
                                for (let i = 0; i < 8; i++) {
                                    ctx.save()
                                    ctx.rotate(i * Math.PI / 4)
                                    ctx.fillRect(-2, -15, 4, 6)
                                    ctx.restore()
                                }
                                ctx.beginPath()
                                ctx.arc(0, 0, 10, 0, Math.PI * 2)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.arc(0, 0, 3.5, 0, Math.PI * 2)
                                ctx.stroke()
                                ctx.restore()
                            } else if (index === 6) {
                                // Símbolo de encendido.
                                ctx.beginPath()
                                ctx.arc(17, 19, 11, Math.PI * 0.25, Math.PI * 1.75, false)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(17, 3)
                                ctx.lineTo(17, 17)
                                ctx.stroke()
                            }
                        }
                    }

                    Rectangle {
                        width: 7; height: 7; radius: 4
                        color: "#45d483"
                        anchors.right: parent.right
                        anchors.top: parent.top
                        visible: index === 0
                    }
                }

                Text {
                    anchors.top: systemButton.bottom
                    anchors.topMargin: 5
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: title
                    color: palette.foreground
                    font.pixelSize: 10
                    visible: root.selectedSystemIndex === index
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedSystemIndex = index
                        root.filterFocus = false
                        root.activateSelection()
                        keyScope.forceActiveFocus()
                    }
                }
            }
        }
    }

    Text {
        id: statusText
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: Math.max(24, root.width * 0.035)
        anchors.bottomMargin: 16
        text: "HOME"
        color: palette.muted
        font.pixelSize: 11
    }

    Component.onCompleted: Qt.callLater(function() {
        root.showFullScreen()
        keyScope.forceActiveFocus()
    })
}
