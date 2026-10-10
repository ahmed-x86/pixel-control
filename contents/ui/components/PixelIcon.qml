import QtQuick
import org.kde.kirigami as Kirigami

// Monochrome, tintable icon. Kirigami.Icon only honours `color` when isMask is true,
// which is why the original (non-symbolic) icons ignored their colour.
Kirigami.Icon {
    property int size: 24

    implicitWidth: size
    implicitHeight: size
    isMask: true
    fallback: "image-missing"
}
