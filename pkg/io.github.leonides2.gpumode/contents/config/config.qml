// SPDX-FileCopyrightText: 2026 diegodev9 (original author)
// SPDX-FileCopyrightText: 2026 Leonides2
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "preferences-desktop-color"
        source: "configGeneral.qml"
    }
}
