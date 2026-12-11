# Patch applied to Eigen 3.4.0 on Windows (run with `cmake -P` from the Eigen
# source dir).
#
# When nvcc compiles device code, Eigen pulls math functions from the global
# namespace (`using ::arg;`). The MSVC STL only declares arg() inside namespace
# std, so this fails with: the global scope has no "arg". Use std::arg instead,
# as Eigen already does for HIP.
set(file "Eigen/src/Core/MathFunctions.h")
file(READ "${file}" content)
string(REPLACE "    EIGEN_USING_STD(arg);\n    #endif\n    return static_cast<RealScalar>(arg(x));"
               "    using std::arg;\n    #endif\n    return static_cast<RealScalar>(arg(x));"
               patched "${content}")
if(patched STREQUAL content)
  string(FIND "${content}" "    using std::arg;\n    #endif\n    return static_cast<RealScalar>(arg(x));" already)
  if(already EQUAL -1)
    message(FATAL_ERROR "eigen_fix_msvc_cuda_arg: pattern not found in ${file}")
  endif()
else()
  file(WRITE "${file}" "${patched}")
endif()
