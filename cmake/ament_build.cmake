#---- Add the subdirectory cmake ----
set(CMAKE_CONFIG_PATH ${CMAKE_MODULE_PATH}  "${PROJECT_SOURCE_DIR}/cmake")
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CONFIG_PATH}")

find_package(ament_index_cpp REQUIRED)

set(BTCPP_EXTRA_INCLUDE_DIRS ${ZeroMQ_INCLUDE_DIRS}
                             ${SQLite3_INCLUDE_DIRS})

set( BTCPP_EXTRA_LIBRARIES
    $<BUILD_INTERFACE:ament_index_cpp::ament_index_cpp>
    $<BUILD_INTERFACE:${ZeroMQ_LIBRARIES}>
    $<BUILD_INTERFACE:${SQLite3_LIBRARIES}>
)

ament_export_dependencies(ament_index_cpp)
if(NOT USE_VENDORED_JSON)
    ament_export_dependencies(nlohmann_json)
endif()
if(NOT USE_VENDORED_MAGIC_ENUM)
    ament_export_dependencies(magic_enum)
endif()

# The ROS build farm (bloom/debhelper) configures with
# -DCMAKE_INSTALL_LIBDIR=lib/<multiarch-triplet>, but ament tooling
# (ament_export_libraries lookup, LD_LIBRARY_PATH environment hooks)
# only supports libraries installed to $prefix/lib. These plain set()
# calls intentionally shadow the GNUInstallDirs-based cache variables
# defined in the top-level CMakeLists.txt (see issue #1175).
set(BTCPP_LIB_DESTINATION lib)
set(BTCPP_INCLUDE_DESTINATION include)
set(BTCPP_BIN_DESTINATION bin)

# Headers install under a package-scoped root so this fork can coexist with
# upstream behaviortree_cpp on the same system (moveit_pro#20928). The exported
# include dir below points consumers at the scoped root, so source code keeps
# using #include "behaviortree_cpp/..." unchanged.
set( BTCPP_INCLUDE_DESTINATION include/${PROJECT_NAME} )

mark_as_advanced(
    BTCPP_EXTRA_LIBRARIES
    BTCPP_EXTRA_INCLUDE_DIRS
    BTCPP_LIB_DESTINATION
    BTCPP_INCLUDE_DESTINATION
    BTCPP_BIN_DESTINATION )

macro(export_btcpp_package)
    ament_export_include_directories(${BTCPP_INCLUDE_DESTINATION})
    ament_export_libraries(${BTCPP_LIBRARY})
    ament_export_targets(${BTCPP_LIBRARY}Targets)
    ament_package()
endmacro()
