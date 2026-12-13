import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    height: 58
    color: Theme.bgSurface

    signal browseRequested()
    signal scanRequested()
    signal saveAllRequested()
    signal applyAllRequested()
    signal getModsRequested()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.space20
        anchors.rightMargin: Theme.space20
        spacing: Theme.space12

        // App Brand
        Row {
            spacing: Theme.space8
            Layout.alignment: Qt.AlignVCenter

            Image {
                width: 32
                height: 32
                source: "icons/app_icon.svg"
                sourceSize.width: 64
                sourceSize.height: 64
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: "AC Mod Organizer"
                font.family: Theme.fontFamilyDisplay
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Theme.textPrimary
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Item { width: 8 }

        // Unified Directory Input Pill
        Rectangle {
            Layout.fillWidth: true
            Layout.maximumWidth: 580
            height: 36
            radius: Theme.radiusSm
            color: Theme.bgInput
            border.color: pathInput.activeFocus ? Theme.borderFocus : (pathHover.hovered ? Theme.borderHover : Theme.borderDefault)
            border.width: 1

            HoverHandler { id: pathHover }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.space12
                anchors.rightMargin: Theme.space4
                spacing: Theme.space8

                Image {
                    Layout.alignment: Qt.AlignVCenter
                    width: 14
                    height: 14
                    source: Theme.isDarkMode ? "icons/folder_white.svg" : "icons/folder.svg"
                    sourceSize.width: 28
                    sourceSize.height: 28
                    opacity: 0.7
                }

                TextInput {
                    id: pathInput
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    text: appController.carsDir
                    color: Theme.textPrimary
                    font.family: Theme.fontFamilyMono
                    font.pixelSize: 11
                    selectByMouse: true
                    clip: true
                    verticalAlignment: Text.AlignVCenter
                    onTextEdited: appController.carsDir = text

                    Text {
                        anchors.fill: parent
                        visible: !pathInput.text && !pathInput.activeFocus
                        text: "Select Assetto Corsa content/cars folder"
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    id: browseBtn
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: 68
                    implicitHeight: 28
                    padding: 0
                    background: Rectangle {
                        radius: Theme.radiusXs
                        color: browseBtn.down ? Theme.bgActive : (browseBtn.hovered ? Theme.bgHover : Theme.bgCard)
                        border.color: Theme.borderDefault
                        border.width: 1
                    }
                    contentItem: Item {
                        Text {
                            anchors.centerIn: parent
                            text: "Browse"
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Medium
                        }
                    }
                    onClicked: root.browseRequested()
                }
            }
        }

        // Primary Scan Button (Pixel-exact centered icon + text)
        Button {
            id: scanBtn
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: 36
            implicitWidth: scanRow.implicitWidth + 28
            padding: 0
            enabled: !appController.isScanning && appController.carsDir !== ""
            background: Rectangle {
                radius: Theme.radiusSm
                color: {
                    if (!scanBtn.enabled) return Theme.bgHover
                    if (scanBtn.down) return Theme.primaryPressed
                    return scanBtn.hovered ? Theme.primaryHover : Theme.primary
                }
            }
            contentItem: Item {
                Row {
                    id: scanRow
                    anchors.centerIn: parent
                    spacing: Theme.space6

                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: 14
                        source: {
                            if (!scanBtn.enabled) return Theme.isDarkMode ? "icons/refresh_white.svg" : "icons/refresh_dark.svg"
                            return Theme.isDarkMode ? "icons/refresh_dark.svg" : "icons/refresh_white.svg"
                        }
                        sourceSize.width: 28
                        sourceSize.height: 28
                        opacity: scanBtn.enabled ? 1.0 : 0.45
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: appController.isScanning ? "Scanning..." : "Scan Cars"
                        color: scanBtn.enabled ? Theme.primaryText : Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                }
            }
            onClicked: root.scanRequested()
        }

        Item { Layout.fillWidth: true }

        // Get Mods Button
        Button {
            id: getModsBtn
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: 36
            implicitWidth: getModsLbl.implicitWidth + 24
            padding: 0
            background: Rectangle {
                radius: Theme.radiusSm
                color: getModsBtn.down ? Theme.bgActive : (getModsBtn.hovered ? Theme.bgHover : Theme.bgInput)
                border.color: Theme.borderDefault
                border.width: 1
            }
            contentItem: Item {
                Text {
                    id: getModsLbl
                    anchors.centerIn: parent
                    text: "Get Mods"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
            onClicked: root.getModsRequested()
        }

        // Apply All Suggestions
        Button {
            id: applyAllBtn
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: 36
            implicitWidth: applyRow.implicitWidth + 24
            padding: 0
            visible: carModel.detectedCount > 0 && !appController.isScanning
            background: Rectangle {
                radius: Theme.radiusSm
                color: applyAllBtn.down ? Theme.bgActive : (applyAllBtn.hovered ? Theme.bgHover : Theme.warningSurface)
                border.color: Theme.warningBorder
                border.width: 1
            }
            contentItem: Item {
                Row {
                    id: applyRow
                    anchors.centerIn: parent
                    spacing: Theme.space6

                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 13
                        height: 13
                        source: Theme.isDarkMode ? "icons/zap_white.svg" : "icons/zap.svg"
                        sourceSize.width: 26
                        sourceSize.height: 26
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Apply All (" + carModel.detectedCount + ")"
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                }
            }
            onClicked: root.applyAllRequested()
        }

        // Save All Pending
        Button {
            id: saveAllBtn
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: 36
            implicitWidth: saveRow.implicitWidth + 24
            padding: 0
            visible: carModel.pendingCount > 0 && !appController.isScanning
            background: Rectangle {
                radius: Theme.radiusSm
                color: saveAllBtn.down ? Theme.primaryPressed : (saveAllBtn.hovered ? Theme.primaryHover : Theme.primary)
            }
            contentItem: Item {
                Row {
                    id: saveRow
                    anchors.centerIn: parent
                    spacing: Theme.space6

                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 13
                        height: 13
                        source: Theme.isDarkMode ? "icons/save_dark.svg" : "icons/save_white.svg"
                        sourceSize.width: 26
                        sourceSize.height: 26
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Save All (" + carModel.pendingCount + ")"
                        color: Theme.primaryText
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                }
            }
            onClicked: root.saveAllRequested()
        }

        // Theme Toggle
        Button {
            id: themeToggleBtn
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: 36
            implicitHeight: 36
            padding: 0
            background: Rectangle {
                radius: Theme.radiusSm
                color: themeToggleBtn.down ? Theme.bgActive : (themeToggleBtn.hovered ? Theme.bgHover : Theme.bgInput)
                border.color: Theme.borderDefault
                border.width: 1
            }
            contentItem: Item {
                Image {
                    anchors.centerIn: parent
                    width: 15
                    height: 15
                    source: Theme.isDarkMode ? "icons/sun_white.svg" : "icons/moon.svg"
                    sourceSize.width: 30
                    sourceSize.height: 30
                }
            }
            ToolTip.visible: hovered
            ToolTip.text: Theme.isDarkMode ? "Switch to light mode" : "Switch to dark mode"
            onClicked: Theme.toggleTheme()
        }
    }
}
