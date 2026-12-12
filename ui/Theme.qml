pragma Singleton
import QtQuick

QtObject {
    // ----------------------------------------------------
    // Theme & View Mode State
    // ----------------------------------------------------
    property bool isDarkMode: true
    property bool isTableView: false

    function toggleTheme() {
        isDarkMode = !isDarkMode
    }

    function toggleViewMode() {
        isTableView = !isTableView
    }

    // ----------------------------------------------------
    // Typography
    // ----------------------------------------------------
    readonly property string fontFamily: "Segoe UI Variable Text, Segoe UI, sans-serif"
    readonly property string fontFamilyDisplay: "Segoe UI Variable Display, Segoe UI, sans-serif"
    readonly property string fontFamilyMono: "Cascadia Code, Consolas, monospace"

    // ----------------------------------------------------
    // Spacing Scale
    // ----------------------------------------------------
    readonly property int space2: 2
    readonly property int space4: 4
    readonly property int space6: 6
    readonly property int space8: 8
    readonly property int space12: 12
    readonly property int space16: 16
    readonly property int space20: 20
    readonly property int space24: 24
    readonly property int space32: 32

    // ----------------------------------------------------
    // Border Radii
    // ----------------------------------------------------
    readonly property int radiusXs: 5
    readonly property int radiusSm: 8
    readonly property int radiusMd: 12
    readonly property int radiusLg: 16
    readonly property int radiusPill: 9999

    // ----------------------------------------------------
    // Monochrome Surfaces (Neutral Zinc)
    // ----------------------------------------------------
    readonly property color bgApp: isDarkMode ? "#09090B" : "#F4F4F5"
    readonly property color bgSurface: isDarkMode ? "#111113" : "#FFFFFF"
    readonly property color bgCard: isDarkMode ? "#18181B" : "#FFFFFF"
    readonly property color bgCardHover: isDarkMode ? "#1F1F23" : "#FAFAFA"
    readonly property color bgInput: isDarkMode ? "#0E0E10" : "#F4F4F5"
    readonly property color bgHover: isDarkMode ? "#27272A" : "#E4E4E7"
    readonly property color bgActive: isDarkMode ? "#2E2E32" : "#D4D4D8"

    // ----------------------------------------------------
    // Monochrome Hairline Borders
    // ----------------------------------------------------
    readonly property color borderSubtle: isDarkMode ? "#222226" : "#E4E4E7"
    readonly property color borderDefault: isDarkMode ? "#2E2E33" : "#D4D4D8"
    readonly property color borderHover: isDarkMode ? "#52525B" : "#A1A1AA"
    readonly property color borderFocus: isDarkMode ? "#E4E4E7" : "#18181B"

    // ----------------------------------------------------
    // Monochrome Typography
    // ----------------------------------------------------
    readonly property color textPrimary: isDarkMode ? "#F4F4F5" : "#09090B"
    readonly property color textSecondary: isDarkMode ? "#A1A1AA" : "#52525B"
    readonly property color textMuted: isDarkMode ? "#71717A" : "#A1A1AA"
    readonly property color textDisabled: isDarkMode ? "#52525B" : "#D4D4D8"

    // ----------------------------------------------------
    // Monochrome Primary Accent (High-Contrast)
    // ----------------------------------------------------
    readonly property color primary: isDarkMode ? "#F4F4F5" : "#18181B"
    readonly property color primaryHover: isDarkMode ? "#FFFFFF" : "#27272A"
    readonly property color primaryPressed: isDarkMode ? "#D4D4D8" : "#3F3F46"
    readonly property color primarySurface: isDarkMode ? "#1E1E22" : "#F4F4F5"
    readonly property color primaryBorder: isDarkMode ? "#3F3F46" : "#E4E4E7"
    readonly property color primaryText: isDarkMode ? "#09090B" : "#FFFFFF"

    // ----------------------------------------------------
    // Monochrome State Tokens
    // ----------------------------------------------------
    readonly property color success: isDarkMode ? "#E4E4E7" : "#18181B"
    readonly property color successSurface: isDarkMode ? "#1F1F23" : "#F4F4F5"
    readonly property color successBorder: isDarkMode ? "#3F3F46" : "#D4D4D8"

    readonly property color warning: isDarkMode ? "#F4F4F5" : "#18181B"
    readonly property color warningSurface: isDarkMode ? "#27272A" : "#F4F4F5"
    readonly property color warningBorder: isDarkMode ? "#52525B" : "#A1A1AA"

    readonly property color info: isDarkMode ? "#F4F4F5" : "#18181B"
    readonly property color infoSurface: isDarkMode ? "#27272A" : "#F4F4F5"
    readonly property color infoBorder: isDarkMode ? "#52525B" : "#A1A1AA"

    readonly property color danger: isDarkMode ? "#A1A1AA" : "#52525B"
    readonly property color dangerSurface: isDarkMode ? "#18181B" : "#F4F4F5"
    readonly property color dangerBorder: isDarkMode ? "#3F3F46" : "#D4D4D8"
    readonly property color dangerText: isDarkMode ? "#A1A1AA" : "#52525B"
}
