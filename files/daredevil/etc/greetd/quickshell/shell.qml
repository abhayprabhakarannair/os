pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Greetd

ShellRoot {
  id: root

  readonly property color background: "#191724"
  readonly property color surface: "#26233a"
  readonly property color foreground: "#e0def4"
  readonly property color muted: "#6e6a86"
  readonly property color accent: "#c4a7e7"
  readonly property color error: "#eb6f92"
  readonly property string font: "Inter"
  readonly property string iconFont: "Symbols Nerd Font"

  property string password: ""
  property string message: ""
  property bool failed: false

  function authenticate() {
    if (Greetd.state != GreetdState.Inactive || users.current === "")
      return;
    root.message = "";
    root.failed = false;
    Greetd.createSession(users.current);
  }

  Connections {
    target: Greetd

    function onAuthMessage(message, error, responseRequired, echoResponse) {
      if (responseRequired) {
        Greetd.respond(root.password);
        root.password = "";
      } else {
        root.message = message;
        root.failed = error;
      }
    }

    function onAuthFailure(message) {
      root.password = "";
      root.message = message;
      root.failed = true;
      Greetd.cancelSession();
    }

    function onError(error) {
      root.message = error;
      root.failed = true;
      Greetd.cancelSession();
    }

    function onReadyToLaunch() {
      lock.locked = false;
      Greetd.launch(["mango"], ["XDG_CURRENT_DESKTOP=mango", "XDG_SESSION_DESKTOP=mango", "XDG_SESSION_TYPE=wayland"]);
    }
  }

  Process {
    id: users

    property list<string> names: []
    property int index: 0
    readonly property string current: names[index] ?? ""

    function next() {
      if (names.length > 0)
        index = (index + 1) % names.length;
    }

    command: ["awk", "-F:", "$3 >= 1000 && $3 < 60000 { print $1 }", "/etc/passwd"]
    running: true

    stdout: SplitParser {
      onRead: data => users.names.push(data)
    }
  }

  WlSessionLock {
    id: lock

    readonly property bool busy: Greetd.state != GreetdState.Inactive

    locked: true

    WlSessionLockSurface {
      color: root.background

      Text {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 32
        color: root.muted
        font.family: root.font
        font.pointSize: 14
        text: Qt.formatDateTime(clock.date, "dddd, d MMMM  HH:mm")

        SystemClock {
          id: clock

          precision: SystemClock.Minutes
        }
      }

      ColumnLayout {
        anchors.centerIn: parent
        spacing: 24

        Text {
          Layout.alignment: Qt.AlignHCenter
          color: root.foreground
          font.family: root.font
          font.pointSize: 32
          font.weight: Font.Medium
          text: users.current

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            enabled: !lock.busy && users.names.length > 1

            onClicked: users.next()
          }
        }

        Rectangle {
          Layout.alignment: Qt.AlignHCenter
          color: root.surface
          implicitHeight: 48
          implicitWidth: 360
          radius: height / 2

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 8
            spacing: 8

            TextInput {
              id: input

              Layout.fillWidth: true
              clip: true
              color: root.foreground
              echoMode: TextInput.Password
              focus: true
              font.family: root.font
              font.pointSize: 14
              passwordCharacter: "•"
              readOnly: lock.busy
              selectionColor: root.accent
              text: root.password

              onAccepted: root.authenticate()
              onTextEdited: root.password = text

              Text {
                anchors.verticalCenter: parent.verticalCenter
                color: root.muted
                font: input.font
                text: "Password"
                visible: input.text === ""
              }
            }

            Text {
              color: root.failed ? root.error : root.accent
              font.family: root.iconFont
              font.pointSize: 16
              text: lock.busy ? "\u{f033e}" : "\u{f0142}"

              MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                cursorShape: Qt.PointingHandCursor

                onClicked: root.authenticate()
              }
            }
          }
        }

        Text {
          Layout.alignment: Qt.AlignHCenter
          Layout.maximumWidth: 360
          color: root.failed ? root.error : root.muted
          font.family: root.font
          font.pointSize: 11
          horizontalAlignment: Text.AlignHCenter
          text: root.message
          visible: text !== ""
          wrapMode: Text.Wrap
        }
      }

      RowLayout {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 32
        spacing: 24

        Repeater {
          model: [
            { icon: "\u{f04b2}", command: ["systemctl", "suspend"] },
            { icon: "\u{f0709}", command: ["systemctl", "reboot"] },
            { icon: "\u{f0425}", command: ["systemctl", "poweroff"] }
          ]

          Text {
            required property var modelData

            color: action.containsMouse ? root.accent : root.muted
            font.family: root.iconFont
            font.pointSize: 18
            text: modelData.icon

            MouseArea {
              id: action

              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              hoverEnabled: true

              onClicked: Quickshell.execDetached(parent.modelData.command)
            }
          }
        }
      }
    }
  }
}
