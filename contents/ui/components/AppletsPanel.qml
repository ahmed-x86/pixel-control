import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.systemtray as SystemTray

// Status-notifier ("tray") apps.
//   click           -> Activate (open the app)
//   middle click    -> SecondaryActivate
//   ⋮ button        -> the app's own context menu
Item {
    id: root

    signal back()
    signal activated()

    SystemTray.StatusNotifierModel { id: trayModel }

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        PanelHeader {
            title: i18n("Active apps")
            onBack: root.back()
        }

        ListView {
            id: listView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: trayModel
            boundsBehavior: Flickable.StopAtBounds

            PixelLabel {
                anchors.centerIn: parent
                visible: listView.count === 0
                text: i18n("No tray apps running")
                font.pixelSize: 15
                opacity: 0.6
            }

            delegate: Rectangle {
                id: delegateRoot
                width: listView.width
                height: 56
                radius: 28
                scale: mouseArea.pressed ? 0.98 : 1
                color: mouseArea.containsMouse
                       ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.1)
                       : Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.05)
                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                function firstString(list) {
                    for (var i = 0; i < list.length; ++i) {
                        var v = list[i];
                        if (typeof v === "string" && v.length > 0) return v;
                    }
                    return "";
                }

                readonly property string appName: firstString([
                    model.toolTipTitle, model.ToolTipTitle,
                    model.title, model.Title,
                    model.itemTitle,
                    model.display,
                    model.id, model.Id
                ]) || i18n("Unknown app")

                readonly property var appIcon: {
                    var named = firstString([model.iconName, model.IconName, model.icon, model.Icon]);
                    if (named.length > 0) return named;
                    if (model.decoration !== undefined && model.decoration !== null && model.decoration !== "")
                        return model.decoration;
                    if (model.iconPixmap) return model.iconPixmap;
                    return "application-x-executable";
                }

                // Calls one of the StatusNotifierItem operations
                // ("Activate", "SecondaryActivate", "ContextMenu").
                function invoke(operation, anchorItem) {
                    var svc = model.Service;
                    if (!svc || typeof svc.operationDescription !== "function") {
                        console.warn("AppletsPanel: no Service role for", appName);
                        return;
                    }
                    var pos = anchorItem.mapToItem(null, 0, anchorItem.height);
                    var op = svc.operationDescription(operation);
                    op.x = Math.round(pos.x);
                    op.y = Math.round(pos.y);
                    svc.startOperationCall(op);
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.MiddleButton) {
                            delegateRoot.invoke("SecondaryActivate", delegateRoot);
                        } else if (mouse.button === Qt.RightButton) {
                            delegateRoot.invoke("ContextMenu", menuBtn);
                        } else {
                            delegateRoot.invoke("Activate", delegateRoot);
                            root.activated();
                        }
                    }
                    QQC2.ToolTip.visible: containsMouse
                    QQC2.ToolTip.text: delegateRoot.appName
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 8
                    spacing: 12

                    Kirigami.Icon {
                        source: delegateRoot.appIcon
                        fallback: "application-x-executable"
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24
                    }

                    PixelLabel {
                        Layout.fillWidth: true
                        text: delegateRoot.appName
                        font.pixelSize: 15
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    CircleButton {
                        id: menuBtn
                        size: 40
                        iconName: Qt.resolvedUrl("../icons/more-vert.svg")
                        color: "transparent"
                        iconColor: Kirigami.Theme.textColor
                        toolTip: i18n("Menu")
                        z: 2
                        onClicked: delegateRoot.invoke("ContextMenu", menuBtn)
                    }
                }
            }
        }
    }
}
