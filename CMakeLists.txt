cmake_minimum_required(VERSION 3.21)

project(SwitchLinux VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.4 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.4)

qt_add_executable(switch-linux
    src/main.cpp
)

qt_add_qml_module(switch-linux
    URI SwitchLinux
    VERSION 1.0
    QML_FILES
        qml/Main.qml
)

target_link_libraries(switch-linux
    PRIVATE Qt6::Quick
)

install(TARGETS switch-linux
    RUNTIME DESTINATION bin
)
