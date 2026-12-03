/*
    Artwall settings page.
    SPDX-FileCopyrightText: 2026 Sarwar Uddin
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kquickcontrols as KQuickControls
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    twinFormLayouts: parentLayout
    property alias formLayout: root
    property var configDialog
    property var wallpaperConfiguration

    property alias cfg_Keywords: keywords.text
    property int cfg_Department
    property alias cfg_HighlightsOnly: highlights.checked
    property alias cfg_IntervalHours: interval.value
    property alias cfg_FillMode: fill.currentIndex
    property alias cfg_BackgroundColor: bg.color
    property alias cfg_AccentColor: accent.color
    property alias cfg_ShowCaption: caption.checked
    property alias cfg_Dim: dim.value

    readonly property var departments: [
        [0, "Everything"], [11, "European Paintings"], [21, "Modern Art"],
        [9, "Drawings and Prints"], [19, "Photographs"], [6, "Asian Art"],
        [14, "Islamic Art"], [10, "Egyptian Art"], [13, "Greek and Roman Art"],
        [17, "Medieval Art"], [7, "The Cloisters"], [4, "Arms and Armor"],
        [5, "Arts of Africa, Oceania, and the Americas"], [3, "Ancient West Asian Art"],
        [12, "European Sculpture and Decorative Arts"], [15, "The Robert Lehman Collection"],
        [1, "American Decorative Arts"], [18, "Musical Instruments"], [8, "The Costume Institute"]
    ]

    QQC2.TextArea {
        id: keywords
        Kirigami.FormData.label: "Subjects:"
        Layout.fillWidth: true
        Layout.minimumWidth: Kirigami.Units.gridUnit * 20
        wrapMode: TextEdit.Wrap
        placeholderText: "Leave empty for anything"
    }
    QQC2.Label {
        text: "Comma-separated. One is picked at random each time."
        font: Kirigami.Theme.smallFont
        opacity: 0.7
    }

    QQC2.ComboBox {
        id: dept
        Kirigami.FormData.label: "Collection:"
        model: root.departments.map(d => d[1])
        currentIndex: Math.max(0, root.departments.findIndex(d => d[0] === root.cfg_Department))
        onActivated: root.cfg_Department = root.departments[currentIndex][0]
    }

    QQC2.CheckBox {
        id: highlights
        text: "Only the Met's highlights (famous works)"
    }

    QQC2.SpinBox {
        id: interval
        Kirigami.FormData.label: "Change every:"
        from: 1; to: 720
        textFromValue: (v) => v + (v === 1 ? " hour" : " hours")
        valueFromText: (t) => parseInt(t)
    }

    Item { Kirigami.FormData.isSection: true }

    QQC2.ComboBox {
        id: fill
        Kirigami.FormData.label: "Display:"
        model: ["Whole painting on background", "Fill screen (crop)"]
    }

    KQuickControls.ColorButton {
        id: bg
        Kirigami.FormData.label: "Background:"
        dialogTitle: "Background Color"
    }

    QQC2.CheckBox {
        id: caption
        Kirigami.FormData.label: "Caption:"
        text: "Show title and artist"
    }

    KQuickControls.ColorButton {
        id: accent
        Kirigami.FormData.label: "Artist color:"
        dialogTitle: "Caption Accent Color"
        enabled: caption.checked
    }

    QQC2.Slider {
        id: dim
        Kirigami.FormData.label: "Darken:"
        from: 0; to: 70; stepSize: 5
        Layout.preferredWidth: Kirigami.Units.gridUnit * 12
    }
}
