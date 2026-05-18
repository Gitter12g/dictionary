cmake_minimum_required(VERSION 3.16)

project(dict VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(QT_QML_GENERATE_QMLLS_INI ON)

find_package(Qt6 REQUIRED COMPONENTS Quick Network Widgets)

qt_standard_project_setup(REQUIRES 6.8)

set(ICON_OUTPUT "${CMAKE_CURRENT_SOURCE_DIR}/assets/icon.png")

find_package(Python3 QUIET)
if(Python3_FOUND)
    execute_process(
        COMMAND "${Python3_EXECUTABLE}" "${CMAKE_CURRENT_SOURCE_DIR}/generate_icon.py"
        WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
        RESULT_VARIABLE _gen_result
    )
    if(NOT _gen_result EQUAL 0)
        message(WARNING "Icon generation failed, using fallback")
    endif()
endif()

qt_add_executable(appdict
    main.cpp
    app.rc
    src/settingsmanager.h
    src/settingsmanager.cpp
    src/translator.h
    src/translator.cpp
    src/hotkeymanager.h
    src/hotkeymanager.cpp
    src/desktoppanel.h
    src/desktoppanel.cpp
)

qt_add_resources(appdict "app_icons"
    PREFIX "/"
    BASE "${CMAKE_CURRENT_SOURCE_DIR}"
    FILES "assets/icon.png"
)

qt_add_qml_module(appdict
    URI dict
    QML_FILES
        qml/Main.qml
        qml/DesktopWidget.qml
        qml/SettingsWindow.qml
        qml/ModernButton.qml
)

set_target_properties(appdict PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_include_directories(appdict PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)

target_link_libraries(appdict
    PRIVATE Qt6::Quick
    PRIVATE Qt6::Network
    PRIVATE Qt6::Widgets
)

install(TARGETS appdict
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
