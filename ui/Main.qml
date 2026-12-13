import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow {
    id: root
    width: 1400
    height: 880
    minimumWidth: 1040
    minimumHeight: 660
    visible: true
    title: "AC Mod Organizer"
    color: Theme.bgApp

    Component.onCompleted: appController.updateWindowTitleBar(root, Theme.isDarkMode)

    Connections {
        target: Theme
        function onIsDarkModeChanged() {
            appController.updateWindowTitleBar(root, Theme.isDarkMode)
        }
    }

    Shortcut {
        sequence: "Ctrl+F"
        onActivated: filterBar.focusSearch()
    }

    Shortcut {
        sequence: "Ctrl+S"
        enabled: carModel.pendingCount > 0 && !appController.isScanning
        onActivated: appController.saveAllPending()
    }

    Shortcut {
        sequence: "F5"
        enabled: !appController.isScanning && appController.carsDir !== ""
        onActivated: appController.startScan()
    }

    FolderDialog {
        id: folderDialog
        title: "Select Assetto Corsa content/cars folder"
        currentFolder: appController.carsDir ? ("file:///" + appController.carsDir.replace(/\\/g, "/")) : ""
        onAccepted: {
            var selectedPath = selectedFolder.toString()
            if (selectedPath.startsWith("file:///")) {
                selectedPath = selectedPath.substring(8)
            }
            appController.carsDir = selectedPath
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 1. Top Command Deck
        TopBar {
            id: topBar
            Layout.fillWidth: true
            Layout.preferredHeight: 58
            onBrowseRequested: folderDialog.open()
            onScanRequested: appController.startScan()
            onSaveAllRequested: appController.saveAllPending()
            onApplyAllRequested: appController.applyAllSuggestions()
            onGetModsRequested: modDownloadDialog.open()
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.borderSubtle
        }

        // 2. Horizontal Filter & Search Ribbon
        NavigationRail {
            id: filterBar
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            visible: carModel.totalCount > 0 && !appController.isScanning
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.borderSubtle
            visible: filterBar.visible
        }

        // 3. Main Content Area
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Empty State
            ColumnLayout {
                anchors.centerIn: parent
                visible: carModel.totalCount === 0 && !appController.isScanning
                width: Math.min(420, parent.width - 48)
                spacing: Theme.space12

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: 56
                    height: 56
                    radius: Theme.radiusMd
                    color: Theme.bgCard
                    border.color: Theme.borderDefault
                    border.width: 1

                    Image {
                        anchors.centerIn: parent
                        width: 26
                        height: 26
                        source: Theme.isDarkMode ? "icons/car_white.svg" : "icons/car.svg"
                        sourceSize.width: 52
                        sourceSize.height: 52
                        opacity: 0.85
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "No cars loaded"
                    font.family: Theme.fontFamilyDisplay
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                    color: Theme.textPrimary
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    text: appController.carsDir !== ""
                        ? "Folder ready. Scan to inspect your Assetto Corsa car mods."
                        : "Select your Assetto Corsa content/cars folder to begin."
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    color: Theme.textSecondary
                    horizontalAlignment: Text.AlignHCenter
                    lineHeight: 1.4
                    wrapMode: Text.WordWrap
                }

                Button {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Theme.space4
                    implicitWidth: emptyBtnRow.implicitWidth + 32
                    implicitHeight: 38
                    padding: 0
                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: parent.down ? Theme.primaryPressed : (parent.hovered ? Theme.primaryHover : Theme.primary)
                    }
                    contentItem: Item {
                        Row {
                            id: emptyBtnRow
                            anchors.centerIn: parent
                            spacing: Theme.space8
                            Image {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14
                                height: 14
                                source: {
                                    if (appController.carsDir !== "") {
                                        return Theme.isDarkMode ? "icons/refresh_dark.svg" : "icons/refresh_white.svg"
                                    }
                                    return Theme.isDarkMode ? "icons/folder.svg" : "icons/folder_white.svg"
                                }
                                sourceSize.width: 28
                                sourceSize.height: 28
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: appController.carsDir !== "" ? "Scan Directory" : "Browse Folder"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: Theme.primaryText
                            }
                        }
                    }
                    onClicked: {
                        if (appController.carsDir !== "") {
                            appController.startScan()
                        } else {
                            folderDialog.open()
                        }
                    }
                }
            }

            // Scanning Overlay
            ColumnLayout {
                anchors.centerIn: parent
                visible: appController.isScanning
                width: Math.min(380, parent.width - 48)
                spacing: Theme.space12

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Scanning car mods"
                    font.family: Theme.fontFamilyDisplay
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                    color: Theme.textPrimary
                }

                ProgressBar {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: appController.scanProgressPercent

                    background: Rectangle {
                        implicitHeight: 6
                        radius: 3
                        color: Theme.bgInput
                        border.color: Theme.borderSubtle
                        border.width: 1
                    }
                    contentItem: Item {
                        Rectangle {
                            width: parent.width * (appController.scanProgressPercent / 100.0)
                            height: parent.height
                            radius: 3
                            color: Theme.primary
                        }
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    text: appController.scanStatusText
                    font.family: Theme.fontFamilyMono
                    font.pixelSize: 11
                    color: Theme.textSecondary
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideMiddle
                }

                Button {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Theme.space4
                    implicitWidth: 88
                    implicitHeight: 32
                    padding: 0
                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: parent.hovered ? Theme.bgHover : Theme.bgCard
                        border.color: Theme.borderDefault
                        border.width: 1
                    }
                    contentItem: Item {
                        Text {
                            anchors.centerIn: parent
                            text: "Cancel"
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.Medium
                        }
                    }
                    onClicked: appController.cancelScan()
                }
            }

            // Active Data Views
            Item {
                anchors.fill: parent
                visible: carModel.totalCount > 0 && !appController.isScanning

                CarTableView {
                    id: carTableView
                    anchors.fill: parent
                    visible: Theme.isTableView && carModel.filteredCount > 0
                }

                GridView {
                    id: carGrid
                    anchors.fill: parent
                    visible: !Theme.isTableView && carModel.filteredCount > 0
                    clip: true
                    leftMargin: Theme.space20
                    rightMargin: Theme.space20
                    topMargin: Theme.space16
                    bottomMargin: Theme.space16
                    boundsBehavior: Flickable.StopAtBounds

                    readonly property int minCardWidth: 330
                    readonly property int computedCols: Math.max(1, Math.floor((width - Theme.space20 * 2) / minCardWidth))
                    cellWidth: Math.floor((width - Theme.space20 * 2) / computedCols)
                    cellHeight: 348
                    cacheBuffer: 348 * 2

                    model: carModel

                    delegate: Item {
                        width: carGrid.cellWidth
                        height: carGrid.cellHeight

                        CarCard {
                            anchors.fill: parent
                            anchors.margins: Theme.space8
                        }
                    }

                    ScrollBar.vertical: ScrollBar {
                        active: true
                        policy: ScrollBar.AsNeeded
                    }
                }

                // Empty Filter Result
                ColumnLayout {
                    anchors.centerIn: parent
                    visible: carModel.filteredCount === 0
                    spacing: Theme.space8

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "No matching cars"
                        font.family: Theme.fontFamilyDisplay
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                        color: Theme.textPrimary
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "No mods match the current search or status filter."
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        color: Theme.textSecondary
                    }

                    Button {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: Theme.space6
                        implicitWidth: 112
                        implicitHeight: 32
                        padding: 0
                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: parent.hovered ? Theme.bgHover : Theme.bgCard
                            border.color: Theme.borderDefault
                            border.width: 1
                        }
                        contentItem: Item {
                            Text {
                                anchors.centerIn: parent
                                text: "Reset filters"
                                color: Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                        }
                        onClicked: {
                            appController.filterMode = 0
                            appController.searchText = ""
                        }
                    }
                }
            }
        }

        // 4. Bottom Status & Pagination Bar
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            color: Theme.bgSurface

            Rectangle {
                anchors.top: parent.top
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // Left: Version & Update Check
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: Theme.space20
                anchors.verticalCenter: parent.verticalCenter
                height: 28
                implicitWidth: versionRow.implicitWidth + 16
                radius: Theme.radiusPill
                color: versionMouse.containsMouse ? Theme.bgHover : Theme.bgInput
                border.color: (appController.updateManager && appController.updateManager.updateAvailable) ? Theme.infoBorder : Theme.borderSubtle
                border.width: 1

                Row {
                    id: versionRow
                    anchors.centerIn: parent
                    spacing: Theme.space8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: appController.appVersion
                        color: Theme.textMuted
                        font.family: Theme.fontFamilyMono
                        font.pixelSize: 11
                    }

                    Text {
                        readonly property bool hasUpdate: appController.updateManager && appController.updateManager.updateAvailable
                        anchors.verticalCenter: parent.verticalCenter
                        text: hasUpdate ? "Update available" : "Check updates"
                        color: hasUpdate ? Theme.info : Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: hasUpdate ? Font.DemiBold : Font.Normal
                    }
                }

                MouseArea {
                    id: versionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (appController.updateManager && appController.updateManager.updateAvailable) {
                            updateNotificationDialog.open()
                        } else {
                            appController.checkForUpdates(false)
                        }
                    }
                }
            }

            // Center: Pixel-exact Centered Pagination
            Row {
                anchors.centerIn: parent
                spacing: Theme.space4
                visible: carModel.totalCount > 0 && carModel.filteredCount > 0 && !appController.isScanning

                // Previous Arrow (Canvas vector)
                Button {
                    width: 30
                    height: 30
                    padding: 0
                    enabled: carModel.currentPage > 1
                    anchors.verticalCenter: parent.verticalCenter
                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: parent.hovered && parent.enabled ? Theme.bgHover : "transparent"
                    }
                    contentItem: Item {
                        Canvas {
                            anchors.centerIn: parent
                            width: 10
                            height: 10
                            readonly property color strokeCol: parent.parent.enabled ? Theme.textPrimary : Theme.textDisabled
                            onStrokeColChanged: requestPaint()
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = strokeCol
                                ctx.lineWidth = 1.6
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"
                                ctx.beginPath()
                                ctx.moveTo(6.5, 2)
                                ctx.lineTo(3.5, 5)
                                ctx.lineTo(6.5, 8)
                                ctx.stroke()
                            }
                        }
                    }
                    onClicked: {
                        carModel.prevPage()
                        carGrid.positionViewAtIndex(0, GridView.Beginning)
                        carTableView.scrollToTop()
                    }
                }

                Repeater {
                    model: {
                        var pages = []
                        var tp = carModel.totalPages
                        var cp = carModel.currentPage
                        if (tp <= 7) {
                            for (var i = 1; i <= tp; i++) pages.push(i)
                        } else {
                            pages.push(1)
                            if (cp > 3) pages.push(-1)
                            var start = Math.max(2, cp - 1)
                            var end = Math.min(tp - 1, cp + 1)
                            if (cp <= 3) { start = 2; end = 4 }
                            if (cp >= tp - 2) { start = tp - 3; end = tp - 1 }
                            for (var j = start; j <= end; j++) pages.push(j)
                            if (cp < tp - 2) pages.push(-2)
                            pages.push(tp)
                        }
                        return pages
                    }

                    delegate: Item {
                        width: 30
                        height: 30
                        anchors.verticalCenter: parent.verticalCenter
                        readonly property int pageNum: modelData

                        Text {
                            anchors.centerIn: parent
                            visible: pageNum < 0
                            text: "…"
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }

                        Button {
                            anchors.fill: parent
                            visible: pageNum > 0
                            padding: 0
                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: {
                                    if (pageNum === carModel.currentPage) return Theme.primary
                                    if (parent.hovered) return Theme.bgHover
                                    return "transparent"
                                }
                            }
                            contentItem: Item {
                                Text {
                                    anchors.centerIn: parent
                                    text: pageNum > 0 ? String(pageNum) : ""
                                    color: pageNum === carModel.currentPage ? Theme.primaryText : Theme.textSecondary
                                    font.family: Theme.fontFamilyMono
                                    font.pixelSize: 11
                                    font.weight: pageNum === carModel.currentPage ? Font.Bold : Font.Medium
                                }
                            }
                            onClicked: {
                                carModel.goToPage(pageNum)
                                carGrid.positionViewAtIndex(0, GridView.Beginning)
                                carTableView.scrollToTop()
                            }
                        }
                    }
                }

                // Next Arrow (Canvas vector)
                Button {
                    width: 30
                    height: 30
                    padding: 0
                    enabled: carModel.currentPage < carModel.totalPages
                    anchors.verticalCenter: parent.verticalCenter
                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: parent.hovered && parent.enabled ? Theme.bgHover : "transparent"
                    }
                    contentItem: Item {
                        Canvas {
                            anchors.centerIn: parent
                            width: 10
                            height: 10
                            readonly property color strokeCol: parent.parent.enabled ? Theme.textPrimary : Theme.textDisabled
                            onStrokeColChanged: requestPaint()
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = strokeCol
                                ctx.lineWidth = 1.6
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"
                                ctx.beginPath()
                                ctx.moveTo(3.5, 2)
                                ctx.lineTo(6.5, 5)
                                ctx.lineTo(3.5, 8)
                                ctx.stroke()
                            }
                        }
                    }
                    onClicked: {
                        carModel.nextPage()
                        carGrid.positionViewAtIndex(0, GridView.Beginning)
                        carTableView.scrollToTop()
                    }
                }
            }

            // Right: Item range count
            Text {
                anchors.right: parent.right
                anchors.rightMargin: Theme.space20
                anchors.verticalCenter: parent.verticalCenter
                visible: carModel.totalCount > 0 && carModel.filteredCount > 0 && !appController.isScanning
                text: {
                    var start = (carModel.currentPage - 1) * carModel.pageSize + 1
                    var end = Math.min(carModel.currentPage * carModel.pageSize, carModel.filteredCount)
                    return start + "–" + end + " of " + carModel.filteredCount + " cars"
                }
                color: Theme.textSecondary
                font.family: Theme.fontFamilyMono
                font.pixelSize: 11
            }
        }
    }

    // Toast Notification
    Rectangle {
        id: toast
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: Theme.space24 + 36
        implicitWidth: toastRow.implicitWidth + Theme.space24
        width: Math.min(parent.width - 40, implicitWidth)
        height: 36
        radius: Theme.radiusPill
        visible: false
        opacity: 0
        z: 9999

        property string toastType: "info"

        color: Theme.bgSurface
        border.color: {
            if (toastType === "success") return Theme.successBorder
            if (toastType === "error") return Theme.dangerBorder
            if (toastType === "warning") return Theme.warningBorder
            return Theme.borderDefault
        }
        border.width: 1

        Row {
            id: toastRow
            anchors.centerIn: parent
            spacing: Theme.space8

            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                height: 14
                source: {
                    if (toast.toastType === "success") return Theme.isDarkMode ? "icons/check_white.svg" : "icons/check.svg"
                    if (toast.toastType === "error") return Theme.isDarkMode ? "icons/close_white.svg" : "icons/close.svg"
                    if (toast.toastType === "warning") return Theme.isDarkMode ? "icons/alert_white.svg" : "icons/alert.svg"
                    return Theme.isDarkMode ? "icons/shield_white.svg" : "icons/shield.svg"
                }
                sourceSize.width: 28
                sourceSize.height: 28
            }

            Text {
                id: toastText
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Theme.textPrimary
            }
        }

        SequentialAnimation {
            id: toastAnim
            NumberAnimation { target: toast; property: "opacity"; to: 1.0; duration: 150 }
            PauseAnimation { duration: 2800 }
            NumberAnimation { target: toast; property: "opacity"; to: 0.0; duration: 200 }
            ScriptAction { script: toast.visible = false }
        }

        function show(type, message) {
            toastType = type
            toastText.text = message
            toast.visible = true
            toastAnim.restart()
        }
    }

    UpdateNotificationDialog {
        id: updateNotificationDialog
    }

    ModDownloadDialog {
        id: modDownloadDialog
    }

    Connections {
        target: appController
        function onShowToast(type, title, message) {
            toast.show(type, title + ": " + message)
        }
    }

    Connections {
        target: appController.updateManager
        function onUpdateCheckCompleted(hasUpdate, version) {
            if (hasUpdate) {
                updateNotificationDialog.open()
            }
        }
    }
}
