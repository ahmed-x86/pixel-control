import QtQuick

// Media volume of the phone, through KDE Connect.
LevelSlider {
    id: root
    sliderId: "phonevolume"

    property var kde: null
    property int step: 5

    value: kde && kde.hasVolume ? kde.volumePercent / 100 : 0
    valueText: kde && kde.hasVolume ? "" : "—"
    wheelStep: step / 100
    enabled: kde ? (kde.reachable && kde.hasVolume) : false
    label: kde && kde.deviceName.length > 0 ? i18n("%1 volume", kde.deviceName) : i18n("Phone volume")
    subtitle: !kde ? "" : (kde.reachable && !kde.hasVolume ? i18n("Play something on the phone") : kde.deviceName)
    iconSource: Qt.resolvedUrl("../icons/phone.svg")
    onMoved: v => { if (kde) kde.setPhoneVolume(v * 100); }
}
