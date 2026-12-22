pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Greetd

ShellRoot {
  id: root

  readonly property color background: "#131313"
  readonly property color surface: "#1c1c1c"
  readonly property color selected: "#262626"
  readonly property color divider: "#333332"
  readonly property color border: "#9c9c9a"
  readonly property color foreground: "#c0c0be"
  readonly property color muted: "#959593"
  readonly property color error: "#fc9e90"
  readonly property string font: "BlexMono Nerd Font"
  readonly property string iconFont: "Symbols Nerd Font"

  property string password: ""
  property string message: ""
  property bool failed: false
  property string prompt: ""
  property bool echo: false
  property bool awaiting: false

  function reset() {
    root.password = "";
    root.prompt = "";
    root.echo = false;
    root.awaiting = false;
  }

  function submit() {
    if (root.awaiting) {
      root.awaiting = false;
      root.prompt = "";
      Greetd.respond(root.password);
      root.password = "";
      return;
    }
    if (Greetd.state != GreetdState.Inactive || users.current === "")
      return;
    root.message = "";
    root.failed = false;
    Greetd.createSession(users.current);
  }

  Connections {
    target: Greetd

    function onAuthMessage(message, error, responseRequired, echoResponse) {
      if (!responseRequired) {
        root.message = message;
        root.failed = error;
      } else if (root.password !== "") {
        Greetd.respond(root.password);
        root.password = "";
      } else {
        root.prompt = message.trim();
        root.echo = echoResponse;
        root.awaiting = true;
      }
    }

    function onAuthFailure(message) {
      root.reset();
      root.message = message.includes("AUTH_ERR") ? "Wrong password" : message;
      root.failed = true;
      Greetd.cancelSession();
    }

    function onError(error) {
      root.reset();
      root.message = error;
      root.failed = true;
      lock.locked = true;
      Greetd.cancelSession();
    }

    function onReadyToLaunch() {
      root.reset();
      lock.locked = false;
      Greetd.launch(["/usr/libexec/mango-session"], ["XDG_CURRENT_DESKTOP=mango", "XDG_SESSION_DESKTOP=mango", "XDG_SESSION_TYPE=wayland"]);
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

      // Ease in from the boot splash.
      NumberAnimation on contentItem.opacity {
        duration: 250
        easing.type: Easing.OutCubic
        from: 0
        to: 1
      }

      Rectangle {
        anchors.centerIn: parent
        border.color: root.border
        border.width: 1
        color: root.surface
        implicitHeight: box.implicitHeight + 2
        implicitWidth: 360

        ColumnLayout {
          id: box

          anchors.fill: parent
          anchors.margins: 1
          spacing: 0

          Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 20
            color: root.foreground
            font.family: root.font
            font.pointSize: 32
            font.weight: Font.Medium
            text: Qt.formatDateTime(clock.date, "HH:mm")

            SystemClock {
              id: clock

              precision: SystemClock.Minutes
            }
          }

          Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 20
            color: root.muted
            font.family: root.font
            font.pointSize: 11
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
          }

          Rectangle {
            Layout.fillWidth: true
            color: root.divider
            implicitHeight: 1
          }

          Rectangle {
            Layout.fillWidth: true
            color: root.selected
            implicitHeight: 40

            Text {
              anchors.fill: parent
              anchors.leftMargin: 16
              anchors.rightMargin: 16
              color: root.foreground
              elide: Text.ElideRight
              font.family: root.font
              font.pointSize: 12
              text: users.current
              verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              enabled: !lock.busy && users.names.length > 1

              onClicked: users.next()
            }
          }

          Rectangle {
            Layout.fillWidth: true
            color: root.divider
            implicitHeight: 1
          }

          RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 16
            Layout.preferredHeight: 40
            Layout.rightMargin: 16
            spacing: 8

            TextInput {
              id: input

              Layout.fillWidth: true
              clip: true
              color: root.foreground
              echoMode: root.echo ? TextInput.Normal : TextInput.Password
              focus: true
              font.family: root.font
              font.pointSize: 12
              passwordCharacter: "•"
              readOnly: lock.busy && !root.awaiting
              selectedTextColor: root.foreground
              selectionColor: root.divider
              text: root.password

              onAccepted: root.submit()
              onTextEdited: root.password = text

              Text {
                anchors.verticalCenter: parent.verticalCenter
                color: root.muted
                font: input.font
                text: root.prompt !== "" ? root.prompt : "Password"
                visible: input.text === ""
              }
            }

            Text {
              color: root.failed ? root.error : root.foreground
              font.family: root.iconFont
              font.pointSize: 14
              text: lock.busy && !root.awaiting ? "\u{f033e}" : "\u{f0142}"

              MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                cursorShape: Qt.PointingHandCursor

                onClicked: root.submit()
              }
            }
          }

          Rectangle {
            Layout.fillWidth: true
            color: root.divider
            implicitHeight: 1
            visible: notice.visible
          }

          Text {
            id: notice

            Layout.bottomMargin: 10
            Layout.fillWidth: true
            Layout.leftMargin: 16
            Layout.rightMargin: 16
            Layout.topMargin: 10
            color: root.failed ? root.error : root.muted
            font.family: root.font
            font.pointSize: 11
            text: root.message
            visible: text !== ""
            wrapMode: Text.Wrap
          }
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

            color: action.containsMouse ? root.foreground : root.muted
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
