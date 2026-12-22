#!/usr/bin/env bash
set -euo pipefail

qt=$(rpm -q --qf '%{VERSION}' qt6-qtdeclarative)
dnf -y install --setopt=install_weak_deps=False \
  "qt6-qtbase-devel-${qt}" "qt6-qtdeclarative-devel-${qt}"

for module in logind search; do
  cmake -S "/tmp/files/qml-plugins/${module}" -B "/tmp/build-${module}" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DQML_INSTALL_DIR=/usr/lib64/qt6/qml
  cmake --build "/tmp/build-${module}"
  ctest --test-dir "/tmp/build-${module}" --output-on-failure --no-tests=error
  DESTDIR=/out cmake --install "/tmp/build-${module}"
done
