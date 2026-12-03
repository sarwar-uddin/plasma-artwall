/*
    Artwall: a public-domain painting from the Met as your wallpaper.
    SPDX-FileCopyrightText: 2026 Sarwar Uddin
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

WallpaperItem {
    id: root

    readonly property var cfg: root.configuration
    readonly property string api: "https://collectionapi.metmuseum.org/public/collection/"
    readonly property var art: {
        try { return JSON.parse(cfg.CurrentJson || "null") } catch (e) { return null }
    }
    readonly property bool fit: cfg.FillMode === 0
    property bool busy: false
    property int tries: 0
    property string lastSelection

    function selection() {
        return [cfg.Keywords, cfg.Department, cfg.HighlightsOnly].join("|")
    }

    contextualActions: [nextAction, aboutAction]

    PlasmaCore.Action {
        id: nextAction
        text: "Next Painting"
        icon.name: "go-next"
        onTriggered: root.fetch()
    }
    PlasmaCore.Action {
        id: aboutAction
        text: "About This Painting"
        icon.name: "help-about"
        enabled: !!root.art
        onTriggered: Qt.openUrlExternally(root.art.url)
    }

    // ---------- picture ----------

    Rectangle {
        anchors.fill: parent
        color: cfg.BackgroundColor
    }

    Image {
        id: painting
        anchors.fill: parent
        anchors.margins: root.fit ? 70 : 0
        anchors.bottomMargin: root.fit ? (cfg.ShowCaption ? 120 : 70) : 0
        source: root.art ? root.art.image : ""
        fillMode: root.fit ? Image.PreserveAspectFit : Image.PreserveAspectCrop
        sourceSize.width: width
        sourceSize.height: height
        asynchronous: true
        smooth: true
        mipmap: true
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 1200; easing.type: Easing.InOutQuad } }
        onStatusChanged: if (status === Image.Error) root.fetch()
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: cfg.Dim / 100
    }

    Rectangle {  // keeps the caption readable over a full-screen painting
        visible: !root.fit && cfg.ShowCaption && !!root.art
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 220
        gradient: Gradient {
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.75) }
        }
    }

    Column {
        visible: cfg.ShowCaption && !!root.art && painting.status === Image.Ready
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 56
        width: Math.min(parent.width * 0.6, 900)
        spacing: 4

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            text: root.art ? root.art.title : ""
            color: "#8a8a8a"
            font { family: "Noto Serif"; italic: true; pixelSize: 18 }
        }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            text: root.art ? [root.art.artist, root.art.date].filter(s => s).join(", ") : ""
            color: cfg.AccentColor
            font { family: "Noto Serif"; pixelSize: 14 }
        }
    }

    // ---------- schedule ----------

    function due() {
        return !art || Date.now() - Number(cfg.LastChanged || 0) >= cfg.IntervalHours * 3600000
    }

    Timer {  // checks once a minute, so sleep/suspend doesn't throw the schedule off
        interval: 60000; running: true; repeat: true
        onTriggered: if (root.due()) root.fetch()
    }
    Timer {  // settle after settings change before fetching
        id: settingsChanged
        interval: 1500
        onTriggered: root.fetch()
    }
    Timer {
        id: retry
        interval: 4000
        onTriggered: root.attempt()
    }
    Connections {
        target: root.configuration
        // Plasma re-announces every key on save, so compare what we'd actually search for
        function onValueChanged(key) {
            if (["Keywords", "Department", "HighlightsOnly"].indexOf(key) < 0) return
            const s = root.selection()
            if (s === root.lastSelection) return
            root.lastSelection = s
            settingsChanged.restart()
        }
    }
    Component.onCompleted: {
        lastSelection = selection()
        if (due()) fetch()
    }

    // ---------- Met API ----------

    function get(url, ok, bad) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = function () {
            if (x.readyState !== XMLHttpRequest.DONE) return
            if (x.status !== 200) return bad()
            let d
            try { d = JSON.parse(x.responseText) } catch (e) { return bad() }
            ok(d)
        }
        x.open("GET", url)
        x.send()
    }

    function fetch() {
        if (busy) return
        busy = true
        tries = 0
        attempt()
    }

    function fail() {
        if (++tries < 8) retry.start()
        else busy = false  // give up until the next minute tick
    }

    function attempt() {
        const words = (cfg.Keywords || "").split(",").map(s => s.trim()).filter(s => s)
        const q = words.length ? words[Math.floor(Math.random() * words.length)] : "*"
        let base = api + "v1.1/search?hasImages=true&q=" + encodeURIComponent(q)
        if (cfg.Department > 0) base += "&departmentId=" + cfg.Department
        if (cfg.HighlightsOnly) base += "&isHighlight=true"

        get(base + "&limit=1", function (r) {
            if (!r.total) return fail()
            const off = Math.floor(Math.random() * Math.max(1, r.total - 19))
            get(base + "&limit=20&offset=" + off, function (page) {
                const ids = (page.objectIDs || []).sort(() => Math.random() - 0.5)
                tryObject(ids, 0)
            }, fail)
        }, fail)
    }

    function tryObject(ids, i) {
        if (i >= Math.min(ids.length, 6)) return fail()
        get(api + "v1/objects/" + ids[i], function (o) {
            if (!o.isPublicDomain || !o.primaryImage || (art && o.objectID === art.id))
                return tryObject(ids, i + 1)
            cfg.CurrentJson = JSON.stringify({
                id: o.objectID, title: o.title, artist: o.artistDisplayName,
                date: o.objectDate, medium: o.medium, image: o.primaryImage, url: o.objectURL
            })
            cfg.LastChanged = String(Date.now())
            cfg.writeConfig()
            busy = false
        }, () => tryObject(ids, i + 1))
    }
}
