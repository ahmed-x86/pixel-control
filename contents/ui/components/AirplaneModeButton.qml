import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.bluezqt as BluezQt

GridButton {
    id: root

    label: i18n("Airplane mode")
    iconName: Qt.resolvedUrl("../icons/airplane.svg")

    PlasmaNM.Handler { id: networkHandler }
    PlasmaNM.EnabledConnections { id: enabledConnections }

    // يتحسس الوضع الفعلي للأنظمة اللاسلكية في اللينكس
    readonly property bool wifiOff: !enabledConnections.wirelessEnabled
    readonly property bool btOff: !BluezQt.Manager.bluetoothOperational

    // يتلون الزر فقط إذا كان كل من الواي فاي والبلوتوث مغلقين (حالة وضع الطيران الفعلية)
    isActive: wifiOff && btOff

    onClicked: {
        const turnOn = !isActive;
        
        // إعطاء أمر حقيقي لـ rfkill لقطع / تشغيل الواي فاي
        networkHandler.enableWireless(!turnOn);
        
        // إعطاء أمر حقيقي لقطع / تشغيل البلوتوث
        BluezQt.Manager.bluetoothBlocked = turnOn;
        BluezQt.Manager.adapters.forEach(function (adapter) {
            adapter.powered = !turnOn;
        });
    }
}