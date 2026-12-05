cmake_minimum_required(VERSION 3.20)
project(krystalos-bottom-corners LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(BUILD_SHARED_LIBS ON)

# Set up Qt before KWin's package config so Qt's versionless helpers know the
# project is Qt 6. ECM/KWin do this for in-tree plugins, but not for an
# out-of-tree effect loaded straight into the running compositor.
include(GNUInstallDirs)

find_package(Qt6 6.11 REQUIRED COMPONENTS Core Gui Quick Widgets DBus)
find_package(KWin REQUIRED COMPONENTS kwin)
find_package(KF6CoreAddons REQUIRED)

set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/plugins")
set(KDE_INSTALL_PLUGINDIR "${CMAKE_INSTALL_LIBDIR}/qt6/plugins")

kcoreaddons_add_plugin(krystalosbottomcorners
    SOURCES plugin.cpp
    INSTALL_NAMESPACE "kwin/effects/plugins"
)
target_link_libraries(krystalosbottomcorners PRIVATE
    Qt6::Core
    KWin::kwin
    KF6::CoreAddons
)

# moc embeds metadata.json into the plugin but does not track it as a source
# dependency. Make metadata edits rebuild the plugin.
set_property(SOURCE plugin.cpp APPEND PROPERTY OBJECT_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/metadata.json")
