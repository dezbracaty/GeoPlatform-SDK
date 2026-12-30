/*!
\qmltype SyntaxHighlighter
\inqmlmodule SmoothUI.impl
\brief A QML syntax highlighter interface.

Provides a QML-accessible syntax highlighter wrapping the
C++ SyntaxHighlighterImpl. Supports custom TextCharFormat
children for defining highlighting rules.
*/
import QtQuick
import SmoothUI.impl

Objects {
    id: control
    //! \brief List of TextCharFormat highlighting rules.
    default property list<TextCharFormat> children
    //! \brief The QQuickTextDocument to apply highlighting to.
    property alias textDocument: syntax_highlighter_impl.textDocument
    //! \brief Emitted when a text block is highlighted, with the block text.
    signal highlightBlockChanged(var text)
    SyntaxHighlighterImpl {
        id: syntax_highlighter_impl
        onHighlightBlockChanged: (text)=>{control.highlightBlockChanged(text)}
    }
    function setFormat(start,count,format){
        syntax_highlighter_impl.setFormat(start,count,format)
    }
}
