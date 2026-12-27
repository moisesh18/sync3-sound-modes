#!/bin/sh
PATH=/fs/rwdata/dev:$PATH

MODNAME="SOUND_MODES"
ROOT_QML="/fs/mp/fordhmi/qml/Root.qml"
ROTARY_QML="/fs/mp/fordhmi/imports/Hmi/Ford/Controls/RotaryController.qml"
SAVE_DIR="/fs/rwdata/fmods/mods/soundmodes"
SCRIPT_DIR="${0%/*}"
PATCH_DIR="${SCRIPT_DIR}/files/patch"

remount_rw.sh
sleep 1

if [ -f "${ROOT_QML}.orig" ]; then
    cp "${ROOT_QML}.orig" "${ROOT_QML}"
    rm -f "${ROOT_QML}.orig"
else
    if grep -q 'ecosportmod' "${ROOT_QML}"; then
        patch -l -R -p0 < "${PATCH_DIR}/master_ecosport.patch"
    else
        patch -l -R -p0 < "${PATCH_DIR}/master.patch"
    fi
fi

if [ -f "${ROTARY_QML}.orig" ]; then
    cp "${ROTARY_QML}.orig" "${ROTARY_QML}"
    rm -f "${ROTARY_QML}.orig"
fi

if [ -f "${SAVE_DIR}/Root.qml.orig.prev" ]; then
    cp "${SAVE_DIR}/Root.qml.orig.prev" "${ROOT_QML}.orig"
fi

rm -rf /fs/mp/fordhmi/qml/soundmodemod

if [ -f /fs/mp/etc/installed_mods.txt ]; then
    grep -v "${MODNAME}" /fs/mp/etc/installed_mods.txt > /tmp/installed_mods.txt
    mv /tmp/installed_mods.txt /fs/mp/etc/installed_mods.txt
fi

remount_ro.sh
sync
sync
sync
