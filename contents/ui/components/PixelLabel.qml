import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// Label with the Pixel font stack. Use this instead of PlasmaComponents.Label
// everywhere so typography stays consistent (and is changed in one place).
// Unavailable families are skipped automatically by Qt.
PlasmaComponents.Label {
    font.family: "Google Sans, Product Sans, sans-serif"
    color: Kirigami.Theme.textColor
}
