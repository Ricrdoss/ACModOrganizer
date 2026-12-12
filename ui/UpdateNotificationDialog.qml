import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: updateNotificationDialog
    title: ""
    modal: true
    dim: true
    anchors.centerIn: parent
    width: Math.min(540, parent.width - 40)
    height: Math.min(460, parent.height - 40)
    padding: 0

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
            Layout.preferredHeight: 56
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
                    text: "Update available"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamilyDisplay
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    height: 22
                    radius: Theme.radiusPill
                    color: Theme.infoSurface
                    border.color: Theme.infoBorder
                    border.width: 1
                    implicitWidth: newVerLabel.implicitWidth + 14

                    Text {
                        id: newVerLabel
                        anchors.centerIn: parent
                        text: appController.updateManager ? appController.updateManager.latestVersion : ""
                        color: Theme.info
                        font.family: Theme.fontFamilyMono
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                }

                Item { Layout.fillWidth: true }

                Button {
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 30
                    padding: 0
                    enabled: !appController.updateManager || !appController.updateManager.isDownloading
                    background: Rectangle {
                        color: parent.hovered ? Theme.bgHover : "transparent"
                        radius: Theme.radiusSm
                    }
                    contentItem: Text {
                        text: "✕"
                        color: Theme.textSecondary
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: updateNotificationDialog.close()
                }
            }
        }

        // 2. Release Notes
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: Theme.space20
            spacing: Theme.space12

            Text {
                text: appController.updateManager ? appController.updateManager.releaseTitle : ""
                color: Theme.textPrimary
                font.family: Theme.fontFamilyDisplay
                font.pixelSize: 14
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                visible: text !== ""
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Theme.radiusSm
                color: Theme.bgInput
                border.color: Theme.borderDefault
                border.width: 1
                clip: true

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: Theme.space12
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                    TextArea {
                        width: parent.width
                        readOnly: true
                        selectByMouse: true
                        text: appController.updateManager ? appController.updateManager.releaseNotes : ""
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        wrapMode: Text.Wrap
                        background: null
                    }
                }
            }

            // Download Progress
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.space6
                visible: appController.updateManager && appController.updateManager.isDownloading

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: appController.updateManager ? appController.updateManager.downloadStatusText : ""
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                    Text {
                        text: appController.updateManager ? (Math.round(appController.updateManager.downloadProgress * 100) + "%") : "0%"
                        color: Theme.textPrimary
                        font.family: Theme.fontFamilyMono
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                }

                ProgressBar {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 6
                    value: appController.updateManager ? appController.updateManager.downloadProgress : 0
                    background: Rectangle {
                        color: Theme.bgInput
                        radius: 3
                    }
                    contentItem: Item {
                        Rectangle {
                            width: parent.width * (appController.updateManager ? appController.updateManager.downloadProgress : 0)
                            height: parent.height
                            radius: 3
                            color: Theme.primary
                        }
                    }
                }
            }
        }

        // 3. Footer
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 58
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

                Text {
                    text: "Installed: " + appController.appVersion
                    color: Theme.textMuted
                    font.family: Theme.fontFamilyMono
                    font.pixelSize: 11
                }

                Item { Layout.fillWidth: true }

                Button {
                    Layout.preferredWidth: 88
                    Layout.preferredHeight: 34
                    padding: 0
                    background: Rectangle {
                        color: parent.hovered ? Theme.bgHover : Theme.bgSurface
                        border.color: Theme.borderDefault
                        border.width: 1
                        radius: Theme.radiusSm
                    }
                    contentItem: Text {
                        text: (appController.updateManager && appController.updateManager.isDownloading) ? "Cancel" : "Later"
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        if (appController.updateManager && appController.updateManager.isDownloading) {
                            appController.updateManager.cancelDownload()
                        } else {
                            updateNotificationDialog.close()
                        }
                    }
                }

                Button {
                    Layout.preferredWidth: 152
                    Layout.preferredHeight: 34
                    padding: 0
                    enabled: appController.updateManager && !appController.updateManager.isDownloading
                    background: Rectangle {
                        color: parent.enabled ? (parent.down ? Theme.primaryPressed : (parent.hovered ? Theme.primaryHover : Theme.primary)) : Theme.bgInput
                        border.color: parent.enabled ? "transparent" : Theme.borderSubtle
                        border.width: 1
                        radius: Theme.radiusSm
                    }
                    contentItem: Text {
                        text: (appController.updateManager && appController.updateManager.isDownloading) ? "Downloading..." : "Download & Restart"
                        color: parent.enabled ? Theme.primaryText : Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        if (appController.updateManager) {
                            appController.updateManager.startDownloadAndInstall()
                        }
                    }
                }
            }
        }
    }
}
