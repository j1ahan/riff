module {
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_partkey = i32, l_quantity = !db.decimal<12, 2>, l_shipinstruct = !db.char<25>, l_shipmode = !db.char<10>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @part {columns = {p_brand = !db.char<10>, p_container = !db.char<10>, p_partkey = i32, p_size = i32}, indexes = {part.pk = ["p_partkey"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_shipmode in ('AIR', 'AIR REG')", "l_shipinstruct == 'DELIVER IN PERSON'"], rows = 1347656.25 : f64, table_identifier = "lineitem", total_rows = 6.000000e+07 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_partkey => @lineitem::@l_partkey({type = i32}), l_quantity => @lineitem::@l_quantity({type = !db.decimal<12, 2>}), l_shipinstruct => @lineitem::@l_shipinstruct({type = !db.char<25>}), l_shipmode => @lineitem::@l_shipmode({type = !db.char<10>})} datasource: "0000FEFF00000200000000000000FEFF00000A000000000000006C5F736869706D6F6465000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600020000000000000003000000000000004149520700000000000000414952205245470600FFFFFEFF00000E000000000000006C5F73686970696E737472756374000001000000000000000000010002000002000300000000000000000003000400110000000000000044454C4956455220494E20504552534F4E0400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 2.000000e+06 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = !db.char<10>}), p_container => @part::@p_container({type = !db.char<10>}), p_partkey => @part::@p_partkey({type = i32}), p_size => @part::@p_size({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %7 = db.constant("LG PKG") : !db.string
      %8 = db.constant("LG PACK") : !db.string
      %9 = db.constant("LG BOX") : !db.string
      %10 = db.constant("LG CASE") : !db.string
      %11 = db.constant(15 : i32) : i32
      %12 = db.constant("Brand#55") : !db.string
      %13 = db.constant("MED PACK") : !db.string
      %14 = db.constant("MED PKG") : !db.string
      %15 = db.constant("MED BOX") : !db.string
      %16 = db.constant("MED BAG") : !db.string
      %17 = db.constant(10 : i32) : i32
      %18 = db.constant("Brand#00") : !db.string
      %19 = db.constant(5 : i32) : i32
      %20 = db.constant(1 : i32) : i32
      %21 = db.constant("SM PKG") : !db.string
      %22 = db.constant("SM PACK") : !db.string
      %23 = db.constant("SM BOX") : !db.string
      %24 = db.constant("SM CASE") : !db.string
      %25 = tuples.getcol %arg0 @part::@p_container : !db.char<10>
      %26 = db.cast %25 : !db.char<10> -> !db.string
      %27 = db.oneof %26 : !db.string ? %24, %23, %22, %21 : !db.string, !db.string, !db.string, !db.string
      %28 = tuples.getcol %arg0 @part::@p_size : i32
      %29 = db.between %28 : i32 between %20 : i32, %19 : i32, lowerInclusive : true, upperInclusive : true
      %30 = tuples.getcol %arg0 @part::@p_brand : !db.char<10>
      %31 = db.cast %30 : !db.char<10> -> !db.string
      %32 = db.compare eq %31 : !db.string, %18 : !db.string
      %33 = db.and %27, %29, %32 : i1, i1, i1
      %34 = db.between %28 : i32 between %20 : i32, %17 : i32, lowerInclusive : true, upperInclusive : true
      %35 = db.oneof %26 : !db.string ? %16, %15, %14, %13 : !db.string, !db.string, !db.string, !db.string
      %36 = db.compare eq %31 : !db.string, %18 : !db.string
      %37 = db.and %34, %35, %36 : i1, i1, i1
      %38 = db.compare eq %31 : !db.string, %12 : !db.string
      %39 = db.between %28 : i32 between %20 : i32, %11 : i32, lowerInclusive : true, upperInclusive : true
      %40 = db.oneof %26 : !db.string ? %10, %9, %8, %7 : !db.string, !db.string, !db.string, !db.string
      %41 = db.and %38, %39, %40 : i1, i1, i1
      %42 = db.or %33, %37, %41 : i1, i1, i1
      tuples.return %42 : i1
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 1953.125 : f64, selectivity = 9.765625E-4 : f64}
    %3 = dbq.filter %0 (%arg0: !tuples.tuple){
      %7 = db.constant("51.00") : !db.decimal<12, 2>
      %8 = db.constant(41 : i32) : !db.decimal<12, 2>
      %9 = db.constant("23.00") : !db.decimal<12, 2>
      %10 = db.constant(13 : i32) : !db.decimal<12, 2>
      %11 = db.constant("11.00") : !db.decimal<12, 2>
      %12 = db.constant(1 : i32) : !db.decimal<12, 2>
      %13 = tuples.getcol %arg0 @lineitem::@l_quantity : !db.decimal<12, 2>
      %14 = db.between %13 : !db.decimal<12, 2> between %12 : !db.decimal<12, 2>, %11 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %15 = db.between %13 : !db.decimal<12, 2> between %10 : !db.decimal<12, 2>, %9 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %16 = db.between %13 : !db.decimal<12, 2> between %8 : !db.decimal<12, 2>, %7 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %17 = db.or %14, %15, %16 : i1, i1, i1
      tuples.return %17 : i1
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 644531.25 : f64, selectivity = 0.3095703125 : f64}
    %4 = dbq.join inner %2, %3  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      %7 = db.constant("SM CASE") : !db.string
      %8 = db.constant("SM BOX") : !db.string
      %9 = db.constant("SM PACK") : !db.string
      %10 = db.constant("SM PKG") : !db.string
      %11 = db.constant(1 : i32) : i32
      %12 = db.constant(5 : i32) : i32
      %13 = db.constant("Brand#00") : !db.string
      %14 = db.constant(1 : i32) : !db.decimal<12, 2>
      %15 = db.constant("11.00") : !db.decimal<12, 2>
      %16 = db.constant(10 : i32) : i32
      %17 = db.constant("MED BAG") : !db.string
      %18 = db.constant("MED BOX") : !db.string
      %19 = db.constant("MED PKG") : !db.string
      %20 = db.constant("MED PACK") : !db.string
      %21 = db.constant(13 : i32) : !db.decimal<12, 2>
      %22 = db.constant("23.00") : !db.decimal<12, 2>
      %23 = db.constant("Brand#55") : !db.string
      %24 = db.constant(15 : i32) : i32
      %25 = db.constant("LG CASE") : !db.string
      %26 = db.constant("LG BOX") : !db.string
      %27 = db.constant("LG PACK") : !db.string
      %28 = db.constant("LG PKG") : !db.string
      %29 = db.constant(41 : i32) : !db.decimal<12, 2>
      %30 = db.constant("51.00") : !db.decimal<12, 2>
      %31 = tuples.getcol %arg0 @part::@p_container : !db.char<10>
      %32 = db.cast %31 : !db.char<10> -> !db.string
      %33 = db.oneof %32 : !db.string ? %7, %8, %9, %10 : !db.string, !db.string, !db.string, !db.string
      %34 = tuples.getcol %arg0 @part::@p_size : i32
      %35 = db.between %34 : i32 between %11 : i32, %12 : i32, lowerInclusive : true, upperInclusive : true
      %36 = tuples.getcol %arg0 @part::@p_brand : !db.char<10>
      %37 = db.cast %36 : !db.char<10> -> !db.string
      %38 = db.compare eq %37 : !db.string, %13 : !db.string
      %39 = tuples.getcol %arg0 @lineitem::@l_quantity : !db.decimal<12, 2>
      %40 = db.between %39 : !db.decimal<12, 2> between %14 : !db.decimal<12, 2>, %15 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %41 = db.and %33, %35, %38, %40 : i1, i1, i1, i1
      %42 = db.between %34 : i32 between %11 : i32, %16 : i32, lowerInclusive : true, upperInclusive : true
      %43 = db.oneof %32 : !db.string ? %17, %18, %19, %20 : !db.string, !db.string, !db.string, !db.string
      %44 = db.between %39 : !db.decimal<12, 2> between %21 : !db.decimal<12, 2>, %22 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %45 = db.and %42, %43, %38, %44 : i1, i1, i1, i1
      %46 = db.compare eq %37 : !db.string, %23 : !db.string
      %47 = db.between %34 : i32 between %11 : i32, %24 : i32, lowerInclusive : true, upperInclusive : true
      %48 = db.oneof %32 : !db.string ? %25, %26, %27, %28 : !db.string, !db.string, !db.string, !db.string
      %49 = db.between %39 : !db.decimal<12, 2> between %29 : !db.decimal<12, 2>, %30 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %50 = db.and %46, %47, %48, %49 : i1, i1, i1, i1
      %51 = db.or %41, %45, %50 : i1, i1, i1
      tuples.return %51 : i1
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 629.425048828125 : f64}
    %5 = dbq.map %4 computes : [@aggMap::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %7 = db.constant(1 : i32) : !db.decimal<21, 2>
      %8 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %9 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %10 = db.cast %9 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %11 = db.sub %7 : !db.decimal<21, 2>, %10 : !db.decimal<21, 2>
      %12 = db.mul %8 : !db.decimal<12, 2>, %11 : !db.decimal<21, 2>
      tuples.return %12 : !db.decimal<33, 4>
    } attributes {rows = 629.425048828125 : f64}
    %6 = dbq.aggregate %5 [] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<33, 4>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %7 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.nullable<!db.decimal<33, 4>>
      tuples.return %7 : !db.nullable<!db.decimal<33, 4>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %6 [@tmp_attr::@sum_0] => ["revenue"] : !subop.local_table<[sum_0$0 : !db.nullable<!db.decimal<33, 4>>], ["revenue"]> {result_id = 0 : i32}
    return
  }
}

