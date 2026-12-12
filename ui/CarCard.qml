import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: card
    radius: Theme.radiusLg
    color: Theme.bgCard
    border.color: {
        if (cardHover.hovered) return Theme.borderHover
        if (model.isPendingSave) return Theme.textPrimary
        return Theme.borderDefault
    }
    border.width: 1

    HoverHandler { id: cardHover }

    property var brandListModel: appController.knownBrands
    property var countryListModel: appController.knownCountries

    function filterList(query, list) {
        if (!query || query.trim() === "") return list
        var q = query.toLowerCase().trim()
        var startsWith = []
        var contains = []
        for (var i = 0; i < list.length; ++i) {
            var item = list[i]
            var itemLower = item.toLowerCase()
            if (itemLower.indexOf(q) === 0) startsWith.push(item)
            else if (itemLower.indexOf(q) > 0) contains.push(item)
        }
        return startsWith.concat(contains)
    }

    function selectBrand(b) {
        brandField.text = b
        carModel.setEditedBrand(index, b)
        brandPopup.close()

        var autoCountry = appController.getCountryForBrand(b)
        if (autoCountry && autoCountry !== "") {
            countryField.text = autoCountry
            carModel.setEditedCountry(index, autoCountry)
        }
    }

    function selectCountry(c) {
        countryField.text = c
        carModel.setEditedCountry(index, c)
        countryPopup.close()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.space8
        spacing: Theme.space12

        // 1. Inset Rounded Media Frame with Overlay Metadata
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 158
            radius: Theme.radiusMd
            color: Theme.bgApp
            clip: true

            Image {
                id: thumbnail
                anchors.fill: parent
                source: model.previewUrl ? model.previewUrl : ""
                asynchronous: true
                cache: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 440
                sourceSize.height: 248
                visible: model.previewUrl != "" && status !== Image.Error && status !== Image.Null
            }

            // Fallback Placeholder
            Column {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -14
                spacing: Theme.space6
                visible: !thumbnail.visible

                Image {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 28
                    height: 28
                    source: Theme.isDarkMode ? "icons/car_white.svg" : "icons/car.svg"
                    sourceSize.width: 56
                    sourceSize.height: 56
                    opacity: 0.25
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: thumbnail.status === Image.Loading ? "Loading..." : "No preview"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    color: Theme.textMuted
                }
            }

            // Bottom Gradient Scrim
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 82
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#0009090B" }
                    GradientStop { position: 0.5; color: "#B509090B" }
                    GradientStop { position: 1.0; color: "#F209090B" }
                }
            }

            // Top-Left Monochrome Status Pill
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: Theme.space8
                implicitWidth: statusLbl.implicitWidth + 16
                height: 22
                radius: Theme.radiusPill
                color: Theme.bgSurface
                border.color: Theme.borderDefault
                border.width: 1
                opacity: 0.94

                Text {
                    id: statusLbl
                    anchors.centerIn: parent
                    text: model.statusString
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                }
            }

            // Top-Right Quick Actions (Copy Folder + Open Folder)
            Row {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Theme.space8
                spacing: Theme.space4

                Rectangle {
                    width: 28
                    height: 28
                    radius: Theme.radiusSm
                    color: copyHover.containsMouse ? Theme.bgHover : Theme.bgSurface
                    border.color: Theme.borderDefault
                    border.width: 1
                    opacity: copyHover.containsMouse ? 1.0 : 0.92

                    Image {
                        anchors.centerIn: parent
                        width: 12
                        height: 12
                        source: Theme.isDarkMode ? "icons/copy_white.svg" : "icons/copy.svg"
                        sourceSize.width: 24
                        sourceSize.height: 24
                    }

                    MouseArea {
                        id: copyHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        ToolTip.visible: containsMouse
                        ToolTip.text: "Copy folder name"
                        onClicked: appController.copyToClipboard(model.folderName)
                    }
                }

                Rectangle {
                    width: 28
                    height: 28
                    radius: Theme.radiusSm
                    color: openHover.containsMouse ? Theme.bgHover : Theme.bgSurface
                    border.color: Theme.borderDefault
                    border.width: 1
                    opacity: openHover.containsMouse ? 1.0 : 0.92

                    Image {
                        anchors.centerIn: parent
                        width: 12
                        height: 12
                        source: Theme.isDarkMode ? "icons/open_white.svg" : "icons/open.svg"
                        sourceSize.width: 24
                        sourceSize.height: 24
                    }

                    MouseArea {
                        id: openHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        ToolTip.visible: containsMouse
                        ToolTip.text: "Open folder"
                        onClicked: carModel.openFolder(index)
                    }
                }
            }

            // Bottom Scrim: Title, Year & Folder ID
            ColumnLayout {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: Theme.space12
                anchors.rightMargin: Theme.space12
                anchors.bottomMargin: Theme.space8
                spacing: 2

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.space6

                    Text {
                        Layout.fillWidth: true
                        text: model.name || model.folderName
                        color: "#F4F4F5"
                        font.family: Theme.fontFamilyDisplay
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        visible: model.year > 0
                        implicitWidth: yrText.implicitWidth + 10
                        height: 18
                        radius: Theme.radiusXs
                        color: "#26FFFFFF"

                        Text {
                            id: yrText
                            anchors.centerIn: parent
                            text: String(model.year)
                            color: "#F4F4F5"
                            font.family: Theme.fontFamilyMono
                            font.pixelSize: 10
                            font.weight: Font.Medium
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: model.folderName
                    color: "#A1A1AA"
                    font.pixelSize: 11
                    font.family: Theme.fontFamilyMono
                    elide: Text.ElideRight
                }
            }
        }

        // 2. Clean Action & Metadata Deck
        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Theme.space4
            Layout.rightMargin: Theme.space4
            Layout.bottomMargin: Theme.space4
            spacing: Theme.space8

            // Auto-Detection Suggestion Pill
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                radius: Theme.radiusSm
                visible: model.hasSuggestion
                color: Theme.bgInput
                border.color: Theme.borderDefault
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.space8
                    anchors.rightMargin: Theme.space4
                    spacing: Theme.space6

                    Image {
                        Layout.alignment: Qt.AlignVCenter
                        width: 12
                        height: 12
                        source: Theme.isDarkMode ? "icons/zap_white.svg" : "icons/zap.svg"
                        sourceSize.width: 24
                        sourceSize.height: 24
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        text: model.suggestedBrand + (model.suggestedCountry ? " · " + model.suggestedCountry : "")
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }

                    Button {
                        Layout.alignment: Qt.AlignVCenter
                        implicitHeight: 22
                        implicitWidth: 52
                        padding: 0
                        background: Rectangle {
                            radius: Theme.radiusXs
                            color: parent.hovered ? Theme.primaryHover : Theme.primary
                        }
                        contentItem: Item {
                            Text {
                                anchors.centerIn: parent
                                text: "Apply"
                                color: Theme.primaryText
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                        }
                        onClicked: carModel.applySuggestion(index)
                    }
                }
            }

            // Brand & Country Inputs
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.space8
                rowSpacing: Theme.space4

                // Brand
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Brand"
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Medium
                    }

                    TextField {
                        id: brandField
                        Layout.fillWidth: true
                        text: model.editedBrand !== "" ? model.editedBrand : (model.brand !== "" ? model.brand : "Brand Not Found")
                        color: (brandField.text === "Brand Not Found" || brandField.text === "Unknown") ? Theme.dangerText : Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: (brandField.text === "Brand Not Found") ? Font.Medium : Font.Normal
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: brandBadgeImg.visible ? 28 : Theme.space8
                        rightPadding: 26
                        selectByMouse: true
                        placeholderText: "Brand"
                        placeholderTextColor: Theme.textMuted

                        background: Rectangle {
                            implicitHeight: 32
                            radius: Theme.radiusSm
                            color: Theme.bgInput
                            border.color: brandField.activeFocus ? Theme.borderFocus : Theme.borderDefault
                            border.width: 1

                            Image {
                                id: brandBadgeImg
                                anchors.left: parent.left
                                anchors.leftMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                width: 16
                                height: 16
                                sourceSize.width: 32
                                sourceSize.height: 32
                                source: (model.badgeUrl && model.badgeUrl != "") ? model.badgeUrl : (appController.getBadgeForBrand(brandField.text) || "")
                                fillMode: Image.PreserveAspectFit
                                visible: source != "" && source != undefined
                                asynchronous: true
                                cache: true
                            }
                        }

                        onTextEdited: {
                            card.brandListModel = card.filterList(text, appController.knownBrands)
                            if (!brandPopup.opened && card.brandListModel.length > 0) {
                                brandPopup.open()
                            }
                            carModel.setEditedBrand(index, text)
                            var autoCountry = appController.getCountryForBrand(text)
                            if (autoCountry && autoCountry !== "") {
                                countryField.text = autoCountry
                                carModel.setEditedCountry(index, autoCountry)
                            }
                        }

                        Rectangle {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.margins: 4
                            width: 22
                            radius: Theme.radiusXs
                            color: brandArrowArea.containsMouse ? Theme.bgHover : "transparent"

                            Canvas {
                                anchors.centerIn: parent
                                width: 10
                                height: 10
                                readonly property color strokeCol: Theme.textSecondary
                                onStrokeColChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = strokeCol
                                    ctx.lineWidth = 1.5
                                    ctx.lineCap = "round"
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    ctx.moveTo(2, 3.5)
                                    ctx.lineTo(5, 6.5)
                                    ctx.lineTo(8, 3.5)
                                    ctx.stroke()
                                }
                            }

                            MouseArea {
                                id: brandArrowArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    card.brandListModel = appController.knownBrands
                                    if (brandPopup.opened) brandPopup.close()
                                    else brandPopup.open()
                                }
                            }
                        }

                        Popup {
                            id: brandPopup
                            y: brandField.height + 4
                            width: Math.max(brandField.width, 200)
                            height: Math.min(220, brandListView.contentHeight + 8)
                            padding: 4
                            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
                            background: Rectangle {
                                color: Theme.bgSurface
                                border.color: Theme.borderDefault
                                border.width: 1
                                radius: Theme.radiusSm
                            }

                            ListView {
                                id: brandListView
                                anchors.fill: parent
                                clip: true
                                model: card.brandListModel
                                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                delegate: ItemDelegate {
                                    width: brandListView.width
                                    height: 28
                                    padding: 0
                                    background: Rectangle {
                                        color: parent.hovered ? Theme.bgHover : "transparent"
                                        radius: Theme.radiusXs
                                    }
                                    contentItem: RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Theme.space8
                                        anchors.rightMargin: Theme.space8
                                        spacing: Theme.space6

                                        Image {
                                            Layout.preferredWidth: 16
                                            Layout.preferredHeight: 16
                                            Layout.alignment: Qt.AlignVCenter
                                            source: appController.getBadgeForBrand(modelData) || ""
                                            sourceSize.width: 32
                                            sourceSize.height: 32
                                            fillMode: Image.PreserveAspectFit
                                            visible: source != "" && source != undefined
                                            asynchronous: true
                                            cache: true
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignVCenter
                                            text: modelData
                                            color: Theme.textPrimary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 12
                                            elide: Text.ElideRight
                                        }
                                    }
                                    onClicked: card.selectBrand(modelData)
                                }
                            }
                        }
                    }
                }

                // Country
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Country"
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Medium
                    }

                    TextField {
                        id: countryField
                        Layout.fillWidth: true
                        text: model.editedCountry !== "" ? model.editedCountry : model.country
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: Theme.space8
                        rightPadding: 26
                        selectByMouse: true
                        placeholderText: "Country"
                        placeholderTextColor: Theme.textMuted

                        background: Rectangle {
                            implicitHeight: 32
                            radius: Theme.radiusSm
                            color: Theme.bgInput
                            border.color: countryField.activeFocus ? Theme.borderFocus : Theme.borderDefault
                            border.width: 1
                        }

                        onTextEdited: {
                            card.countryListModel = card.filterList(text, appController.knownCountries)
                            if (!countryPopup.opened && card.countryListModel.length > 0) {
                                countryPopup.open()
                            }
                            carModel.setEditedCountry(index, text)
                        }

                        Rectangle {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.margins: 4
                            width: 22
                            radius: Theme.radiusXs
                            color: countryArrowArea.containsMouse ? Theme.bgHover : "transparent"

                            Canvas {
                                anchors.centerIn: parent
                                width: 10
                                height: 10
                                readonly property color strokeCol: Theme.textSecondary
                                onStrokeColChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = strokeCol
                                    ctx.lineWidth = 1.5
                                    ctx.lineCap = "round"
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    ctx.moveTo(2, 3.5)
                                    ctx.lineTo(5, 6.5)
                                    ctx.lineTo(8, 3.5)
                                    ctx.stroke()
                                }
                            }

                            MouseArea {
                                id: countryArrowArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    card.countryListModel = appController.knownCountries
                                    if (countryPopup.opened) countryPopup.close()
                                    else countryPopup.open()
                                }
                            }
                        }

                        Popup {
                            id: countryPopup
                            y: countryField.height + 4
                            width: Math.max(countryField.width, 200)
                            height: Math.min(220, countryListView.contentHeight + 8)
                            padding: 4
                            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
                            background: Rectangle {
                                color: Theme.bgSurface
                                border.color: Theme.borderDefault
                                border.width: 1
                                radius: Theme.radiusSm
                            }

                            ListView {
                                id: countryListView
                                anchors.fill: parent
                                clip: true
                                model: card.countryListModel
                                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                delegate: ItemDelegate {
                                    width: countryListView.width
                                    height: 28
                                    padding: 0
                                    background: Rectangle {
                                        color: parent.hovered ? Theme.bgHover : "transparent"
                                        radius: Theme.radiusXs
                                    }
                                    contentItem: Text {
                                        text: modelData
                                        color: Theme.textPrimary
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: Theme.space8
                                    }
                                    onClicked: card.selectCountry(modelData)
                                }
                            }
                        }
                    }
                }
            }

            // Footer: Author + Centered Save Button
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.space8

                Text {
                    Layout.fillWidth: true
                    text: model.author !== "" ? model.author : ""
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }

                Button {
                    id: saveBtn
                    enabled: model.isPendingSave
                    padding: 0
                    background: Rectangle {
                        implicitWidth: 80
                        implicitHeight: 28
                        radius: Theme.radiusSm
                        color: {
                            if (!saveBtn.enabled) return Theme.bgInput
                            if (saveBtn.down) return Theme.primaryPressed
                            return saveBtn.hovered ? Theme.primaryHover : Theme.primary
                        }
                        border.color: saveBtn.enabled ? "transparent" : Theme.borderSubtle
                        border.width: 1
                    }
                    contentItem: Item {
                        Row {
                            anchors.centerIn: parent
                            spacing: Theme.space4

                            Image {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 12
                                height: 12
                                source: {
                                    if (model.isPendingSave) return Theme.isDarkMode ? "icons/save_dark.svg" : "icons/save_white.svg"
                                    if (model.isSaved) return Theme.isDarkMode ? "icons/check_white.svg" : "icons/check.svg"
                                    return ""
                                }
                                sourceSize.width: 24
                                sourceSize.height: 24
                                visible: saveBtn.enabled || model.isSaved
                                opacity: saveBtn.enabled ? 1.0 : 0.55
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: model.isPendingSave ? "Save" : (model.isSaved ? "Saved" : "Save")
                                color: saveBtn.enabled ? Theme.primaryText : Theme.textDisabled
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                        }
                    }
                    onClicked: carModel.saveCar(index)
                }
            }
        }
    }
}
