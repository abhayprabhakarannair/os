cmake_minimum_required(VERSION 3.21)
project(omde-logind LANGUAGES CXX)

find_package(Qt6 6.5 REQUIRED COMPONENTS DBus Qml)
qt_standard_project_setup(REQUIRES 6.5)
include(GNUInstallDirs)

qt_add_qml_module(omde-logind
	URI OMDE.Logind
	VERSION 1.0
	PLUGIN_TARGET omde-logind
	OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/OMDE/Logind"
	SOURCES logind.cpp logind.hpp
)
target_link_libraries(omde-logind PRIVATE Qt6::DBus Qt6::Qml)

set(OMDE_QML_DIR "${CMAKE_INSTALL_LIBDIR}/qt-6/qml" CACHE PATH "QML import directory")
set(module_dir "${OMDE_QML_DIR}/OMDE/Logind")
install(TARGETS omde-logind LIBRARY DESTINATION "${module_dir}")
install(FILES
	"${CMAKE_CURRENT_BINARY_DIR}/OMDE/Logind/qmldir"
	"${CMAKE_CURRENT_BINARY_DIR}/OMDE/Logind/omde-logind.qmltypes"
	DESTINATION "${module_dir}"
)
