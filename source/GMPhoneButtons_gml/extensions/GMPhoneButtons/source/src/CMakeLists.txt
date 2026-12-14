set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# GameMaker iOS integration (optional)
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

# Public headers of the iOS xcframework
set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")
set(EXT_PUBLIC_HEADERS_TVOS "" CACHE STRING "Semicolon-separated list of public headers to embed in the tvOS xcframework")

# The engine is the same everywhere; each platform has one file that hears its buttons
file(GLOB TARGET_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/native/*.cpp" "${SRC_DIR}/core/*.cpp")
if(APPLE)
  set(GPB_MM "${SRC_DIR}/platform/gpb_apple_media.mm")
  if(EXTGEN_IS_IOS)
    list(APPEND GPB_MM "${SRC_DIR}/platform/gpb_ios.mm")
    list(APPEND TARGET_SRCS "${SRC_DIR}/ios/${PROJECT_NAME}_ios.mm")
  else()
    list(APPEND GPB_MM "${SRC_DIR}/platform/gpb_mac.mm")
    target_link_libraries(${PROJECT_NAME} PRIVATE "-framework Foundation" "-framework AVFoundation" "-framework MediaPlayer")
  endif()
  list(APPEND TARGET_SRCS ${GPB_MM})
  set_source_files_properties(${GPB_MM} TARGET_DIRECTORY ${PROJECT_NAME} PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
elseif(ANDROID)
  list(APPEND TARGET_SRCS "${SRC_DIR}/platform/gpb_android.cpp")
elseif(WIN32)
  list(APPEND TARGET_SRCS "${SRC_DIR}/platform/gpb_windows.cpp")
  target_link_libraries(${PROJECT_NAME} PRIVATE windowsapp ole32 user32)
else()
  list(APPEND TARGET_SRCS "${SRC_DIR}/platform/gpb_linux.cpp")
endif()
target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native" "${SRC_DIR}/core")

# Android 15+ devices with 16 KB memory pages (required by Google Play)
if(ANDROID)
  target_link_options(${PROJECT_NAME} PRIVATE "-Wl,-z,max-page-size=16384")
endif()
if(UNIX AND NOT APPLE AND NOT ANDROID)
  find_package(Threads REQUIRED)
  target_link_libraries(${PROJECT_NAME} PRIVATE Threads::Threads ${CMAKE_DL_LIBS})
endif()
