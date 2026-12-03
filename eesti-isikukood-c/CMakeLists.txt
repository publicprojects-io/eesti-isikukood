# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(eesti_isikukood LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(eesti_isikukood STATIC src/eesti_isikukood.c)
target_include_directories(eesti_isikukood PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(eesti_isikukood PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_eesti_isikukood tests/test_eesti_isikukood.c)
  target_link_libraries(test_eesti_isikukood PRIVATE eesti_isikukood)
  if(NOT MSVC)
    target_compile_options(test_eesti_isikukood PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_eesti_isikukood COMMAND test_eesti_isikukood)
endif()
