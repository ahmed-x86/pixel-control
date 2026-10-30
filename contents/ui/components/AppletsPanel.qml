import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.systemtray as SystemTray

Item {
    id: root

    signal back()

    SystemTray.StatusNotifierModel {
        id: trayModel
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        // --- الرأس (Header) ---
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            CircleButton {
                size: 40
                iconSize: 20
                iconName: Qt.resolvedUrl("../icons/chevron-left.svg")
                color: "transparent"
                iconColor: Kirigami.Theme.textColor
                onClicked: root.back()
            }

            PixelLabel {
                Layout.fillWidth: true
                text: i18n("Active Apps")
                font.pixelSize: 20
                font.weight: Font.Bold
                color: Kirigami.Theme.textColor
            }
        }

        // --- قائمة التطبيقات (ListView) ---
        ListView {
            id: listView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: trayModel

            delegate: Rectangle {
                id: delegateRoot
                width: listView.width
                height: 56
                radius: 28
                color: mouseArea.containsMouse
                       ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.1)
                       : Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.05)
                
                property bool useWindowCoords: true // استخدام إحداثيات Wayland المحلية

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
                ]) || "Unknown App"

                readonly property var appIcon: {
                    var named = firstString([model.iconName, model.IconName, model.icon, model.Icon]);
                    if (named.length > 0) return named;
                    if (model.decoration !== undefined && model.decoration !== null && model.decoration !== "")
                        return model.decoration;
                    if (model.iconPixmap) return model.iconPixmap;
                    return "application-x-executable";
                }

                // كود Claude لفتح القائمة وتتبع الخطأ باستخدام Service
                function openContextMenu() {
                    var svc = model.Service;
                    if (!svc || typeof svc.operationDescription !== "function") {
                        console.warn("AppletsPanel: role 'Service' missing for", appName);
                        return;
                    }

                    var g = menuBtn.mapToGlobal(0, menuBtn.height);
                    var w = menuBtn.mapToItem(null, 0, menuBtn.height);
                    var pos = useWindowCoords ? w : g;

                    console.warn("AppletsPanel: ContextMenu for", appName,
                                "| ops =", svc.operationNames(),
                                "| enabled =", svc.isOperationEnabled("ContextMenu"),
                                "| global =", Math.round(g.x), Math.round(g.y),
                                "| window =", Math.round(w.x), Math.round(w.y));

                    var op = svc.operationDescription("ContextMenu");
                    op.x = Math.round(pos.x);
                    op.y = Math.round(pos.y);

                    var job = svc.startOperationCall(op);
                    if (job && job.finished) {
                        job.finished.connect(function (j) {
                            console.warn("AppletsPanel: ContextMenu job finished, error =", j ? j.error : "?");
                        });
                    }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (typeof model.activate === "function") model.activate();
                        else if (typeof model.trigger === "function") model.trigger();
                        else if (model.item && typeof model.item.activate === "function") model.item.activate();
                    }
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
                        z: 2
                        onClicked: delegateRoot.openContextMenu()
                    }
                }
            }
        }

        // --- زر الرجوع السفلي (Done) ---
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            radius: 24
            color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.1)

            PixelLabel {
                anchors.centerIn: parent
                text: i18n("Done")
                font.weight: Font.Medium
                color: Kirigami.Theme.textColor
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.back()
            }
        }
    }
}