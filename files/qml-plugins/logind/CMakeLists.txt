cmake_minimum_required(VERSION 3.21)
project(shell-logind LANGUAGES CXX)

find_package(Qt6 6.5 REQUIRED COMPONENTS DBus Qml)
qt_standard_project_setup(REQUIRES 6.5)
include(GNUInstallDirs)

qt_add_qml_module(shell-logind
	URI Shell.Logind
	VERSION 1.0
	PLUGIN_TARGET shell-logind
	OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/Shell/Logind"
	SOURCES logind.cpp logind.hpp
)
target_link_libraries(shell-logind PRIVATE Qt6::DBus Qt6::Qml)

set(QML_INSTALL_DIR "${CMAKE_INSTALL_LIBDIR}/qt-6/qml" CACHE PATH "QML import directory")
set(module_dir "${QML_INSTALL_DIR}/Shell/Logind")
install(TARGETS shell-logind LIBRARY DESTINATION "${module_dir}")
install(FILES
	"${CMAKE_CURRENT_BINARY_DIR}/Shell/Logind/qmldir"
	"${CMAKE_CURRENT_BINARY_DIR}/Shell/Logind/shell-logind.qmltypes"
	DESTINATION "${module_dir}"
)
