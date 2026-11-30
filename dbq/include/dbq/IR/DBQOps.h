#ifndef DBQ_IR_DBQOPS_H
#define DBQ_IR_DBQOPS_H

#include "mlir/Bytecode/BytecodeOpInterface.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/IR/Dialect.h"
#include "mlir/IR/OpDefinition.h"
#include "mlir/IR/SymbolTable.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"

#include "lingodb/compiler/Dialect/DB/IR/DBTypes.h"
#include "lingodb/compiler/Dialect/TupleStream/Column.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamOpsAttributes.h"
#include "lingodb/compiler/Dialect/TupleStream/TupleStreamOpsTypes.h"
#include "lingodb/runtime/DatasourceRestrictionProperty.h"

#include "dbq/IR/DBQDialect.h"
#include "dbq/IR/DBQOpsEnums.h"

namespace lingodb::compiler::dialect::dbq {
/// One pushed-down scan restriction as it appears in dbq.scan's `pushdown` list:
/// "l_shipdate >= '1994-01-01'", "l_quantity < 24", "l_shipmode in ('MAIL', 'SHIP')".
/// legacy = the rendering used before the order became a decision ("l_shipmode in 0"), still accepted on the way back.
std::string describeFilter(const lingodb::runtime::FilterDescription& f, bool legacy = false);
/// One definition per column: no column of the module is defined by two dbq operators of which neither is below the
/// other. Two branches that meet at a join would both provide it, and which definition a reference reads would then
/// depend on the build side (TPC-H Q8 as LingoDB's optimizer writes it: `n_name` of `nation n2` also listed in the
/// scan of `nation n1`). Emits an error on the second definition and returns false; called by the lowering and by
/// the device cut, so that no decision is ever applied to such a plan.
bool verifyColumnDefinitions(mlir::ModuleOp module);
} // namespace lingodb::compiler::dialect::dbq

#define GET_OP_CLASSES
#include "dbq/IR/DBQOps.h.inc"

#endif // DBQ_IR_DBQOPS_H
