if(USE_SYSTEM_EIGEN)
  find_package(Eigen3 REQUIRED)
  add_library(nvblox_eigen INTERFACE)
  target_include_directories(nvblox_eigen SYSTEM
                             INTERFACE ${EIGEN3_INCLUDE_DIR})
else()
  include(ExternalProject)

  # Eigen 3.4.0 uses ::arg in CUDA device code, which the MSVC STL lacks.
  if(MSVC)
    set(eigen_patch_command
        ${CMAKE_COMMAND} -P
        ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/eigen/eigen_fix_msvc_cuda_arg.cmake)
  else()
    set(eigen_patch_command "")
  endif()

  ExternalProject_Add(
    ext_eigen
    PREFIX eigen
    URL https://gitlab.com/libeigen/eigen/-/archive/3.4.0/eigen-3.4.0.tar.gz
    UPDATE_COMMAND ""
    PATCH_COMMAND ${eigen_patch_command}
    CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=<INSTALL_DIR>)

  add_library(nvblox_eigen INTERFACE)

  target_include_directories(
    nvblox_eigen SYSTEM
    INTERFACE
      $<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}/eigen/include/eigen3/>
      $<INSTALL_INTERFACE:include/eigen3>)
  add_dependencies(nvblox_eigen ext_eigen)
endif()
