#!/usr/bin/env bash
set -euo pipefail

qt=$(rpm -q --qf '%{VERSION}' qt6-qtdeclarative)
dnf -y install --setopt=install_weak_deps=False \
  "qt6-qtbase-devel-${qt}" "qt6-qtdeclarative-devel-${qt}"

cmake -S /tmp/files/omde-logind -B /tmp/omde-logind -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX=/usr \
  -DOMDE_QML_DIR=/usr/lib64/qt6/qml
cmake --build /tmp/omde-logind
DESTDIR=/out cmake --install /tmp/omde-logind
