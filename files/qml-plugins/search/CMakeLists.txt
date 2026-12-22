cmake_minimum_required(VERSION 3.21)
project(shell-search LANGUAGES CXX)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Qml Test)
find_package(Threads REQUIRED)
qt_standard_project_setup(REQUIRES 6.5)
include(GNUInstallDirs)

if(SEARCH_CORE_LIB)
	add_library(search-core STATIC IMPORTED GLOBAL)
	set_target_properties(search-core PROPERTIES
		IMPORTED_LOCATION "${SEARCH_CORE_LIB}"
	)
else()
	find_program(CARGO_EXECUTABLE cargo REQUIRED)
	set(cargo_target_dir "${CMAKE_CURRENT_BINARY_DIR}/cargo")
	set(core_lib "${cargo_target_dir}/release/libomde_search_core.a")
	add_custom_command(
		OUTPUT "${core_lib}"
		COMMAND "${CMAKE_COMMAND}" -E env
			"CARGO_HOME=${CMAKE_CURRENT_BINARY_DIR}/cargo-home"
			"CARGO_TARGET_DIR=${cargo_target_dir}"
			"${CARGO_EXECUTABLE}" build --release --locked
			--manifest-path "${CMAKE_CURRENT_SOURCE_DIR}/core/Cargo.toml"
		DEPENDS
			core/Cargo.toml
			core/Cargo.lock
			core/src/lib.rs
		COMMENT "Building the Rust search core"
		VERBATIM
	)
	add_custom_target(search-core-build DEPENDS "${core_lib}")
	add_library(search-core STATIC IMPORTED GLOBAL)
	set_target_properties(search-core PROPERTIES IMPORTED_LOCATION "${core_lib}")
endif()

set(search_sources
	searchcore.h
	searchindex.cpp
	searchindex.hpp
)

qt_add_qml_module(shell-search
	URI Shell.Search
	VERSION 1.0
	PLUGIN_TARGET shell-search
	OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/Shell/Search"
	SOURCES ${search_sources}
)
target_link_libraries(shell-search PRIVATE
	Qt6::Core Qt6::Qml
	search-core Threads::Threads ${CMAKE_DL_LIBS} m
)

if(TARGET search-core-build)
	add_dependencies(shell-search search-core-build)
endif()

set(QML_INSTALL_DIR "${CMAKE_INSTALL_LIBDIR}/qt-6/qml" CACHE PATH "QML import directory")
set(module_dir "${QML_INSTALL_DIR}/Shell/Search")
install(TARGETS shell-search LIBRARY DESTINATION "${module_dir}")
install(FILES
	"${CMAKE_CURRENT_BINARY_DIR}/Shell/Search/qmldir"
	"${CMAKE_CURRENT_BINARY_DIR}/Shell/Search/shell-search.qmltypes"
	DESTINATION "${module_dir}"
)

enable_testing()
qt_add_executable(shell-search-test
	tests/tst_search.cpp
	${search_sources}
)
target_include_directories(shell-search-test PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
target_compile_definitions(shell-search-test PRIVATE
	SHELL_SEARCH_IMPORT_PATH="${CMAKE_CURRENT_BINARY_DIR}"
	QT_QML_IMPORT_DIR="${QML_INSTALL_DIR}"
)
target_link_libraries(shell-search-test PRIVATE
	Qt6::Core Qt6::Qml Qt6::Test
	search-core Threads::Threads ${CMAKE_DL_LIBS} m
)
if(TARGET search-core-build)
	add_dependencies(shell-search-test search-core-build)
endif()
add_dependencies(shell-search-test shell-search)
add_test(NAME shell-search-test COMMAND shell-search-test)
