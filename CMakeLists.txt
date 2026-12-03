cmake_minimum_required(VERSION 3.10)
project(play)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# # #使用release o2
set(CMAKE_BUILD_TYPE "Release")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O2 -Wall")

list(APPEND CMAKE_PREFIX_PATH "${PROJECT_SOURCE_DIR}/3rd/install")
find_package(OpenCV REQUIRED)
find_package(Eigen3 REQUIRED)
find_package(osqp REQUIRED)
find_package(OsqpEigen REQUIRED)
include_directories(
    ${OpenCV_INCLUDE_DIRS}
    ${PROJECT_SOURCE_DIR}/include
)
add_executable(play
    main.cpp
    ./src/YAstar/yastar.cpp
    ./src/YAstar/kinodynamicAstar.cpp
    ./src/MinimumSnapOsqp/minimumSnap.cpp
    ./src/MinimumSnapOsqp/sfcSquare.cpp
)

target_compile_definitions(play PRIVATE PLAY_MAP_PATH="${PROJECT_SOURCE_DIR}/images/rmuc2025.png")
target_link_libraries(play
    ${OpenCV_LIBS}
    ${EIGEN3_LIBRARIES}
    OsqpEigen::OsqpEigen
)
