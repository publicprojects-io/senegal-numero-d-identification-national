# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(senegal_numero_d_identification_national LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(senegal_numero_d_identification_national STATIC src/senegal_numero_d_identification_national.c)
target_include_directories(senegal_numero_d_identification_national PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(senegal_numero_d_identification_national PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_senegal_numero_d_identification_national tests/test_senegal_numero_d_identification_national.c)
  target_link_libraries(test_senegal_numero_d_identification_national PRIVATE senegal_numero_d_identification_national)
  if(NOT MSVC)
    target_compile_options(test_senegal_numero_d_identification_national PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_senegal_numero_d_identification_national COMMAND test_senegal_numero_d_identification_national)
endif()
