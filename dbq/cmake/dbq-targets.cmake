# dbq targets, included (deferred) into LingoDB's top-level CMake scope by lingodb-inject.cmake.
# All paths are absolute because this file runs in LingoDB's directory scope.
if (NOT TARGET MLIRRelAlg)
    message(FATAL_ERROR "dbq-targets.cmake must run inside LingoDB's CMake project (use ./build.sh)")
endif ()
get_filename_component(DBQ_ROOT "${DBQ_TARGETS_FILE}/../.." ABSOLUTE)
set(DBQ_GEN_DIR ${CMAKE_BINARY_DIR}/include)      # already on LingoDB's include path
file(MAKE_DIRECTORY ${DBQ_GEN_DIR}/dbq/IR)
include_directories(${DBQ_ROOT}/include)

# ---- tablegen (outputs relative to CMAKE_CURRENT_BINARY_DIR = ${CMAKE_BINARY_DIR}) ----
set(LLVM_TARGET_DEFINITIONS ${DBQ_ROOT}/include/dbq/IR/DBQOps.td)
mlir_tablegen(include/dbq/IR/DBQOpsDialect.h.inc -gen-dialect-decls --dialect=dbq)
mlir_tablegen(include/dbq/IR/DBQOpsDialect.cpp.inc -gen-dialect-defs --dialect=dbq)
mlir_tablegen(include/dbq/IR/DBQOps.h.inc -gen-op-decls --dialect=dbq)
mlir_tablegen(include/dbq/IR/DBQOps.cpp.inc -gen-op-defs --dialect=dbq)
mlir_tablegen(include/dbq/IR/DBQOpsEnums.h.inc -gen-enum-decls)
mlir_tablegen(include/dbq/IR/DBQOpsEnums.cpp.inc -gen-enum-defs)
add_public_tablegen_target(DBQOpsIncGen)

# ---- libraries ----
add_mlir_dialect_library(MLIRDBQ
        ${DBQ_ROOT}/lib/IR/DBQDialect.cpp
        ${DBQ_ROOT}/lib/IR/DBQOps.cpp
        DEPENDS DBQOpsIncGen MLIRRelAlgOpsIncGen MLIRDBOpsIncGen MLIRTupleStreamOpsIncGen MLIRSubOperatorOpsIncGen
        LINK_LIBS mlir-support utility PUBLIC MLIRIR MLIRRelAlg MLIRTupleStream MLIRSubOperator MLIRDB
)
add_mlir_conversion_library(MLIRDBQConversion
        ${DBQ_ROOT}/lib/Conversion/RelAlgToDBQ.cpp
        ${DBQ_ROOT}/lib/Conversion/DBQToRelAlg.cpp
        DEPENDS DBQOpsIncGen
        LINK_LIBS PUBLIC MLIRIR MLIRDBQ MLIRRelAlg MLIRSubOperator MLIRTupleStream
)

add_mlir_library(MLIRDBQTransforms
        ${DBQ_ROOT}/lib/Transforms/OracleJoinOrder.cpp
        ${DBQ_ROOT}/lib/Transforms/DeviceCut.cpp
        ${DBQ_ROOT}/lib/Transforms/VerifyEdit.cpp
        DEPENDS DBQOpsIncGen
        LINK_LIBS PUBLIC MLIRIR MLIRParser MLIRRelAlg MLIRTupleStream MLIRDB MLIRDBQ MLIRDBQConversion MLIRSCFDialect MLIRArithDialect
)

# ---- tools ----
add_executable(dbq-opt ${DBQ_ROOT}/tools/dbq-opt.cpp)
target_link_libraries(dbq-opt PUBLIC MLIRDBQ MLIRDBQConversion MLIRDBQTransforms ${LIBS} runner utility runtime mlir-support scheduler)
set_target_properties(dbq-opt PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")

add_executable(dbq-run ${DBQ_ROOT}/tools/dbq-run.cpp)
target_link_libraries(dbq-run PUBLIC MLIRDBQ MLIRDBQConversion MLIRDBQTransforms runner utility runtime mlir-support scheduler)
set_target_properties(dbq-run PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")
target_compile_definitions(dbq-run PRIVATE BASELINE_ENABLED=0 GPU_ENABLED=0)
# native device executor (dbq/cuda, built by scripts/build-cuda.sh with the system g++/nvcc; C ABI only)
set(DBQ_CUDA_LIB ${DBQ_ROOT}/cuda/build/libdbq_cuda.so)
if (EXISTS ${DBQ_CUDA_LIB})
    target_include_directories(dbq-run PRIVATE ${DBQ_ROOT}/cuda/include)
    target_compile_definitions(dbq-run PRIVATE DBQ_CUDA=1)
    target_link_libraries(dbq-run PUBLIC ${DBQ_CUDA_LIB})
    target_link_options(dbq-run PRIVATE "-Wl,-rpath,${DBQ_ROOT}/cuda/build")
    message(STATUS "dbq: dbq-run links ${DBQ_CUDA_LIB}")
    # dbq-opt: the pass --dbq-device-size (static sizing of device subplans; the library is only asked to walk plans)
    target_include_directories(dbq-opt PRIVATE ${DBQ_ROOT}/cuda/include)
    target_compile_definitions(dbq-opt PRIVATE DBQ_CUDA=1)
    target_link_libraries(dbq-opt PUBLIC ${DBQ_CUDA_LIB})
    target_link_options(dbq-opt PRIVATE "-Wl,-rpath,${DBQ_ROOT}/cuda/build")
else ()
    message(STATUS "dbq: ${DBQ_CUDA_LIB} not found, dbq-run built without the device executor")
endif ()
message(STATUS "dbq: targets MLIRDBQ MLIRDBQConversion MLIRDBQTransforms dbq-opt dbq-run added from ${DBQ_ROOT}")
