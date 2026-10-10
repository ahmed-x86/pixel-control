import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

Item {
    id: root

    Layout.fillWidth: true
    Layout.preferredHeight: 148

    readonly property real cornerRadius: 32

    // --- نظام الإعدادات والظهور (Modularity) ---
    // جلب الإعداد من main.xml (0: دائماً، 1: عند التشغيل فقط، 2: إخفاء تماماً)
    readonly property int visibilityConfig: Plasmoid.configuration.mediaPlayerVisibility !== undefined ? Plasmoid.configuration.mediaPlayerVisibility : 0
    
    Mpris.Mpris2Model { id: mpris2Model }
    
    readonly property var player: mpris2Model.currentPlayer
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property bool isPlaying: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    
    // يعتبر المشغل نشطاً إذا كان يعمل أو متوقفاً مؤقتاً (Paused)، ولا يعتبر نشطاً إذا كان مغلقاً (Stopped) أو فارغاً
    readonly property bool hasActiveMedia: hasPlayer && player.playbackStatus !== Mpris.PlaybackStatus.Stopped

    // التحكم الجذري في الظهور بناءً على الإعدادات وحالة التشغيل
    visible: {
        if (visibilityConfig === 2) return false; // إخفاء دائماً
        if (visibilityConfig === 1) return hasActiveMedia; // إظهار عند وجود مقطع نشط فقط
        return true; // إظهار دائماً
    }

    // --- بيانات المقطع ---
    readonly property string artUrl: hasPlayer && player.artUrl ? String(player.artUrl) : ""
    readonly property bool hasArt: artUrl !== ""
    readonly property string trackTitle: hasPlayer && player.track ? player.track : i18n("No media playing")
    readonly property string artistName: hasPlayer && player.artist ? player.artist : ""
    
    readonly property real progress: hasPlayer && player.length > 0
                                     ? Math.max(0, Math.min(1, player.position / player.length)) : 0
    readonly property color fg: hasArt ? "white" : Kirigami.Theme.textColor

    Timer {
        interval: 1000
        repeat: true
        running: root.isPlaying && root.visible
        onTriggered: {
            if (root.hasPlayer && typeof root.player.updatePosition === "function")
                root.player.updatePosition();
        }
    }

    // --- الخلفية وصورة الألبوم ---
    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.14)
    }

    Image {
        id: art
        anchors.fill: parent
        source: root.artUrl
        sourceSize.width: 600
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }
    Item {
        id: artMask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle { anchors.fill: parent; radius: root.cornerRadius }
    }
    MultiEffect {
        anchors.fill: parent
        source: art
        maskEnabled: true
        maskSource: artMask
        opacity: 0.6
        visible: root.hasArt
    }
    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: Qt.rgba(0, 0, 0, 0.4)
        visible: root.hasArt
    }

    // --- الواجهة والأزرار ---
    RowLayout {
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 22
            Layout.topMargin: 20
            Layout.bottomMargin: 20
            Layout.rightMargin: 8
            spacing: 2

            Item { Layout.fillHeight: true }

            PixelLabel {
                Layout.fillWidth: true
                text: root.trackTitle
                font.pixelSize: 18
                font.bold: true
                color: root.fg
                elide: Text.ElideRight
            }
            PixelLabel {
                Layout.fillWidth: true
                text: root.artistName
                font.pixelSize: 14
                font.weight: Font.Medium
                color: root.fg
                opacity: 0.8
                elide: Text.ElideRight
                visible: text.length > 0
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 8
                spacing: 4

                // زر تأخير 5 ثواني
                CircleButton {
                    size: 32
                    iconSize: 20
                    color: "transparent"
                    iconName: Qt.resolvedUrl("../icons/media-skip-backward.svg")
                    iconColor: root.fg
                    toolTip: i18n("-5 Seconds")
                    enabled: root.hasPlayer
                    onClicked: {
                        if (root.hasPlayer) {
                            // أوامر MPRIS للتقديم والتأخير تعمل بالمايكرو ثانية (5 ثواني = 5 ملايين مايكرو ثانية)
                            if (typeof root.player.Seek === "function") {
                                root.player.Seek(-5000000);
                            } else {
                                root.player.position = Math.max(0, root.player.position - 5000000);
                            }
                        }
                    }
                }

                // شريط التقدم الأصلي الممتاز
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 4
                    radius: 2
                    color: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.3)

                    Rectangle {
                        width: parent.width * root.progress
                        height: parent.height
                        radius: 2
                        color: root.fg
                    }
                }

                // زر تقديم 5 ثواني
                CircleButton {
                    size: 32
                    iconSize: 20
                    color: "transparent"
                    iconName: Qt.resolvedUrl("../icons/media-skip-forward.svg")
                    iconColor: root.fg
                    toolTip: i18n("+5 Seconds")
                    enabled: root.hasPlayer
                    onClicked: {
                        if (root.hasPlayer) {
                            if (typeof root.player.Seek === "function") {
                                root.player.Seek(5000000);
                            } else {
                                root.player.position = Math.min(root.player.length, root.player.position + 5000000);
                            }
                        }
                    }
                }
            }
        }

        // --- زر الإيقاف والتشغيل الجانبي ---
        Rectangle {
            Layout.preferredWidth: 116
            Layout.fillHeight: true
            Layout.margins: 10
            radius: root.cornerRadius - 10
            color: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.12)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 92
                    Layout.preferredHeight: 26
                    radius: 13
                    color: Kirigami.Theme.highlightColor

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        PixelIcon {
                            source: Qt.resolvedUrl("../icons/computer.svg")
                            size: 12
                            color: Kirigami.Theme.highlightedTextColor
                        }
                        PixelLabel {
                            text: i18n("This device")
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            color: Kirigami.Theme.highlightedTextColor
                        }
                    }
                }

                CircleButton {
                    Layout.alignment: Qt.AlignHCenter
                    size: 56
                    iconSize: 28
                    color: Kirigami.Theme.highlightColor
                    iconName: root.isPlaying ? Qt.resolvedUrl("../icons/media-playback-pause.svg") : Qt.resolvedUrl("../icons/media-playback-start.svg")
                    iconColor: Kirigami.Theme.highlightedTextColor
                    toolTip: root.isPlaying ? i18n("Pause") : i18n("Play")
                    enabled: root.hasPlayer
                    onClicked: root.player.PlayPause()
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
