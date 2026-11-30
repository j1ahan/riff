module {
  dbq.table @item {columns = {i_category = !db.nullable<!db.char<50>>, i_color = !db.nullable<!db.char<20>>, i_manufact = !db.nullable<!db.char<50>>, i_product_name = !db.nullable<!db.char<50>>, i_size = !db.nullable<!db.char<20>>, i_units = !db.nullable<!db.char<10>>}, indexes = {item.pk = ["i_item_sk"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["i_manufact_id not null", "i_manufact_id >= 739", "i_manufact_id <= 779", "i_manufact_id not null", "i_manufact_id not null"], rows = 697.265625 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_manufact => @i1::@i_manufact({type = !db.nullable<!db.char<50>>}), i_product_name => @i1::@i_product_name({type = !db.nullable<!db.char<50>>})} datasource: "0000FEFF00000500000000000000FEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F6964000001000000000000000000010002000502000300010000000000000003000400E3020000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F69640000010000000000000000000100020003020003000100000000000000030004000B030000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["i_manufact not null", "i_manufact not null"], rows = 101601.5625 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_category => @item::@i_category({type = !db.nullable<!db.char<50>>}), i_color => @item::@i_color({type = !db.nullable<!db.char<20>>}), i_manufact => @item::@i_manufact__notnull({type = !db.char<50>}), i_size => @item::@i_size({type = !db.nullable<!db.char<20>>}), i_units => @item::@i_units({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000695F6D616E756661637400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F6D616E756661637400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %8 = db.constant("Case") : !db.string
      %9 = db.constant("Lb") : !db.string
      %10 = db.constant("olive") : !db.string
      %11 = db.constant("metallic") : !db.string
      %12 = db.constant("Pound") : !db.string
      %13 = db.constant("Gram") : !db.string
      %14 = db.constant("smoke") : !db.string
      %15 = db.constant("deep") : !db.string
      %16 = db.constant("Dram") : !db.string
      %17 = db.constant("Tsp") : !db.string
      %18 = db.constant("rosy") : !db.string
      %19 = db.constant("lemon") : !db.string
      %20 = db.constant("Box") : !db.string
      %21 = db.constant("chiffon") : !db.string
      %22 = db.constant("dim") : !db.string
      %23 = db.constant("Tbl") : !db.string
      %24 = db.constant("Unknown") : !db.string
      %25 = db.constant("white") : !db.string
      %26 = db.constant("antique") : !db.string
      %27 = db.constant("small") : !db.string
      %28 = db.constant("N/A") : !db.string
      %29 = db.constant("Oz") : !db.string
      %30 = db.constant("Bunch") : !db.string
      %31 = db.constant("navy") : !db.string
      %32 = db.constant("salmon") : !db.string
      %33 = db.constant("Men") : !db.string
      %34 = db.constant("medium") : !db.string
      %35 = db.constant("economy") : !db.string
      %36 = db.constant("Ounce") : !db.string
      %37 = db.constant("Pallet") : !db.string
      %38 = db.constant("dodger") : !db.string
      %39 = db.constant("lime") : !db.string
      %40 = db.constant("extra large") : !db.string
      %41 = db.constant("large") : !db.string
      %42 = db.constant("Carton") : !db.string
      %43 = db.constant("Dozen") : !db.string
      %44 = db.constant("almond") : !db.string
      %45 = db.constant("mint") : !db.string
      %46 = db.constant("Women") : !db.string
      %47 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %48 = db.cast %47 : !db.nullable<!db.char<50>> -> !db.nullable<!db.string>
      %49 = db.compare eq %48 : !db.nullable<!db.string>, %46 : !db.string
      %50 = tuples.getcol %arg0 @item::@i_color : !db.nullable<!db.char<20>>
      %51 = db.cast %50 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %52 = db.compare eq %51 : !db.nullable<!db.string>, %45 : !db.string
      %53 = db.compare eq %51 : !db.nullable<!db.string>, %44 : !db.string
      %54 = db.or %52, %53 : !db.nullable<i1>, !db.nullable<i1>
      %55 = tuples.getcol %arg0 @item::@i_units : !db.nullable<!db.char<10>>
      %56 = db.cast %55 : !db.nullable<!db.char<10>> -> !db.nullable<!db.string>
      %57 = db.compare eq %56 : !db.nullable<!db.string>, %43 : !db.string
      %58 = db.compare eq %56 : !db.nullable<!db.string>, %42 : !db.string
      %59 = db.or %57, %58 : !db.nullable<i1>, !db.nullable<i1>
      %60 = tuples.getcol %arg0 @item::@i_size : !db.nullable<!db.char<20>>
      %61 = db.cast %60 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %62 = db.compare eq %61 : !db.nullable<!db.string>, %41 : !db.string
      %63 = db.compare eq %61 : !db.nullable<!db.string>, %40 : !db.string
      %64 = db.or %62, %63 : !db.nullable<i1>, !db.nullable<i1>
      %65 = db.and %49, %54, %59, %64 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %66 = db.compare eq %51 : !db.nullable<!db.string>, %39 : !db.string
      %67 = db.compare eq %51 : !db.nullable<!db.string>, %38 : !db.string
      %68 = db.or %66, %67 : !db.nullable<i1>, !db.nullable<i1>
      %69 = db.compare eq %56 : !db.nullable<!db.string>, %37 : !db.string
      %70 = db.compare eq %56 : !db.nullable<!db.string>, %36 : !db.string
      %71 = db.or %69, %70 : !db.nullable<i1>, !db.nullable<i1>
      %72 = db.compare eq %61 : !db.nullable<!db.string>, %35 : !db.string
      %73 = db.compare eq %61 : !db.nullable<!db.string>, %34 : !db.string
      %74 = db.or %72, %73 : !db.nullable<i1>, !db.nullable<i1>
      %75 = db.and %49, %68, %71, %74 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %76 = db.compare eq %48 : !db.nullable<!db.string>, %33 : !db.string
      %77 = db.compare eq %51 : !db.nullable<!db.string>, %32 : !db.string
      %78 = db.compare eq %51 : !db.nullable<!db.string>, %31 : !db.string
      %79 = db.or %77, %78 : !db.nullable<i1>, !db.nullable<i1>
      %80 = db.compare eq %56 : !db.nullable<!db.string>, %30 : !db.string
      %81 = db.compare eq %56 : !db.nullable<!db.string>, %29 : !db.string
      %82 = db.or %80, %81 : !db.nullable<i1>, !db.nullable<i1>
      %83 = db.compare eq %61 : !db.nullable<!db.string>, %28 : !db.string
      %84 = db.compare eq %61 : !db.nullable<!db.string>, %27 : !db.string
      %85 = db.or %83, %84 : !db.nullable<i1>, !db.nullable<i1>
      %86 = db.and %76, %79, %82, %85 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %87 = db.compare eq %51 : !db.nullable<!db.string>, %26 : !db.string
      %88 = db.compare eq %51 : !db.nullable<!db.string>, %25 : !db.string
      %89 = db.or %87, %88 : !db.nullable<i1>, !db.nullable<i1>
      %90 = db.compare eq %56 : !db.nullable<!db.string>, %24 : !db.string
      %91 = db.compare eq %56 : !db.nullable<!db.string>, %23 : !db.string
      %92 = db.or %90, %91 : !db.nullable<i1>, !db.nullable<i1>
      %93 = db.and %76, %89, %92, %64 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %94 = db.or %65, %75, %86, %93 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %95 = db.compare eq %51 : !db.nullable<!db.string>, %22 : !db.string
      %96 = db.compare eq %51 : !db.nullable<!db.string>, %21 : !db.string
      %97 = db.or %95, %96 : !db.nullable<i1>, !db.nullable<i1>
      %98 = db.compare eq %56 : !db.nullable<!db.string>, %20 : !db.string
      %99 = db.compare eq %56 : !db.nullable<!db.string>, %28 : !db.string
      %100 = db.or %98, %99 : !db.nullable<i1>, !db.nullable<i1>
      %101 = db.and %49, %97, %100, %64 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %102 = db.compare eq %51 : !db.nullable<!db.string>, %19 : !db.string
      %103 = db.compare eq %51 : !db.nullable<!db.string>, %18 : !db.string
      %104 = db.or %102, %103 : !db.nullable<i1>, !db.nullable<i1>
      %105 = db.compare eq %56 : !db.nullable<!db.string>, %17 : !db.string
      %106 = db.compare eq %56 : !db.nullable<!db.string>, %16 : !db.string
      %107 = db.or %105, %106 : !db.nullable<i1>, !db.nullable<i1>
      %108 = db.and %49, %104, %107, %74 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %109 = db.compare eq %51 : !db.nullable<!db.string>, %15 : !db.string
      %110 = db.compare eq %51 : !db.nullable<!db.string>, %14 : !db.string
      %111 = db.or %109, %110 : !db.nullable<i1>, !db.nullable<i1>
      %112 = db.compare eq %56 : !db.nullable<!db.string>, %13 : !db.string
      %113 = db.compare eq %56 : !db.nullable<!db.string>, %12 : !db.string
      %114 = db.or %112, %113 : !db.nullable<i1>, !db.nullable<i1>
      %115 = db.and %76, %111, %114, %85 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %116 = db.compare eq %51 : !db.nullable<!db.string>, %11 : !db.string
      %117 = db.compare eq %51 : !db.nullable<!db.string>, %10 : !db.string
      %118 = db.or %116, %117 : !db.nullable<i1>, !db.nullable<i1>
      %119 = db.compare eq %56 : !db.nullable<!db.string>, %9 : !db.string
      %120 = db.compare eq %56 : !db.nullable<!db.string>, %8 : !db.string
      %121 = db.or %119, %120 : !db.nullable<i1>, !db.nullable<i1>
      %122 = db.and %76, %118, %121, %64 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %123 = db.or %101, %108, %115, %122 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %124 = db.or %94, %123 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %124 : !db.nullable<i1>
    } attributes {evaluationCost = 8.010000e+03 : f64, rows = 3.600000e+01 : f64, selectivity = 9.765625E-4 : f64}
    %3 = dbq.aggregate %2 [@item::@i_manufact__notnull] computes : [@tmp_attr::@count_0({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %8 = relalg.count %arg0
      tuples.return %8 : i64
    } strategy = hash attributes {rows = 3.600000e+01 : f64}
    %4 = dbq.join single %0, %3  on [@i1::@i_manufact] = [@item::@i_manufact__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@singlejoin::@sjattr({type = !db.nullable<i64>})=[@tmp_attr::@count_0]} strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 1.343000e+03 : f64}
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %8 = db.constant(0 : i64) : i64
      %9 = tuples.getcol %arg0 @singlejoin::@sjattr : !db.nullable<i64>
      %10 = db.isnull %9 : <i64>
      %11 = db.nullable_get_val %9 : <i64>
      %12 = arith.select %10, %8, %11 : i64
      %13 = db.as_nullable %12 : i64 -> <i64>
      %14 = db.compare gt %13 : !db.nullable<i64>, %8 : i64
      tuples.return %14 : !db.nullable<i1>
    } attributes {evaluationCost = 1.001000e+03 : f64, rows = 1.343000e+03 : f64}
    %6 = dbq.project distinct [@i1::@i_product_name] %5 {rows = 1.343000e+03 : f64}
    %7 = dbq.topk 100 %6 [(@i1::@i_product_name,asc)] strategy = heap
    dbq.result %7 [@i1::@i_product_name] => ["i_product_name"] : !subop.local_table<[i_product_name$0 : !db.nullable<!db.char<50>>], ["i_product_name"]> {result_id = 0 : i32}
    return
  }
}

