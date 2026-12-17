cmake_minimum_required(VERSION 3.16)

project(senegal_numero_d_identification_national
  VERSION 0.1.0
  DESCRIPTION "Validate the National Identification Number (NIN) of Senegal"
  HOMEPAGE_URL "https://github.com/publicprojects-io/senegal-numero-d-identification-national/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::senegal_numero_d_identification_national to get the include path and C++17.
add_library(senegal_numero_d_identification_national INTERFACE)
add_library(publicprojects::senegal_numero_d_identification_national ALIAS senegal_numero_d_identification_national)
target_include_directories(senegal_numero_d_identification_national INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(senegal_numero_d_identification_national INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(senegal_numero_d_identification_national CONFIG REQUIRED) provides publicprojects::senegal_numero_d_identification_national.
install(TARGETS senegal_numero_d_identification_national EXPORT senegal_numero_d_identification_national-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT senegal_numero_d_identification_national-targets
  FILE senegal_numero_d_identification_nationalConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/senegal_numero_d_identification_national)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_senegal_numero_d_identification_national tests/test_senegal_numero_d_identification_national.cpp tests/second_unit.cpp)
    target_link_libraries(test_senegal_numero_d_identification_national PRIVATE publicprojects::senegal_numero_d_identification_national)
    set_target_properties(test_senegal_numero_d_identification_national PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_senegal_numero_d_identification_national PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_senegal_numero_d_identification_national PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_senegal_numero_d_identification_national COMMAND test_senegal_numero_d_identification_national)
  endif()
endif()
