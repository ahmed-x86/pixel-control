import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_panelWidth: widthSpin.value
    property alias cfg_cornerRadius: radiusSpin.value
    property alias cfg_tileSize: tileSizeSpin.value
    property alias cfg_showTileLabels: labelsCheck.checked
    property alias cfg_hideUnavailableTiles: hideCheck.checked
    property alias cfg_collapseAfterAction: collapseCheck.checked
    property alias cfg_compactIcon: iconField.text
    property alias cfg_compactScrollVolume: scrollCheck.checked
    property alias cfg_compactMiddleMute: middleCheck.checked
    property alias cfg_compactMicDot: micDotCheck.checked
    property alias cfg_compactMutedBadge: mutedBadgeCheck.checked

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Popup") }

        QQC2.SpinBox {
            id: widthSpin
            Kirigami.FormData.label: i18n("Width:")
            from: 340; to: 560; stepSize: 10
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.SpinBox {
            id: radiusSpin
            Kirigami.FormData.label: i18n("Corner radius:")
            from: 0; to: 48
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.CheckBox {
            id: collapseCheck
            Kirigami.FormData.label: i18n("Behavior:")
            text: i18n("Close the popup after launching an action")
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Tiles") }

        QQC2.SpinBox {
            id: tileSizeSpin
            Kirigami.FormData.label: i18n("Tile size:")
            from: 52; to: 96; stepSize: 4
            textFromValue: (v) => i18n("%1 px", v)
            valueFromText: (t) => parseInt(t)
        }
        QQC2.CheckBox {
            id: labelsCheck
            text: i18n("Show a text label under each round tile")
        }
        QQC2.CheckBox {
            id: hideCheck
            text: i18n("Hide tiles that are not available on this system")
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Panel icon") }

        QQC2.TextField {
            id: iconField
            Kirigami.FormData.label: i18n("Icon name:")
            placeholderText: "view-grid"
        }
        QQC2.CheckBox {
            id: scrollCheck
            text: i18n("Scrolling on the icon changes the volume")
        }
        QQC2.CheckBox {
            id: middleCheck
            text: i18n("Middle-click on the icon mutes / unmutes the speakers")
        }
        QQC2.CheckBox {
            id: micDotCheck
            text: i18n("Show a dot while an app is using the microphone")
        }
        QQC2.CheckBox {
            id: mutedBadgeCheck
            text: i18n("Show a badge while the speakers are muted")
        }
    }
}
