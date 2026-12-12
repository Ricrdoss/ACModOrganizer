import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    color: Theme.bgApp

    function scrollToTop() {
        tableView.positionViewAtIndex(0, ListView.Beginning)
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Table Header
        Rectangle {
            Layout.fillWidth: true
            height: 38
            color: Theme.bgSurface
            z: 10

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.space20
                anchors.rightMargin: Theme.space20
                spacing: Theme.space12

                Text {
                    Layout.preferredWidth: 108
                    text: "Status"
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.preferredWidth: 56
                    text: "Preview"
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    text: "Car"
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.preferredWidth: 180
                    text: "Folder"
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.preferredWidth: 156
                    text: "Brand"
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.preferredWidth: 132
                    text: "Country"
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.preferredWidth: 110
                    text: "Action"
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignRight
                }
            }
        }

        // Virtualized Table Rows
        ListView {
            id: tableView
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: carModel
            clip: true
            reuseItems: true
            boundsBehavior: Flickable.StopAtBounds
            cacheBuffer: 50 * 10

            ScrollBar.vertical: ScrollBar {
                active: true
                policy: ScrollBar.AsNeeded
            }

            delegate: Rectangle {
                id: rowRect
                width: tableView.width
                height: 50
                color: rowHover.hovered ? Theme.bgCardHover : (index % 2 === 0 ? Theme.bgCard : Theme.bgApp)

                HoverHandler { id: rowHover }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: Theme.borderSubtle
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.space20
                    anchors.rightMargin: Theme.space20
                    spacing: Theme.space12

                    // Status Pill
                    Rectangle {
                        Layout.preferredWidth: 108
                        Layout.preferredHeight: 24
                        Layout.alignment: Qt.AlignVCenter
                        radius: Theme.radiusPill
                        color: {
                            if (model.isPendingSave) return Theme.infoSurface
                            if (model.hasSuggestion) return Theme.warningSurface
                            if (model.isBrandMissing || model.editedBrand === "Brand Not Found") return Theme.dangerSurface
                            return Theme.successSurface
                        }
                        border.color: {
                            if (model.isPendingSave) return Theme.infoBorder
                            if (model.hasSuggestion) return Theme.warningBorder
                            if (model.isBrandMissing || model.editedBrand === "Brand Not Found") return Theme.dangerBorder
                            return Theme.successBorder
                        }
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: model.statusString
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                            color: {
                                if (model.isPendingSave) return Theme.info
                                if (model.hasSuggestion) return Theme.warning
                                if (model.isBrandMissing || model.editedBrand === "Brand Not Found") return Theme.danger
                                return Theme.success
                            }
                        }
                    }

                    // Thumbnail Preview
                    Rectangle {
                        Layout.preferredWidth: 56
                        Layout.preferredHeight: 32
                        Layout.alignment: Qt.AlignVCenter
                        radius: Theme.radiusXs
                        color: Theme.bgInput
                        border.color: Theme.borderSubtle
                        border.width: 1
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: model.previewUrl ? model.previewUrl : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            sourceSize.width: 112
                            sourceSize.height: 64
                        }
                    }

                    // Car Name
                    Text {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        text: model.name || model.folderName
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    // Folder Name
                    Text {
                        Layout.preferredWidth: 180
                        Layout.alignment: Qt.AlignVCenter
                        text: model.folderName
                        color: Theme.textMuted
                        font.family: Theme.fontFamilyMono
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }

                    // Inline Brand Box
                    Rectangle {
                        Layout.preferredWidth: 156
                        Layout.preferredHeight: 32
                        Layout.alignment: Qt.AlignVCenter
                        radius: Theme.radiusSm
                        color: Theme.bgInput
                        border.color: tableBrandInput.activeFocus ? Theme.borderFocus : Theme.borderDefault
                        border.width: 1
                        clip: true

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.space8
                            anchors.rightMargin: Theme.space8
                            spacing: Theme.space6

                            Image {
                                Layout.preferredWidth: 16
                                Layout.preferredHeight: 16
                                Layout.alignment: Qt.AlignVCenter
                                source: (model.badgeUrl && model.badgeUrl != "") ? model.badgeUrl : (appController.getBadgeForBrand(tableBrandInput.text) || "")
                                sourceSize.width: 32
                                sourceSize.height: 32
                                fillMode: Image.PreserveAspectFit
                                visible: source != "" && source != undefined
                                asynchronous: true
                                cache: true
                            }

                            TextInput {
                                id: tableBrandInput
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                text: model.editedBrand !== "" ? model.editedBrand : model.brand
                                color: text === "Brand Not Found" ? Theme.dangerText : Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                verticalAlignment: Text.AlignVCenter
                                selectByMouse: true
                                clip: true
                                onEditingFinished: {
                                    if (text !== model.brand) {
                                        carModel.setEditedBrand(index, text)
                                        var autoCountry = appController.getCountryForBrand(text)
                                        if (autoCountry && autoCountry !== "") {
                                            tableCountryInput.text = autoCountry
                                            carModel.setEditedCountry(index, autoCountry)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Inline Country Box
                    Rectangle {
                        Layout.preferredWidth: 132
                        Layout.preferredHeight: 32
                        Layout.alignment: Qt.AlignVCenter
                        radius: Theme.radiusSm
                        color: Theme.bgInput
                        border.color: tableCountryInput.activeFocus ? Theme.borderFocus : Theme.borderDefault
                        border.width: 1

                        TextInput {
                            id: tableCountryInput
                            anchors.fill: parent
                            anchors.leftMargin: Theme.space8
                            anchors.rightMargin: Theme.space8
                            text: model.editedCountry !== "" ? model.editedCountry : model.country
                            color: text === "Unknown" ? Theme.dangerText : Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            verticalAlignment: Text.AlignVCenter
                            selectByMouse: true
                            clip: true
                            onEditingFinished: {
                                if (text !== model.country) {
                                    carModel.setEditedCountry(index, text)
                                }
                            }
                        }
                    }

                    // Row Actions (Save / Apply + Open Folder)
                    Row {
                        Layout.preferredWidth: 110
                        Layout.alignment: Qt.AlignVCenter
                        spacing: Theme.space6
                        layoutDirection: Qt.RightToLeft

                        Rectangle {
                            width: 30
                            height: 30
                            radius: Theme.radiusSm
                            anchors.verticalCenter: parent.verticalCenter
                            color: rowOpenHover.containsMouse ? Theme.bgHover : Theme.bgInput
                            border.color: Theme.borderDefault
                            border.width: 1

                            Image {
                                anchors.centerIn: parent
                                width: 13
                                height: 13
                                source: Theme.isDarkMode ? "icons/open_white.svg" : "icons/open.svg"
                                sourceSize.width: 26
                                sourceSize.height: 26
                            }

                            MouseArea {
                                id: rowOpenHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: carModel.openFolder(index)
                                ToolTip.visible: containsMouse
                                ToolTip.text: "Open folder"
                            }
                        }

                        Button {
                            implicitWidth: 72
                            implicitHeight: 30
                            padding: 0
                            anchors.verticalCenter: parent.verticalCenter
                            visible: model.isPendingSave
                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: parent.down ? Theme.primaryPressed : (parent.hovered ? Theme.primaryHover : Theme.primary)
                            }
                            contentItem: Item {
                                Text {
                                    anchors.centerIn: parent
                                    text: "Save"
                                    color: Theme.primaryText
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                            }
                            onClicked: carModel.saveCar(index)
                        }

                        Button {
                            implicitWidth: 72
                            implicitHeight: 30
                            padding: 0
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !model.isPendingSave && model.hasSuggestion
                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: parent.hovered ? Theme.bgHover : Theme.warningSurface
                                border.color: Theme.warningBorder
                                border.width: 1
                            }
                            contentItem: Item {
                                Text {
                                    anchors.centerIn: parent
                                    text: "Apply"
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                            }
                            onClicked: carModel.applySuggestion(index)
                        }
                    }
                }
            }
        }
    }
}
