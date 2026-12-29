import QtQuick 2.6
import AL2HMIBridge 1.0 as AL2HMIBridge

Item {
    id: root
    width: 0
    height: 0
    z: 250

    readonly property int modeCount: 3
    property int modeIndex: 0
    property bool bannerVisible: false
    property bool knobClaimed: false
    property double lastStepMs: 0
    readonly property bool leftHandDrive: AL2HMIBridge.globalSource.leftHandDriveVehicle

    readonly property var modes: [
        {
            occupancy: AL2HMIBridge.SoundSource.Driver,
            fade: 7,
            balance: leftHandDrive ? -7 : 7,
            driver: true,
            passenger: false,
            rear: false
        },
        {
            occupancy: AL2HMIBridge.SoundSource.Front,
            fade: 7,
            balance: 0,
            driver: true,
            passenger: true,
            rear: false
        },
        {
            occupancy: AL2HMIBridge.SoundSource.All_Seats,
            fade: 0,
            balance: 0,
            driver: true,
            passenger: true,
            rear: true
        }
    ]

    function log(msg) {
        console.log("SOUND_MODES " + msg)
    }

    function claimKnob() {
        if (root.knobClaimed)
            return
        try {
            AL2HMIBridge.keySource.blockRotaryKeys(true)
            root.knobClaimed = true
        } catch (e) {
            log("block fail " + e)
        }
    }

    function onKey(keyId, keyState) {
        if (keyId === AL2HMIBridge.KeySource.Key_TUNE_UP
                || keyId === AL2HMIBridge.KeySource.Key_TUNE_DOWN) {
            root.knobClaimed = false
            root.claimKnob()
        }
    }

    function readMode() {
        try {
            var file = new XMLHttpRequest()
            file.open("GET", "/fs/rwdata/fmods/mods/soundmodes/mode", false)
            file.send(null)
            if (!file.status)
                return 0
            var n = parseInt(file.responseText, 10)
            if (n >= 0 && n < modeCount)
                return n
        } catch (e) {
            log("read fail " + e)
        }
        return 0
    }

    function writeMode(n) {
        try {
            var file = new XMLHttpRequest()
            file.open("PUT", "/fs/rwdata/fmods/mods/soundmodes/mode", false)
            file.send(String(n))
        } catch (e) {
            log("write fail " + e)
        }
    }

    function applyMode(n, showBanner) {
        if (n < 0)
            n = modeCount - 1
        if (n >= modeCount)
            n = 0
        modeIndex = n
        var m = modes[n]
        var applied = false
        try {
            _hmiSettings.controller.setOccupancyMode(m.occupancy)
            _hmiSettings.controller.setFadeValue(m.fade)
            _hmiSettings.controller.setBalanceValue(m.balance)
            applied = true
        } catch (e) {
            log("settings fail " + e)
        }
        if (!applied) {
            try {
                AL2HMIBridge.soundSource.sendOccupancyMode(m.occupancy)
                AL2HMIBridge.soundSource.sendFadeValue(m.fade)
                AL2HMIBridge.soundSource.sendBalanceValue(m.balance)
                applied = true
            } catch (e2) {
                log("bridge fail " + e2)
            }
        }
        writeMode(n)
        if (showBanner) {
            bannerVisible = true
            bannerTimer.restart()
        }
        log("mode " + n + " applied=" + applied)
    }

    function step(dir) {
        var now = Date.now()
        if (now - lastStepMs < 150)
            return
        lastStepMs = now
        claimKnob()
        applyMode(modeIndex + dir, true)
    }

    function onRotary(keyId) {
        if (keyId === AL2HMIBridge.KeySource.Key_TUNE_UP)
            step(1)
        else if (keyId === AL2HMIBridge.KeySource.Key_TUNE_DOWN)
            step(-1)
    }

    function seatOn(isDriverSeat) {
        var m = modes[modeIndex]
        if (isDriverSeat)
            return m.driver
        return m.passenger
    }

    Timer {
        id: bannerTimer
        interval: 1800
        onTriggered: root.bannerVisible = false
    }

    Timer {
        id: bootTimer
        interval: 2500
        onTriggered: {
            root.claimKnob()
            root.applyMode(root.readMode(), false)
        }
    }

    Connections {
        target: AL2HMIBridge.keySource
        onRotaryKeyEvent: root.onRotary(keyId)
        onKeyEvent: root.onKey(keyId, keyState)
    }

    Rectangle {
        id: banner
        parent: root.parent
        visible: root.bannerVisible
        anchors.centerIn: parent
        width: 92
        height: 108
        radius: 10
        color: "#cc111111"
        border.width: 1
        border.color: "#66ffffff"

        Item {
            id: car
            anchors.centerIn: parent
            width: 58
            height: 84

            Rectangle {
                anchors.fill: parent
                radius: 16
                color: "#00000000"
                border.width: 2
                border.color: "#ddffffff"
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 8
                width: 34
                height: 10
                radius: 3
                color: "#55ffffff"
            }

            Rectangle {
                id: leftFront
                x: 10
                y: 26
                width: 16
                height: 18
                radius: 4
                color: root.seatOn(root.leftHandDrive) ? "#ffffffff" : "#44ffffff"
            }

            Rectangle {
                id: rightFront
                x: 32
                y: 26
                width: 16
                height: 18
                radius: 4
                color: root.seatOn(!root.leftHandDrive) ? "#ffffffff" : "#44ffffff"
            }

            Rectangle {
                x: 10
                y: 52
                width: 16
                height: 18
                radius: 4
                color: root.modes[root.modeIndex].rear ? "#ffffffff" : "#44ffffff"
            }

            Rectangle {
                x: 32
                y: 52
                width: 16
                height: 18
                radius: 4
                color: root.modes[root.modeIndex].rear ? "#ffffffff" : "#44ffffff"
            }
        }
    }

    Component.onCompleted: {
        root.claimKnob()
        bootTimer.start()
        log("loaded")
    }
}
