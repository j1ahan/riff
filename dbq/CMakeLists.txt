# dbq is built as part of LingoDB's CMake project (git submodule ../lingo-db) via
#   cmake -S ../lingo-db -B <build> -DCMAKE_PROJECT_INCLUDE=$PWD/cmake/lingodb-inject.cmake
# which is what ../build.sh does. The real target definitions are in cmake/dbq-targets.cmake.
cmake_minimum_required(VERSION 3.20)
message(FATAL_ERROR "Do not configure dbq/ standalone; run ../build.sh (see dbq/cmake/lingodb-inject.cmake)")
