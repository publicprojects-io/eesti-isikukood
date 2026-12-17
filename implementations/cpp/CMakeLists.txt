cmake_minimum_required(VERSION 3.16)

project(eesti_isikukood
  VERSION 0.1.1
  DESCRIPTION "Validate the Personal Identification Code (IK) of Estonia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/eesti-isikukood/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::eesti_isikukood to get the include path and C++17.
add_library(eesti_isikukood INTERFACE)
add_library(publicprojects::eesti_isikukood ALIAS eesti_isikukood)
target_include_directories(eesti_isikukood INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(eesti_isikukood INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(eesti_isikukood CONFIG REQUIRED) provides publicprojects::eesti_isikukood.
install(TARGETS eesti_isikukood EXPORT eesti_isikukood-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT eesti_isikukood-targets
  FILE eesti_isikukoodConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/eesti_isikukood)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_eesti_isikukood tests/test_eesti_isikukood.cpp tests/second_unit.cpp)
    target_link_libraries(test_eesti_isikukood PRIVATE publicprojects::eesti_isikukood)
    set_target_properties(test_eesti_isikukood PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_eesti_isikukood PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_eesti_isikukood PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_eesti_isikukood COMMAND test_eesti_isikukood)
  endif()
endif()
