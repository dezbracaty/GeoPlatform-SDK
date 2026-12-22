pragma Singleton

import QtQuick

/*!
    \qmltype Typography
    \inqmlmodule SmoothUI.Controls
    \brief Singleton providing Fluent Design typography presets
*/

QtObject {
    //! \brief Display font (62px, DemiBold)
    readonly property font display: Qt.font({pixelSize : 62, weight: Font.DemiBold})
    //! \brief Large title font (37px, DemiBold)
    readonly property font titleLarge: Qt.font({pixelSize : 37, weight: Font.DemiBold})
    //! \brief Title font (22px, DemiBold)
    readonly property font title: Qt.font({pixelSize : Theme.pageTitleFontSize, weight: Font.DemiBold})
    //! \brief Subtitle font (16px, DemiBold)
    readonly property font subtitle: Qt.font({pixelSize : Theme.panelTitleFontSize, weight: Font.DemiBold})
    //! \brief Body large font (17px, Normal)
    readonly property font bodyLarge: Qt.font({pixelSize : 17, weight: Font.Normal})
    //! \brief Body strong font (14px, DemiBold)
    readonly property font bodyStrong: Qt.font({pixelSize : Theme.bodyFontSize, weight: Font.DemiBold})
    //! \brief Body font (14px, Normal)
    readonly property font body: Qt.font({pixelSize : Theme.bodyFontSize, weight: Font.Normal})
    //! \brief Caption font (12px, Normal)
    readonly property font caption: Qt.font({pixelSize : Theme.captionFontSize, weight: Font.Normal})
}
