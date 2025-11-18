# CMake Build File
cmake_minimum_required(VERSION 3.5)
project(cpp-lua)
set(CMAKE_CXX_STANDARD 23)

set(LUA_VERSION "lua-5.4.7")

# Check if Lua paths are provided (for nix builds), otherwise download
if(DEFINED LUA_INCLUDE_DIR AND DEFINED LUA_LIBRARIES)
  # Use pre-built Lua (paths provided by nix)
  message(STATUS "Using pre-built Lua from: ${LUA_INCLUDE_DIR}")
else()
  # Fallback to downloading (for non-nix builds)
  include(ExternalProject)
  
  ExternalProject_Add(lua_project
    PREFIX ${CMAKE_BINARY_DIR}/${LUA_VERSION}
    URL https://www.lua.org/ftp/${LUA_VERSION}.tar.gz
    CONFIGURE_COMMAND ""
    BUILD_COMMAND make generic
    INSTALL_COMMAND ""
    BUILD_IN_SOURCE true
    DOWNLOAD_EXTRACT_TIMESTAMP false
  )

  # Specify where to find Lua includes and libraries after building
  ExternalProject_Get_Property(lua_project BINARY_DIR)
  set(LUA_INCLUDE_DIR ${BINARY_DIR}/src)
  set(LUA_LIBRARIES ${BINARY_DIR}/src/liblua.a)
endif()

set(SOURCE_FILES main.cpp run-lua.cpp)
add_executable(${PROJECT_NAME} ${SOURCE_FILES})

# Link your executable to the Lua library
if(NOT (DEFINED LUA_INCLUDE_DIR AND DEFINED LUA_LIBRARIES))
  add_dependencies(${PROJECT_NAME} lua_project) # Ensure Lua is built before your project
endif()
target_include_directories(${PROJECT_NAME} PRIVATE ${LUA_INCLUDE_DIR})
target_link_libraries(${PROJECT_NAME} PRIVATE ${LUA_LIBRARIES})
target_link_libraries(${PROJECT_NAME} PRIVATE m)
