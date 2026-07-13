cmake_minimum_required(VERSION 3.16)

set(PROJECT "Snake")
project(${PROJECT} LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)

find_package(Qt6 COMPONENTS Quick REQUIRED)
find_package(Qt6 COMPONENTS Widgets REQUIRED)

qt_add_executable(${PROJECT}
    Main.cpp
)

qt_add_qml_module(${PROJECT}
    URI ${PROJECT}
    VERSION 1.0
    RESOURCE_PREFIX /
    QML_FILES main.qml
)

set_target_properties(${PROJECT} PROPERTIES
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(${PROJECT}
    PRIVATE Qt6::Quick
    PRIVATE Qt6::Widgets
)

install(TARGETS ${PROJECT}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR})
