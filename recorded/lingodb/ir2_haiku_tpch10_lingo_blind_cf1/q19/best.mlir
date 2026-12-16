module {
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_partkey = i32, l_quantity = !db.decimal<12, 2>, l_shipinstruct = !db.char<25>, l_shipmode = !db.char<10>}}
  dbq.table @part {columns = {p_brand = !db.char<10>, p_container = !db.char<10>, p_partkey = i32, p_size = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 2.000000e+06 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = !db.char<10>}), p_container => @part::@p_container({type = !db.char<10>}), p_partkey => @part::@p_partkey({type = i32}), p_size => @part::@p_size({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.filter %0 (%arg0: !tuples.tuple){
      %7 = db.constant(15 : i32) : i32
      %8 = db.constant("LG PKG") : !db.string
      %9 = db.constant("LG PACK") : !db.string
      %10 = db.constant("LG BOX") : !db.string
      %11 = db.constant("LG CASE") : !db.string
      %12 = db.constant("Brand#34") : !db.string
      %13 = db.constant("Brand#23") : !db.string
      %14 = db.constant(10 : i32) : i32
      %15 = db.constant("MED PACK") : !db.string
      %16 = db.constant("MED PKG") : !db.string
      %17 = db.constant("MED BOX") : !db.string
      %18 = db.constant("MED BAG") : !db.string
      %19 = db.constant(5 : i32) : i32
      %20 = db.constant(1 : i32) : i32
      %21 = db.constant("Brand#12") : !db.string
      %22 = db.constant("SM PKG") : !db.string
      %23 = db.constant("SM PACK") : !db.string
      %24 = db.constant("SM BOX") : !db.string
      %25 = db.constant("SM CASE") : !db.string
      %26 = tuples.getcol %arg0 @part::@p_container : !db.char<10>
      %27 = db.cast %26 : !db.char<10> -> !db.string
      %28 = db.oneof %27 : !db.string ? %25, %24, %23, %22 : !db.string, !db.string, !db.string, !db.string
      %29 = tuples.getcol %arg0 @part::@p_brand : !db.char<10>
      %30 = db.cast %29 : !db.char<10> -> !db.string
      %31 = db.compare eq %30 : !db.string, %21 : !db.string
      %32 = tuples.getcol %arg0 @part::@p_size : i32
      %33 = db.between %32 : i32 between %20 : i32, %19 : i32, lowerInclusive : true, upperInclusive : true
      %34 = db.and %28, %31, %33 : i1, i1, i1
      %35 = db.oneof %27 : !db.string ? %18, %17, %16, %15 : !db.string, !db.string, !db.string, !db.string
      %36 = db.between %32 : i32 between %20 : i32, %14 : i32, lowerInclusive : true, upperInclusive : true
      %37 = db.compare eq %30 : !db.string, %13 : !db.string
      %38 = db.and %35, %36, %37 : i1, i1, i1
      %39 = db.compare eq %30 : !db.string, %12 : !db.string
      %40 = db.oneof %27 : !db.string ? %11, %10, %9, %8 : !db.string, !db.string, !db.string, !db.string
      %41 = db.between %32 : i32 between %20 : i32, %7 : i32, lowerInclusive : true, upperInclusive : true
      %42 = db.and %39, %40, %41 : i1, i1, i1
      %43 = db.or %34, %38, %42 : i1, i1, i1
      tuples.return %43 : i1
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 1953.125 : f64, selectivity = 9.765625E-4 : f64}
    %2 = dbq.scan  {pushdown = ["l_shipinstruct == 'DELIVER IN PERSON'", "l_shipmode in ('AIR', 'AIR REG')"], rows = 1874564.125 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_partkey => @lineitem::@l_partkey({type = i32}), l_quantity => @lineitem::@l_quantity({type = !db.decimal<12, 2>}), l_shipinstruct => @lineitem::@l_shipinstruct({type = !db.char<25>}), l_shipmode => @lineitem::@l_shipmode({type = !db.char<10>})} datasource: "0000FEFF00000200000000000000FEFF00000A000000000000006C5F736869706D6F6465000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600020000000000000003000000000000004149520700000000000000414952205245470600FFFFFEFF00000E000000000000006C5F73686970696E737472756374000001000000000000000000010002000002000300000000000000000003000400110000000000000044454C4956455220494E20504552534F4E0400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.filter %2 (%arg0: !tuples.tuple){
      %7 = db.constant("30.00") : !db.decimal<12, 2>
      %8 = db.constant(20 : i32) : !db.decimal<12, 2>
      %9 = db.constant(10 : i32) : !db.decimal<12, 2>
      %10 = db.constant("11.00") : !db.decimal<12, 2>
      %11 = db.constant(1 : i32) : !db.decimal<12, 2>
      %12 = tuples.getcol %arg0 @lineitem::@l_quantity : !db.decimal<12, 2>
      %13 = db.between %12 : !db.decimal<12, 2> between %11 : !db.decimal<12, 2>, %10 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %14 = db.between %12 : !db.decimal<12, 2> between %9 : !db.decimal<12, 2>, %8 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %15 = db.between %12 : !db.decimal<12, 2> between %8 : !db.decimal<12, 2>, %7 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %16 = db.or %13, %14, %15 : i1, i1, i1
      tuples.return %16 : i1
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 1113022.44921875 : f64, selectivity = 0.5322265625 : f64}
    %4 = dbq.join inner %1, %3  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      %7 = db.constant("SM CASE") : !db.string
      %8 = db.constant("SM BOX") : !db.string
      %9 = db.constant("SM PACK") : !db.string
      %10 = db.constant("SM PKG") : !db.string
      %11 = db.constant("Brand#12") : !db.string
      %12 = db.constant(1 : i32) : !db.decimal<12, 2>
      %13 = db.constant("11.00") : !db.decimal<12, 2>
      %14 = db.constant(1 : i32) : i32
      %15 = db.constant(5 : i32) : i32
      %16 = db.constant(10 : i32) : !db.decimal<12, 2>
      %17 = db.constant(20 : i32) : !db.decimal<12, 2>
      %18 = db.constant("MED BAG") : !db.string
      %19 = db.constant("MED BOX") : !db.string
      %20 = db.constant("MED PKG") : !db.string
      %21 = db.constant("MED PACK") : !db.string
      %22 = db.constant(10 : i32) : i32
      %23 = db.constant("Brand#23") : !db.string
      %24 = db.constant("Brand#34") : !db.string
      %25 = db.constant("30.00") : !db.decimal<12, 2>
      %26 = db.constant("LG CASE") : !db.string
      %27 = db.constant("LG BOX") : !db.string
      %28 = db.constant("LG PACK") : !db.string
      %29 = db.constant("LG PKG") : !db.string
      %30 = db.constant(15 : i32) : i32
      %31 = tuples.getcol %arg0 @part::@p_container : !db.char<10>
      %32 = db.cast %31 : !db.char<10> -> !db.string
      %33 = db.oneof %32 : !db.string ? %7, %8, %9, %10 : !db.string, !db.string, !db.string, !db.string
      %34 = tuples.getcol %arg0 @part::@p_brand : !db.char<10>
      %35 = db.cast %34 : !db.char<10> -> !db.string
      %36 = db.compare eq %35 : !db.string, %11 : !db.string
      %37 = tuples.getcol %arg0 @lineitem::@l_quantity : !db.decimal<12, 2>
      %38 = db.between %37 : !db.decimal<12, 2> between %12 : !db.decimal<12, 2>, %13 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %39 = tuples.getcol %arg0 @part::@p_size : i32
      %40 = db.between %39 : i32 between %14 : i32, %15 : i32, lowerInclusive : true, upperInclusive : true
      %41 = db.and %33, %36, %38, %40 : i1, i1, i1, i1
      %42 = db.between %37 : !db.decimal<12, 2> between %16 : !db.decimal<12, 2>, %17 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %43 = db.oneof %32 : !db.string ? %18, %19, %20, %21 : !db.string, !db.string, !db.string, !db.string
      %44 = db.between %39 : i32 between %14 : i32, %22 : i32, lowerInclusive : true, upperInclusive : true
      %45 = db.compare eq %35 : !db.string, %23 : !db.string
      %46 = db.and %42, %43, %44, %45 : i1, i1, i1, i1
      %47 = db.compare eq %35 : !db.string, %24 : !db.string
      %48 = db.between %37 : !db.decimal<12, 2> between %17 : !db.decimal<12, 2>, %25 : !db.decimal<12, 2>, lowerInclusive : true, upperInclusive : true
      %49 = db.oneof %32 : !db.string ? %26, %27, %28, %29 : !db.string, !db.string, !db.string, !db.string
      %50 = db.between %39 : i32 between %14 : i32, %30 : i32, lowerInclusive : true, upperInclusive : true
      %51 = db.and %47, %48, %49, %50 : i1, i1, i1, i1
      %52 = db.or %41, %46, %51 : i1, i1, i1
      tuples.return %52 : i1
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1086.9359855651855 : f64}
    %5 = dbq.map %4 computes : [@aggMap::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %7 = db.constant(1 : i32) : !db.decimal<21, 2>
      %8 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %9 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %10 = db.cast %9 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %11 = db.sub %7 : !db.decimal<21, 2>, %10 : !db.decimal<21, 2>
      %12 = db.mul %8 : !db.decimal<12, 2>, %11 : !db.decimal<21, 2>
      tuples.return %12 : !db.decimal<33, 4>
    } attributes {rows = 1086.9359855651855 : f64}
    %6 = dbq.aggregate %5 [] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<33, 4>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %7 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.nullable<!db.decimal<33, 4>>
      tuples.return %7 : !db.nullable<!db.decimal<33, 4>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %6 [@tmp_attr::@sum_0] => ["revenue"] : !subop.local_table<[sum_0$0 : !db.nullable<!db.decimal<33, 4>>], ["revenue"]> {result_id = 0 : i32, workers = 12 : i64}
    return
  }
}

