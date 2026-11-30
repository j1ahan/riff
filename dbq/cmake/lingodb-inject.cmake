# Injected into LingoDB's CMake project via -DCMAKE_PROJECT_INCLUDE=<this file> (see ../../build.sh).
# CMake runs it right after LingoDB's project() call. We defer including dbq-targets.cmake until
# LingoDB's top-level CMakeLists.txt has been fully processed, so all of its targets and
# variables (MLIRRelAlg, runner, LIBS, ...) exist. LingoDB itself stays unmodified.
# Notes: add_subdirectory is not allowed in deferred calls (include() is); CMAKE_CURRENT_LIST_DIR
# is NOT this file's directory here, so the location is taken from CMAKE_PROJECT_INCLUDE itself.
get_filename_component(_dbq_cmake_dir "${CMAKE_PROJECT_INCLUDE}" DIRECTORY)
set(DBQ_TARGETS_FILE "${_dbq_cmake_dir}/dbq-targets.cmake")
cmake_language(DEFER DIRECTORY "${CMAKE_SOURCE_DIR}" CALL include "${DBQ_TARGETS_FILE}")
message(STATUS "dbq: deferred include of ${DBQ_TARGETS_FILE}")
