#!/bin/sh
#####################################################################################################################################################################
#                                                              Installation Script for Sound Modes                                                                  #
#####################################################################################################################################################################
#                                                                                                                                                                   #
#                                                                                                                                                                   #
#                 AAA                                TTTTTTTTTTTTTTTTTTTTTTTEEEEEEEEEEEEEEEEEEEEEE               AAA               MMMMMMMM               MMMMMMMM  #
#                A:::A                               T:::::::::::::::::::::TE::::::::::::::::::::E              A:::A              M:::::::M             M:::::::M  #
#               A:::::A                              T:::::::::::::::::::::TE::::::::::::::::::::E             A:::::A             M::::::::M           M::::::::M  #
#              A:::::::A                             T:::::TT:::::::TT:::::TEE::::::EEEEEEEEE::::E            A:::::::A            M:::::::::M         M:::::::::M  #
#             A:::::::::A                            TTTTTT  T:::::T  TTTTTT  E:::::E       EEEEEE           A:::::::::A           M::::::::::M       M::::::::::M  #
#            A:::::A:::::A                                   T:::::T          E:::::E                       A:::::A:::::A          M:::::::::::M     M:::::::::::M  #
#           A:::::A A:::::A                                  T:::::T          E::::::EEEEEEEEEE            A:::::A A:::::A         M:::::::M::::M   M::::M:::::::M  #
#          A:::::A   A:::::A         ---------------         T:::::T          E:::::::::::::::E           A:::::A   A:::::A        M::::::M M::::M M::::M M::::::M  #
#         A:::::A     A:::::A        -:::::::::::::-         T:::::T          E:::::::::::::::E          A:::::A     A:::::A       M::::::M  M::::M::::M  M::::::M  #
#        A:::::AAAAAAAAA:::::A       ---------------         T:::::T          E::::::EEEEEEEEEE         A:::::AAAAAAAAA:::::A      M::::::M   M:::::::M   M::::::M  #
#       A:::::::::::::::::::::A                              T:::::T          E:::::E                  A:::::::::::::::::::::A     M::::::M    M:::::M    M::::::M  #
#      A:::::AAAAAAAAAAAAA:::::A                             T:::::T          E:::::E       EEEEEE    A:::::AAAAAAAAAAAAA:::::A    M::::::M     MMMMM     M::::::M  #
#     A:::::A             A:::::A                          TT:::::::TT      EE::::::EEEEEEEE:::::E   A:::::A             A:::::A   M::::::M               M::::::M  #
#    A:::::A               A:::::A                         T:::::::::T      E::::::::::::::::::::E  A:::::A               A:::::A  M::::::M               M::::::M  #
#   A:::::A                 A:::::A                        T:::::::::T      E::::::::::::::::::::E A:::::A                 A:::::A M::::::M               M::::::M  #
#  AAAAAAA                   AAAAAAA                       TTTTTTTTTTT      EEEEEEEEEEEEEEEEEEEEEEAAAAAAA                   AAAAAAAMMMMMMMM               MMMMMMMM  #
#                                                                                                                                                                   #
#####################################################################################################################################################################


########################################################################################################################################################
#                                             !! THIS IS THE ONLY PART OF THE SCRIPT THAT YOU MUST EDIT !!                                             #
########################################################################################################################################################

# Mod Name      : Sound Modes
# Author        : moisesher18
# Creation date : 2026-12-27
# Version       : 1.1
# Update date   : 2026-12-27

########################################################################################################################################################
#                                                                     Mod Variables                                                                    #
########################################################################################################################################################

MODNAME="SOUND_MODES"        # MOD ENTRY NAME USED TO RECOGNIZE IF MOD IS ALREADY INSTALLED. NO SPECIAL CHARS ALLOWED EXCEPT _ (UNDERSCORE)
FANCYNAME="Sound Modes"      # MOD NAME VISIBLE DURING INSTALLATION PROCESS. ALL CHARS ALLOWED BUT SOME SPECIAL CHARS MAY CAUSE ISSUES
VERSION="1.1"                # MOD VERSION VISIBLE DURING INSTALLATION PROCESS.
AUTHOR="moisesher18"         # DEVELOPER NAME VISIBLE DURING THE INSTALLATION PROCESS. ALL CHARS ALLOWED BUT SOME SPECIAL CHARS MAY CAUSE ISSUES

#########################################################################################################################################################
#                                                       !! DO NOT EDIT ANYTHING BELOW THIS LINE !!                                                      #
#########################################################################################################################################################

#########################################################################################################################################################
#                                                                 Environment variables                                                                 #
#########################################################################################################################################################

PATH=/fs/rwdata/dev:$PATH

SCRIPT_DIR="${0%/*}"
FILES_DIR="${SCRIPT_DIR}/files/"
PATCH_DIR="${FILES_DIR}/patch"
OTHER_DIR="${FILES_DIR}/other"

DISPLAY=/fs/tmpfs/status
POPUP=/tmp/popup.txt

# FMods Tools entries
MODTOOLS="FMODS_TOOLS"
MIN_MODTOOLS_VERSION="3.3"

ROOT_QML="/fs/mp/fordhmi/qml/Root.qml"
ROTARY_QML="/fs/mp/fordhmi/imports/Hmi/Ford/Controls/RotaryController.qml"
SAVE_DIR="/fs/rwdata/fmods/mods/soundmodes"
PATCH_FILE="${PATCH_DIR}/master.patch"
UPGRADE=0

#########################################################################################################################################################
#                                                                       Functions                                                                       #
#########################################################################################################################################################

output() {
    echo "${1}" > "$DISPLAY"
    sleep "${2}"
}

progress() {
    echo "PROGRESS ${1}" > "$DISPLAY"
}

displayMessage() {
    echo "${1}" >> "$POPUP"
    utserviceutility popup "$POPUP"

    exit 0
}

installationTerminated() {
    while [ -e /fs/usb0 ]; do
        sleep 1
    done

    output "REBOOT" 3
    exit 0
}

#########################################################################################################################################################
#                                                           Check if FMods Tools are installed                                                          #
#########################################################################################################################################################

if ! grep -q "${MODTOOLS}" /fs/rwdata/dev/mods_tools.txt; then
    displayMessage "FMods Tools not found. Installation aborted."
else
    LINE=$(grep "$MODTOOLS" /fs/rwdata/dev/mods_tools.txt)
    MODS_TOOLS_VERSION=$(echo "$LINE" | awk -F'_' '{print $NF}')

    if ! awk 'BEGIN {exit !('"$MODS_TOOLS_VERSION"' >= '"$MIN_MODTOOLS_VERSION"') }'; then
        displayMessage "FMods Tools ${MIN_MODTOOLS_VERSION} or higher is required. Installation aborted."
    fi
fi

#########################################################################################################################################################
#                                                                Launch Installer Utility                                                               #
#########################################################################################################################################################

instutility &
sleep 2 # Important!! Do not remove it

output "DEV ${FANCYNAME} v${VERSION} - Developed by ${AUTHOR}" 2

#########################################################################################################################################################
#                                                           Check if Mod is already installed                                                           #
#########################################################################################################################################################

progress 5
output "Checking if ${FANCYNAME} is already installed..." 2

if grep -q "${MODNAME}" /fs/mp/etc/installed_mods.txt; then
    UPGRADE=1
    output "Upgrading ${FANCYNAME}..." 2
fi

#########################################################################################################################################################
#                                                          Check if patch can be applied safely                                                         #
#########################################################################################################################################################

progress 10
output "Checking if System can be patched safely..." 3

if [ "${UPGRADE}" = "1" ]; then
    if [ ! -f "${ROOT_QML}.orig" ] || [ ! -f "${ROTARY_QML}.orig" ]; then
        output "ERROR Unable to upgrade. Original files are missing." 1
        installationTerminated
    fi
else
    if grep -q 'soundmodemod' "${ROOT_QML}"; then
        output "ERROR Root.qml is already patched by Sound Modes." 1
        installationTerminated
    fi

    if grep -q 'ecosportmod' "${ROOT_QML}"; then
        PATCH_FILE="${PATCH_DIR}/master_ecosport.patch"
    fi

    if ! patch -l --dry-run -p0 < "${PATCH_FILE}" > "${SCRIPT_DIR}"/patch.log; then
        output "ERROR Unable to apply Patch! Unsupported Build, or files were patched by another mod" 1
        installationTerminated
    fi
fi

#########################################################################################################################################################
#                                                                    Remount FS as RW                                                                   #
#########################################################################################################################################################

progress 15
output "Setting RW permissions to FS..." 1

remount_rw.sh
sleep 1

#########################################################################################################################################################
#                                                                   Copying new File                                                                    #
#########################################################################################################################################################

progress 30
output "Copying new files..." 1

if [ "${UPGRADE}" = "1" ]; then
    cp "${ROOT_QML}.orig" "${ROOT_QML}"
    cp "${ROTARY_QML}.orig" "${ROTARY_QML}"
    rm -f "${ROOT_QML}.orig" "${ROTARY_QML}.orig"
    if grep -q 'ecosportmod' "${ROOT_QML}"; then
        PATCH_FILE="${PATCH_DIR}/master_ecosport.patch"
    else
        PATCH_FILE="${PATCH_DIR}/master.patch"
    fi
    if ! patch -l --dry-run -p0 < "${PATCH_FILE}" > "${SCRIPT_DIR}"/patch.log; then
        output "ERROR Unable to apply Patch after restore." 1
        remount_ro.sh
        installationTerminated
    fi
fi

mkdir -p /fs/mp/fordhmi/qml/soundmodemod
cp "${OTHER_DIR}"/soundmodemod/SoundModeMod.qml /fs/mp/fordhmi/qml/soundmodemod/
cp "${OTHER_DIR}"/soundmodemod/qmldir /fs/mp/fordhmi/qml/soundmodemod/
mkdir -p "${SAVE_DIR}"
if [ -f "${ROOT_QML}.orig" ] && [ "${UPGRADE}" != "1" ]; then
    cp "${ROOT_QML}.orig" "${SAVE_DIR}/Root.qml.orig.prev"
fi

#########################################################################################################################################################
#   Apply Patch and add Mod entry                                                                                                                       #
#########################################################################################################################################################

progress 50
output "Applying patch..." 3

patch -l -b -p0 < "${PATCH_FILE}"

progress 75
output "Adding mod entry..." 2
if ! grep -q "${MODNAME}" /fs/mp/etc/installed_mods.txt; then
    echo "${MODNAME}" >> /fs/mp/etc/installed_mods.txt
fi

#########################################################################################################################################################
#                                                                   Remount FS as RO                                                                    #
#########################################################################################################################################################

progress 80
output "Setting RO permissions to FS..." 1
remount_ro.sh
sync
sync
sync

#########################################################################################################################################################
#                                                           Display success image and reboot                                                            #
#########################################################################################################################################################

progress 100
output "Installation completed. Please remove the USB stick to reboot." 1
installationTerminated
