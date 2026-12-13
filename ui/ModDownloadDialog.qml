import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

Dialog {
    id: modDialog
    title: ""
    modal: true
    dim: true
    anchors.centerIn: parent
    width: Math.min(640, parent.width - 40)
    height: Math.min(540, parent.height - 40)
    padding: 0
    closePolicy: (appController.modDownloader && appController.modDownloader.isBusy)
        ? Popup.NoAutoClose
        : (Popup.CloseOnEscape | Popup.CloseOnPressOutside)

    property int activeTab: 0

    FileDialog {
        id: archiveFileDialog
        title: "Select Car Mod Archive"
        nameFilters: ["Mod Archives (*.zip *.7z *.rar)", "All Files (*)"]
        onAccepted: {
            if (appController.modDownloader) {
                appController.modDownloader.installFromLocalArchive(selectedFile.toString(), appController.carsDir)
            }
        }
    }

    Connections {
        target: appController.modDownloader
        function onInstallCompleted(count, summary) {
            urlInput.text = ""
            modDialog.close()
        }
    }

    background: Rectangle {
        color: Theme.bgSurface
        border.color: Theme.borderDefault
        border.width: 1
        radius: Theme.radiusMd
        clip: true
    }

    contentItem: ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 1. Header
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 54
            color: Theme.bgCard

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.space20
                anchors.rightMargin: Theme.space16
                spacing: Theme.space12

                Text {
                    text: "Install Mods"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamilyDisplay
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                Item { Layout.fillWidth: true }

                // Segmented Source Tabs
                Rectangle {
                    implicitHeight: 32
                    implicitWidth: tabRow.implicitWidth + 6
                    radius: Theme.radiusPill
                    color: Theme.bgInput
                    border.color: Theme.borderDefault
                    border.width: 1

                    Row {
                        id: tabRow
                        anchors.centerIn: parent
                        spacing: 2

                        Repeater {
                            model: ["Direct / File", "GitHub", "Mod Sites"]
                            delegate: Rectangle {
                                required property string modelData
                                required property int index
                                readonly property bool selected: modDialog.activeTab === index
                                implicitWidth: tLbl.implicitWidth + 18
                                height: 26
                                radius: Theme.radiusPill
                                color: selected ? Theme.bgActive : (tMouse.containsMouse ? Theme.bgHover : "transparent")

                                Text {
                                    id: tLbl
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: selected ? Theme.textPrimary : Theme.textSecondary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.weight: selected ? Font.DemiBold : Font.Medium
                                }

                                MouseArea {
                                    id: tMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: modDialog.activeTab = index
                                }
                            }
                        }
                    }
                }

                Button {
                    width: 30
                    height: 30
                    padding: 0
                    enabled: !appController.modDownloader || !appController.modDownloader.isBusy
                    background: Rectangle {
                        color: parent.hovered ? Theme.bgHover : "transparent"
                        radius: Theme.radiusSm
                    }
                    contentItem: Item {
                        Canvas {
                            anchors.centerIn: parent
                            width: 10
                            height: 10
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = Theme.textSecondary
                                ctx.lineWidth = 1.6
                                ctx.lineCap = "round"
                                ctx.beginPath()
                                ctx.moveTo(2, 2); ctx.lineTo(8, 8)
                                ctx.moveTo(8, 2); ctx.lineTo(2, 8)
                                ctx.stroke()
                            }
                        }
                    }
                    onClicked: modDialog.close()
                }
            }
        }

        // 2. Body
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Tab 0: Direct URL & Local Archive
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.space20
                spacing: Theme.space16
                visible: modDialog.activeTab === 0

                // Direct URL Box
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: urlCol.implicitHeight + Theme.space24
                    radius: Theme.radiusMd
                    color: Theme.bgCard
                    border.color: Theme.borderDefault
                    border.width: 1

                    ColumnLayout {
                        id: urlCol
                        anchors.fill: parent
                        anchors.margins: Theme.space16
                        spacing: Theme.space8

                        Text {
                            text: "Download from URL"
                            color: Theme.textPrimary
                            font.family: Theme.fontFamilyDisplay
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "Paste a direct link to a .zip, .7z, or .rar car mod archive."
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: Theme.space4
                            spacing: Theme.space8

                            TextField {
                                id: urlInput
                                Layout.fillWidth: true
                                placeholderText: "https://example.com/car_mod.zip"
                                placeholderTextColor: Theme.textMuted
                                color: Theme.textPrimary
                                font.family: Theme.fontFamilyMono
                                font.pixelSize: 11
                                selectByMouse: true
                                enabled: !appController.modDownloader || !appController.modDownloader.isBusy
                                background: Rectangle {
                                    implicitHeight: 34
                                    radius: Theme.radiusSm
                                    color: Theme.bgInput
                                    border.color: urlInput.activeFocus ? Theme.borderFocus : Theme.borderDefault
                                    border.width: 1
                                }
                            }

                            Button {
                                implicitWidth: 130
                                implicitHeight: 34
                                padding: 0
                                enabled: urlInput.text.trim() !== "" && (!appController.modDownloader || !appController.modDownloader.isBusy)
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: parent.enabled ? (parent.down ? Theme.primaryPressed : (parent.hovered ? Theme.primaryHover : Theme.primary)) : Theme.bgHover
                                }
                                contentItem: Item {
                                    Text {
                                        anchors.centerIn: parent
                                        text: "Download & Install"
                                        color: parent.parent.enabled ? Theme.primaryText : Theme.textMuted
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                    }
                                }
                                onClicked: {
                                    if (appController.modDownloader) {
                                        appController.modDownloader.downloadAndInstallFromUrl(urlInput.text, appController.carsDir)
                                    }
                                }
                            }
                        }
                    }
                }

                // Local Archive Box
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: localCol.implicitHeight + Theme.space24
                    radius: Theme.radiusMd
                    color: Theme.bgCard
                    border.color: Theme.borderDefault
                    border.width: 1

                    RowLayout {
                        id: localCol
                        anchors.fill: parent
                        anchors.margins: Theme.space16
                        spacing: Theme.space12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Theme.space4

                            Text {
                                text: "Install from Local Archive"
                                color: Theme.textPrimary
                                font.family: Theme.fontFamilyDisplay
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }

                            Text {
                                Layout.fillWidth: true
                                text: "Extract a downloaded .zip, .7z, or .rar archive and copy car folders automatically."
                                color: Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }

                        Button {
                            implicitWidth: 124
                            implicitHeight: 34
                            padding: 0
                            enabled: !appController.modDownloader || !appController.modDownloader.isBusy
                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: parent.hovered ? Theme.bgHover : Theme.bgSurface
                                border.color: Theme.borderDefault
                                border.width: 1
                            }
                            contentItem: Item {
                                Text {
                                    anchors.centerIn: parent
                                    text: "Browse Archive..."
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                }
                            }
                            onClicked: archiveFileDialog.open()
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }

            // Tab 1: GitHub Mod Repos
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.space20
                spacing: Theme.space12
                visible: modDialog.activeTab === 1

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.space8

                    TextField {
                        id: repoInput
                        Layout.fillWidth: true
                        placeholderText: "GitHub owner/repo (e.g. owner/ac-car-mods)"
                        placeholderTextColor: Theme.textMuted
                        color: Theme.textPrimary
                        font.family: Theme.fontFamilyMono
                        font.pixelSize: 11
                        selectByMouse: true
                        background: Rectangle {
                            implicitHeight: 34
                            radius: Theme.radiusSm
                            color: Theme.bgInput
                            border.color: repoInput.activeFocus ? Theme.borderFocus : Theme.borderDefault
                            border.width: 1
                        }
                        onAccepted: {
                            if (appController.modDownloader && text.trim() !== "") {
                                appController.modDownloader.fetchGitHubReleases(text)
                            }
                        }
                    }

                    Button {
                        implicitWidth: 114
                        implicitHeight: 34
                        padding: 0
                        enabled: repoInput.text.trim() !== "" && (!appController.modDownloader || !appController.modDownloader.isFetchingFeed)
                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: parent.enabled ? (parent.down ? Theme.primaryPressed : (parent.hovered ? Theme.primaryHover : Theme.primary)) : Theme.bgHover
                        }
                        contentItem: Item {
                            Text {
                                anchors.centerIn: parent
                                text: (appController.modDownloader && appController.modDownloader.isFetchingFeed) ? "Fetching..." : "Fetch Releases"
                                color: parent.parent.enabled ? Theme.primaryText : Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                        }
                        onClicked: {
                            if (appController.modDownloader) {
                                appController.modDownloader.fetchGitHubReleases(repoInput.text)
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radiusSm
                    color: Theme.bgInput
                    border.color: Theme.borderDefault
                    border.width: 1
                    clip: true

                    ListView {
                        id: githubList
                        anchors.fill: parent
                        anchors.margins: Theme.space6
                        spacing: Theme.space6
                        model: appController.modDownloader ? appController.modDownloader.fetchedMods : []
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        delegate: Rectangle {
                            required property var modelData
                            width: githubList.width
                            height: 52
                            radius: Theme.radiusSm
                            color: Theme.bgCard
                            border.color: Theme.borderSubtle
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Theme.space12
                                anchors.rightMargin: Theme.space8
                                spacing: Theme.space8

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        color: Theme.textPrimary
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.releaseTitle + (modelData.sizeText ? (" · " + modelData.sizeText) : "")
                                        color: Theme.textMuted
                                        font.family: Theme.fontFamilyMono
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                    }
                                }

                                Button {
                                    implicitWidth: 74
                                    implicitHeight: 28
                                    padding: 0
                                    enabled: !appController.modDownloader || !appController.modDownloader.isBusy
                                    background: Rectangle {
                                        radius: Theme.radiusSm
                                        color: parent.enabled ? (parent.hovered ? Theme.primaryHover : Theme.primary) : Theme.bgHover
                                    }
                                    contentItem: Item {
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Install"
                                            color: parent.parent.enabled ? Theme.primaryText : Theme.textMuted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 11
                                            font.weight: Font.DemiBold
                                        }
                                    }
                                    onClicked: {
                                        if (appController.modDownloader) {
                                            appController.modDownloader.downloadAndInstallFromUrl(modelData.downloadUrl, appController.carsDir)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: githubList.count === 0
                        text: "Enter a GitHub repository to browse downloadable car mod releases."
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                    }
                }
            }

            // Tab 2: Community Mod Sources
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.space20
                spacing: Theme.space12
                visible: modDialog.activeTab === 2

                Text {
                    Layout.fillWidth: true
                    text: "Open a mod portal in your browser, download the archive, then install it via Direct / File."
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                ListView {
                    id: sourcesList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Theme.space8
                    clip: true
                    model: appController.modDownloader ? appController.modDownloader.communitySources : []
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                    delegate: Rectangle {
                        required property var modelData
                        width: sourcesList.width
                        height: 60
                        radius: Theme.radiusSm
                        color: Theme.bgCard
                        border.color: Theme.borderDefault
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.space16
                            anchors.rightMargin: Theme.space12
                            spacing: Theme.space12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.name
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamilyDisplay
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.description
                                    color: Theme.textSecondary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                }
                            }

                            Button {
                                implicitWidth: 76
                                implicitHeight: 30
                                padding: 0
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: parent.hovered ? Theme.bgHover : Theme.bgSurface
                                    border.color: Theme.borderDefault
                                    border.width: 1
                                }
                                contentItem: Item {
                                    Text {
                                        anchors.centerIn: parent
                                        text: "Open"
                                        color: Theme.textPrimary
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                    }
                                }
                                onClicked: {
                                    if (appController.modDownloader) {
                                        appController.modDownloader.openExternalSource(modelData.url)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // 3. Footer (Progress or Target Path)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            color: Theme.bgCard

            Rectangle {
                anchors.top: parent.top
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.space20
                anchors.rightMargin: Theme.space20
                spacing: Theme.space12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    visible: appController.modDownloader && appController.modDownloader.isBusy

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: appController.modDownloader ? appController.modDownloader.statusText : ""
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                        Text {
                            text: appController.modDownloader ? (Math.round(appController.modDownloader.progress * 100) + "%") : "0%"
                            color: Theme.textSecondary
                            font.family: Theme.fontFamilyMono
                            font.pixelSize: 11
                        }
                    }

                    ProgressBar {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 4
                        value: appController.modDownloader ? appController.modDownloader.progress : 0
                        background: Rectangle { color: Theme.bgInput; radius: 2 }
                        contentItem: Item {
                            Rectangle {
                                width: parent.width * (appController.modDownloader ? appController.modDownloader.progress : 0)
                                height: parent.height
                                radius: 2
                                color: Theme.primary
                            }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: !appController.modDownloader || !appController.modDownloader.isBusy
                    text: appController.carsDir !== "" ? ("Target: " + appController.carsDir) : "Select content/cars folder in top bar"
                    color: Theme.textMuted
                    font.family: Theme.fontFamilyMono
                    font.pixelSize: 10
                    elide: Text.ElideMiddle
                }

                Button {
                    implicitWidth: 84
                    implicitHeight: 32
                    padding: 0
                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: parent.hovered ? Theme.bgHover : Theme.bgSurface
                        border.color: Theme.borderDefault
                        border.width: 1
                    }
                    contentItem: Item {
                        Text {
                            anchors.centerIn: parent
                            text: (appController.modDownloader && appController.modDownloader.isBusy) ? "Cancel" : "Close"
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.Medium
                        }
                    }
                    onClicked: {
                        if (appController.modDownloader && appController.modDownloader.isBusy) {
                            appController.modDownloader.cancel()
                        } else {
                            modDialog.close()
                        }
                    }
                }
            }
        }
    }
}
