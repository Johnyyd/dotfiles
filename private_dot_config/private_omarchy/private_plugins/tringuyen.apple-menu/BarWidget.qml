import QtQuick
import qs.Ui

// The macOS menu-bar apple: opens the same Omarchy menu as the stock button,
// with the Apple glyph that Nerd Fonts carries at U+F179.
BarWidget {
  id: root
  moduleName: "tringuyen.apple-menu"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\uf179"
    fontFamily: "JetBrainsMono Nerd Font"
    fontSize: 15

    onPressed: function(button) {
      if (!root.bar) return
      if (button === Qt.RightButton) root.bar.run("xdg-terminal-exec")
      else root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
    }
  }
}
