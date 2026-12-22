cmake_minimum_required(VERSION 3.20)

project(CircularMotion LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(SDL3 REQUIRED)

add_executable(circular_motion
    src/main.cpp
)

target_link_libraries(circular_motion PRIVATE SDL3::SDL3)

