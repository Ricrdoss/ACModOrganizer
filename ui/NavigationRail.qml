import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    height: 50
    color: Theme.bgSurface

    function focusSearch() {
        searchField.forceActiveFocus()
        searchField.selectAll()
    }

    Timer {
        id: searchDebounce
        interval: 120
        repeat: false
        onTriggered: appController.searchText = searchField.text
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.space20
        anchors.rightMargin: Theme.space20
        spacing: Theme.space12

        // Horizontal Filter Pill Tabs
        Row {
            Layout.alignment: Qt.AlignVCenter
            spacing: Theme.space4

            Repeater {
                model: [
                    { mode: 0, label: "All",           count: carModel.totalCount },
                    { mode: 2, label: "Auto-Detected", count: carModel.detectedCount },
                    { mode: 1, label: "Missing",       count: carModel.missingCount },
                    { mode: 3, label: "Pending",       count: carModel.pendingCount },
                    { mode: 4, label: "Verified",      count: carModel.savedCount }
                ]

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isSelected: appController.filterMode === modelData.mode

                    implicitWidth: tabRow.implicitWidth + 20
                    height: 32
                    radius: Theme.radiusPill
                    color: isSelected ? Theme.bgActive : (tabMouse.containsMouse ? Theme.bgHover : "transparent")
                    border.color: isSelected ? Theme.borderHover : "transparent"
                    border.width: 1

                    Row {
                        id: tabRow
                        anchors.centerIn: parent
                        spacing: Theme.space6

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            color: isSelected ? Theme.textPrimary : Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.weight: isSelected ? Font.DemiBold : Font.Medium
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            implicitWidth: Math.max(20, countLbl.implicitWidth + 10)
                            height: 18
                            radius: Theme.radiusPill
                            color: isSelected ? Theme.primary : Theme.bgInput

                            Text {
                                id: countLbl
                                anchors.centerIn: parent
                                text: modelData.count
                                font.family: Theme.fontFamilyMono
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                color: isSelected ? Theme.primaryText : Theme.textSecondary
                            }
                        }
                    }

                    MouseArea {
                        id: tabMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: appController.filterMode = modelData.mode
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        // Search Input
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 280
            Layout.maximumWidth: 340
            height: 34
            radius: Theme.radiusPill
            color: Theme.bgInput
            border.color: searchField.activeFocus ? Theme.borderFocus : Theme.borderDefault
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.space12
                anchors.rightMargin: Theme.space8
                spacing: Theme.space8

                Image {
                    Layout.alignment: Qt.AlignVCenter
                    width: 14
                    height: 14
                    source: Theme.isDarkMode ? "icons/search_white.svg" : "icons/search.svg"
                    sourceSize.width: 28
                    sourceSize.height: 28
                    opacity: 0.6
                }

                TextField {
                    id: searchField
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    placeholderText: "Search cars, brands, folders... (Ctrl+F)"
                    placeholderTextColor: Theme.textMuted
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    verticalAlignment: Text.AlignVCenter
                    background: null
                    selectByMouse: true
                    text: appController.searchText

                    onTextChanged: searchDebounce.restart()
                    Keys.onEscapePressed: {
                        text = ""
                        appController.searchText = ""
                        focus = false
                    }
                }

                // Pixel-exact centered clear button
                Rectangle {
                    Layout.alignment: Qt.AlignVCenter
                    width: 18
                    height: 18
                    radius: Theme.radiusPill
                    color: clearMouse.containsMouse ? Theme.bgHover : "transparent"
                    visible: searchField.text.length > 0

                    Canvas {
                        anchors.centerIn: parent
                        width: 8
                        height: 8
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = Theme.textSecondary
                            ctx.lineWidth = 1.5
                            ctx.lineCap = "round"
                            ctx.beginPath()
                            ctx.moveTo(1, 1); ctx.lineTo(7, 7)
                            ctx.moveTo(7, 1); ctx.lineTo(1, 7)
                            ctx.stroke()
                        }
                    }

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            searchDebounce.stop()
                            searchField.text = ""
                            appController.searchText = ""
                        }
                    }
                }
            }
        }

        // View Mode Switcher (Grid | Table)
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: 34
            implicitWidth: 76
            radius: Theme.radiusPill
            color: Theme.bgInput
            border.color: Theme.borderDefault
            border.width: 1

            Row {
                anchors.centerIn: parent
                spacing: 2

                Rectangle {
                    width: 34
                    height: 28
                    radius: Theme.radiusPill
                    color: !Theme.isTableView ? Theme.bgActive : (gridHover.containsMouse ? Theme.bgHover : "transparent")

                    Image {
                        anchors.centerIn: parent
                        width: 14
                        height: 14
                        source: Theme.isDarkMode ? "icons/grid_white.svg" : "icons/grid.svg"
                        sourceSize.width: 28
                        sourceSize.height: 28
                        opacity: !Theme.isTableView ? 1.0 : 0.45
                    }

                    MouseArea {
                        id: gridHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.isTableView = false
                        ToolTip.visible: containsMouse
                        ToolTip.text: "Grid view"
                    }
                }

                Rectangle {
                    width: 34
                    height: 28
                    radius: Theme.radiusPill
                    color: Theme.isTableView ? Theme.bgActive : (tableHover.containsMouse ? Theme.bgHover : "transparent")

                    Image {
                        anchors.centerIn: parent
                        width: 14
                        height: 14
                        source: Theme.isDarkMode ? "icons/table_white.svg" : "icons/table.svg"
                        sourceSize.width: 28
                        sourceSize.height: 28
                        opacity: Theme.isTableView ? 1.0 : 0.45
                    }

                    MouseArea {
                        id: tableHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.isTableView = true
                        ToolTip.visible: containsMouse
                        ToolTip.text: "Table view"
                    }
                }
            }
        }
    }
}
