cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: hiredis (vendored in third_party/vendor/hiredis, BSD-3-Clause), compiled from source into the
# extension. Nothing to install, no runtime library to ship.
# To use another hiredis checkout set EXT_TP_HIREDIS_ROOT (CMake cache variable).
# =============================================================================

enable_language(C)  # hiredis is C; the generated project only enables C++

add_library(ext_third_party INTERFACE)
set(_EXT_TP_RUNTIME_DLLS "")

set(EXT_TP_HIREDIS_ROOT "${CMAKE_CURRENT_LIST_DIR}/vendor/hiredis" CACHE PATH "hiredis source folder (hiredis.h, hiredis.c, ...)")
message(STATUS "[third_party] EXT_TP_HIREDIS_ROOT = ${EXT_TP_HIREDIS_ROOT}")

set(_HIREDIS_SRC "")
foreach(_f alloc.c async.c hiredis.c net.c read.c sds.c sockcompat.c)
  if(NOT EXISTS "${EXT_TP_HIREDIS_ROOT}/${_f}")
    message(FATAL_ERROR
      "[third_party] hiredis source not found: ${EXT_TP_HIREDIS_ROOT}/${_f}\n"
      "Set EXT_TP_HIREDIS_ROOT to a hiredis 1.x source folder (https://github.com/redis/hiredis).")
  endif()
  list(APPEND _HIREDIS_SRC "${EXT_TP_HIREDIS_ROOT}/${_f}")
endforeach()

if(EXTGEN_IS_IOS OR EXTGEN_IS_TVOS OR CMAKE_OSX_SYSROOT MATCHES "iphone|appletv")
  # iOS / tvOS: the extension itself is the static library inside the xcframework, and a second .a would not be merged
  # into it, so hiredis is compiled straight into the extension target (the Xcode generator allows C sources there).
  if(NOT EXT_MAIN_TARGET)
    message(FATAL_ERROR "[third_party] EXT_MAIN_TARGET is not set (include this folder from the generated CMakeLists.txt)")
  endif()
  target_sources(${EXT_MAIN_TARGET} PRIVATE ${_HIREDIS_SRC})
  set_source_files_properties(${_HIREDIS_SRC} DIRECTORY "${CMAKE_SOURCE_DIR}" PROPERTIES COMPILE_OPTIONS "-w")
else()
  # Desktop / Android: a static library linked into the shared extension library
  add_library(ext_hiredis STATIC ${_HIREDIS_SRC})
  set_target_properties(ext_hiredis PROPERTIES POSITION_INDEPENDENT_CODE ON C_STANDARD 99)
  if(MSVC)
    target_compile_definitions(ext_hiredis PRIVATE _CRT_SECURE_NO_WARNINGS WIN32_LEAN_AND_MEAN)
    target_compile_options(ext_hiredis PRIVATE /W1)
  else()
    target_compile_options(ext_hiredis PRIVATE -w)
  endif()
  target_link_libraries(ext_third_party INTERFACE ext_hiredis)
endif()
# The parent folder is on the include path too, so the extension includes <hiredis/hiredis.h>
target_include_directories(ext_third_party SYSTEM INTERFACE "${EXT_TP_HIREDIS_ROOT}" "${EXT_TP_HIREDIS_ROOT}/..")
if(WIN32)
  target_link_libraries(ext_third_party INTERFACE ws2_32)
endif()

set(EXT_TP_RUNTIME_DLLS "${_EXT_TP_RUNTIME_DLLS}" PARENT_SCOPE)
