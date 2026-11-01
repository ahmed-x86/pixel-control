import QtQuick
import org.kde.bluezqt as BluezQt

// Airplane mode = Wi-Fi off + Bluetooth off. Unlike the old button it
// remembers what was on before, and turning airplane mode off restores exactly
// that (instead of switching both radios on).
QtObject {
    id: root

    required property var networkHandler
    required property var enabledConnections
    property var config: null            // Plasmoid.configuration

    readonly property bool wifiOn: enabledConnections.wirelessEnabled
    readonly property bool btOn: BluezQt.Manager.bluetoothOperational
    readonly property bool active: !wifiOn && !btOn

    function setBluetooth(on) {
        BluezQt.Manager.bluetoothBlocked = !on;
        BluezQt.Manager.adapters.forEach(function (adapter) {
            adapter.powered = on;
        });
    }

    function toggle() {
        if (!active) {
            if (config) {
                config.airplaneWifiWasOn = wifiOn;
                config.airplaneBtWasOn = btOn;
            }
            networkHandler.enableWireless(false);
            setBluetooth(false);
        } else {
            const restoreWifi = config ? config.airplaneWifiWasOn : true;
            const restoreBt = config ? config.airplaneBtWasOn : true;
            // If nothing was remembered as "on", fall back to turning both on.
            const any = restoreWifi || restoreBt;
            networkHandler.enableWireless(any ? restoreWifi : true);
            setBluetooth(any ? restoreBt : true);
        }
    }
}
