#include "dbq/IR/DBQDialect.h"
#include "dbq/IR/DBQOps.h"
#include "mlir/IR/DialectImplementation.h"
#include "lingodb/compiler/Dialect/DB/IR/DBDialect.h"
#include "lingodb/compiler/Dialect/RelAlg/IR/RelAlgDialect.h"
#include "lingodb/compiler/Dialect/SubOperator/SubOperatorDialect.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamDialect.h"

using namespace mlir;
using namespace lingodb::compiler::dialect::dbq;

void DBQDialect::initialize() {
   // the custom assembly relies on the tuples column manager; results/regions use these dialects
   getContext()->loadDialect<lingodb::compiler::dialect::tuples::TupleStreamDialect>();
   getContext()->loadDialect<lingodb::compiler::dialect::relalg::RelAlgDialect>();
   getContext()->loadDialect<lingodb::compiler::dialect::db::DBDialect>();
   getContext()->loadDialect<lingodb::compiler::dialect::subop::SubOperatorDialect>();
   addOperations<
#define GET_OP_LIST
#include "dbq/IR/DBQOps.cpp.inc"
      >();
}
#include "dbq/IR/DBQOpsDialect.cpp.inc"
