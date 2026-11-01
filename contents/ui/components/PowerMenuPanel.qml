import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Session actions. Each row really runs its action (through SystemBackend).
Item {
    id: root

    property var system: null          // SystemBackend item
    signal back()
    signal done()                      // an action ran -> let main.qml close the popup

    readonly property var actions: [
        { icon: "lock",      title: i18n("Lock screen"),  run: () => root.system.lockScreen(),  danger: false },
        { icon: "sleep",     title: i18n("Sleep"),        run: () => root.system.sleep(),       danger: false },
        { icon: "hibernate", title: i18n("Hibernate"),    run: () => root.system.hibernate(),   danger: false },
        { icon: "logout",    title: i18n("Log out"),      run: () => root.system.logout(),      danger: false },
        { icon: "restart",   title: i18n("Restart"),      run: () => root.system.reboot(),      danger: false },
        { icon: "power",     title: i18n("Shut down"),    run: () => root.system.shutdown(),    danger: true }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        PanelHeader {
            title: i18n("Power")
            onBack: root.back()
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 32
            color: Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.08)
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                Repeater {
                    model: root.actions
                    delegate: ListRow {
                        required property var modelData
                        Layout.fillWidth: true
                        rowHeight: 64
                        iconSource: Qt.resolvedUrl("../icons/" + modelData.icon + ".svg")
                        title: modelData.title
                        dangerous: modelData.danger
                        onClicked: {
                            if (root.system) {
                                modelData.run();
                                root.done();
                            }
                        }
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }
    }
}
