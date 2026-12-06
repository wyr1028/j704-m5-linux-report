import QtQuick
import QtQuick.Window
Window {
 visible: true; x: 1800; y: 180; width: 800; height: 600
 title: "DCP continuous motion probe"
 color: "#182030"
 Rectangle { anchors.centerIn: parent; width: 320; height: 12; color: "#88ddff"
 RotationAnimator on rotation { from: 0; to: 360; duration: 1600; loops: Animation.Infinite }
 }
}
