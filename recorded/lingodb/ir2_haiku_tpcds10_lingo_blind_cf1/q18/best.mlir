module {
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = i32, cs_bill_customer_sk = i32, cs_coupon_amt = !db.nullable<!db.decimal<7, 2>>, cs_item_sk = i32, cs_list_price = !db.nullable<!db.decimal<7, 2>>, cs_net_profit = !db.nullable<!db.decimal<7, 2>>, cs_quantity = !db.nullable<i32>, cs_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_sold_date_sk = i32}}
  dbq.table @customer {columns = {c_birth_year = !db.nullable<i32>, c_current_addr_sk = i32, c_current_cdemo_sk = i32, c_customer_sk = i32}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_country = !db.nullable<!db.string>, ca_county = !db.nullable<!db.string>, ca_state = !db.char<2>}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32, cd_dep_count = !db.nullable<i32>}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @item {columns = {i_item_id = !db.char<16>, i_item_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64, virtual} strategy = full columns: {i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.920800e+06 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64, virtual} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2001", "d_year not null", "d_year not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D1070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_bill_cdemo_sk not null", "cs_bill_customer_sk not null", "cs_sold_date_sk not null", "cs_bill_cdemo_sk not null", "cs_bill_customer_sk not null"], rows = 14232496.22265625 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk__notnull({type = i32}), cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk__notnull({type = i32}), cs_coupon_amt => @catalog_sales::@cs_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_list_price => @catalog_sales::@cs_list_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_net_profit => @catalog_sales::@cs_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), cs_quantity => @catalog_sales::@cs_quantity({type = !db.nullable<i32>}), cs_sales_price => @catalog_sales::@cs_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000100000000000000063735F62696C6C5F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000100000000000000063735F62696C6C5F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %2, %3  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 55595.688369750977 : f64}
    %5 = dbq.scan  {pushdown = ["cd_gender not null", "cd_gender == 'M'", "cd_gender not null", "cd_education_status not null", "cd_education_status == '4 yr Degree'", "cd_gender not null"], rows = 140683.59375 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = i32}), cd_dep_count => @cd1::@cd_dep_count({type = !db.nullable<i32>})} datasource: "0000FEFF00000600000000000000FEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E64657200000100000000000000000001000200000200030000000000000000000300040001000000000000004D0400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F7374617475730000010000000000000000000100020000020003000000000000000000030004000B0000000000000034207972204465677265650400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %4, %5  on [@catalog_sales::@cs_bill_cdemo_sk__notnull] = [@cd1::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 4071.9498317688704 : f64}
    %7 = dbq.scan  {pushdown = ["c_current_cdemo_sk not null", "c_current_addr_sk not null", "c_birth_month not null", "c_birth_month in (6, 8, 3, 11, 9, 10)", "c_birth_month not null", "c_current_cdemo_sk not null", "c_current_addr_sk not null", "c_birth_month not null"], rows = 242675.78125 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_birth_year => @customer::@c_birth_year({type = !db.nullable<i32>}), c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk__notnull({type = i32}), c_customer_sk => @customer::@c_customer_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00001200000000000000635F63757272656E745F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000635F62697274685F6D6F6E746800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000635F62697274685F6D6F6E746800000100000000000000000001000200070200030001000000000000000300040000000000000000000400050001000000000000000500060006000000000000000600000000000000080000000000000003000000000000000B0000000000000009000000000000000A000000000000000600FFFFFEFF00000D00000000000000635F62697274685F6D6F6E746800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000635F62697274685F6D6F6E746800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.join inner %6, %7  on [@catalog_sales::@cs_bill_customer_sk__notnull] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1976.3272132706334 : f64}
    %9 = dbq.scan  {pushdown = ["ca_state not null", "ca_state in ('AR', 'TN', 'KS', 'TX', 'SD', 'NY', 'IN')", "ca_state not null", "ca_state not null"], rows = 60058.59375 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_country => @customer_address::@ca_country({type = !db.nullable<!db.string>}), ca_county => @customer_address::@ca_county({type = !db.nullable<!db.string>}), ca_state => @customer_address::@ca_state__notnull({type = !db.char<2>})} datasource: "0000FEFF00000400000000000000FEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000080000000000000063615F73746174650000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000700000000000000020000000000000041520200000000000000544E02000000000000004B53020000000000000054580200000000000000534402000000000000004E590200000000000000494E0600FFFFFEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@customer::@c_current_addr_sk__notnull] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 474.78173287556228 : f64}
    %11 = dbq.join inner %1, %10  on [@cd2::@cd_demo_sk] = [@customer::@c_current_cdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer_demographics.pk", nulls_equal = [0 : i8], rows = 474.78173287556223 : f64, table = "customer_demographics"}
    %12 = dbq.join inner %0, %11  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "item.pk", nulls_equal = [0 : i8], rows = 474.78173287556228 : f64, table = "item"}
    %13 = dbq.map %12 computes : [@aggMap::@tmp_attr_u_7({type = !db.nullable<!db.decimal<12, 2>>}),@aggMap::@tmp_attr_u_8({type = !db.nullable<!db.decimal<12, 2>>}),@aggMap::@tmp_attr_u_9({type = !db.nullable<!db.decimal<12, 2>>}),@aggMap::@tmp_attr_u_10({type = !db.nullable<!db.decimal<12, 2>>}),@aggMap::@tmp_attr_u_11({type = !db.nullable<!db.decimal<12, 2>>}),@aggMap::@tmp_attr_u_12({type = !db.nullable<!db.decimal<12, 2>>}),@aggMap::@tmp_attr_u_13({type = !db.nullable<!db.decimal<12, 2>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
      %49 = db.cast %48 : !db.nullable<i32> -> !db.nullable<!db.decimal<12, 2>>
      %50 = tuples.getcol %arg0 @catalog_sales::@cs_list_price : !db.nullable<!db.decimal<7, 2>>
      %51 = db.cast %50 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<12, 2>>
      %52 = tuples.getcol %arg0 @catalog_sales::@cs_coupon_amt : !db.nullable<!db.decimal<7, 2>>
      %53 = db.cast %52 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<12, 2>>
      %54 = tuples.getcol %arg0 @catalog_sales::@cs_sales_price : !db.nullable<!db.decimal<7, 2>>
      %55 = db.cast %54 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<12, 2>>
      %56 = tuples.getcol %arg0 @catalog_sales::@cs_net_profit : !db.nullable<!db.decimal<7, 2>>
      %57 = db.cast %56 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<12, 2>>
      %58 = tuples.getcol %arg0 @customer::@c_birth_year : !db.nullable<i32>
      %59 = db.cast %58 : !db.nullable<i32> -> !db.nullable<!db.decimal<12, 2>>
      %60 = tuples.getcol %arg0 @cd1::@cd_dep_count : !db.nullable<i32>
      %61 = db.cast %60 : !db.nullable<i32> -> !db.nullable<!db.decimal<12, 2>>
      tuples.return %49, %51, %53, %55, %57, %59, %61 : !db.nullable<!db.decimal<12, 2>>, !db.nullable<!db.decimal<12, 2>>, !db.nullable<!db.decimal<12, 2>>, !db.nullable<!db.decimal<12, 2>>, !db.nullable<!db.decimal<12, 2>>, !db.nullable<!db.decimal<12, 2>>, !db.nullable<!db.decimal<12, 2>>
    } attributes {rows = 474.78173287556228 : f64}
    %14 = dbq.aggregate %13 [@item::@i_item_id,@customer_address::@ca_country,@customer_address::@ca_state__notnull,@customer_address::@ca_county] computes : [@groupingSetAgg_0::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_0::@avg_0_count({type = i64}),@groupingSetAgg_0::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_0::@avg_1_count({type = i64}),@groupingSetAgg_0::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_0::@avg_2_count({type = i64}),@groupingSetAgg_0::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_0::@avg_3_count({type = i64}),@groupingSetAgg_0::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_0::@avg_4_count({type = i64}),@groupingSetAgg_0::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_0::@avg_5_count({type = i64}),@groupingSetAgg_0::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_0::@avg_6_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %48 = relalg.aggrfn sum @aggMap::@tmp_attr_u_7 %arg0 : !db.nullable<!db.decimal<12, 2>>
      %49 = relalg.aggrfn count @aggMap::@tmp_attr_u_7 %arg0 : i64
      %50 = relalg.aggrfn sum @aggMap::@tmp_attr_u_8 %arg0 : !db.nullable<!db.decimal<12, 2>>
      %51 = relalg.aggrfn count @aggMap::@tmp_attr_u_8 %arg0 : i64
      %52 = relalg.aggrfn sum @aggMap::@tmp_attr_u_9 %arg0 : !db.nullable<!db.decimal<12, 2>>
      %53 = relalg.aggrfn count @aggMap::@tmp_attr_u_9 %arg0 : i64
      %54 = relalg.aggrfn sum @aggMap::@tmp_attr_u_10 %arg0 : !db.nullable<!db.decimal<12, 2>>
      %55 = relalg.aggrfn count @aggMap::@tmp_attr_u_10 %arg0 : i64
      %56 = relalg.aggrfn sum @aggMap::@tmp_attr_u_11 %arg0 : !db.nullable<!db.decimal<12, 2>>
      %57 = relalg.aggrfn count @aggMap::@tmp_attr_u_11 %arg0 : i64
      %58 = relalg.aggrfn sum @aggMap::@tmp_attr_u_12 %arg0 : !db.nullable<!db.decimal<12, 2>>
      %59 = relalg.aggrfn count @aggMap::@tmp_attr_u_12 %arg0 : i64
      %60 = relalg.aggrfn sum @aggMap::@tmp_attr_u_13 %arg0 : !db.nullable<!db.decimal<12, 2>>
      %61 = relalg.aggrfn count @aggMap::@tmp_attr_u_13 %arg0 : i64
      tuples.return %48, %49, %50, %51, %52, %53, %54, %55, %56, %57, %58, %59, %60, %61 : !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64
    } strategy = hash attributes {rows = 474.78173287556228 : f64}
    %15:2 = dbq.tmp %14 [@item::@i_item_id,@groupingSetAgg_0::@avg_4_count,@customer_address::@ca_state__notnull,@groupingSetAgg_0::@avg_2_sum,@groupingSetAgg_0::@avg_0_sum,@groupingSetAgg_0::@avg_6_sum,@groupingSetAgg_0::@avg_3_count,@groupingSetAgg_0::@avg_4_sum,@customer_address::@ca_country,@groupingSetAgg_0::@avg_5_count,@groupingSetAgg_0::@avg_1_sum,@groupingSetAgg_0::@avg_0_count,@groupingSetAgg_0::@avg_3_sum,@groupingSetAgg_0::@avg_1_count,@groupingSetAgg_0::@avg_5_sum,@groupingSetAgg_0::@avg_2_count,@groupingSetAgg_0::@avg_6_count,@customer_address::@ca_county] -> !tuples.tuplestream, !tuples.tuplestream
    %16 = dbq.map %15#1 computes : [@groupingSetAgg_0::@avg_0({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_0::@avg_1({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_0::@avg_2({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_0::@avg_3({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_0::@avg_4({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_0::@avg_5({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_0::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_0_sum : !db.nullable<!db.decimal<12, 2>>
      %49 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_0_count : i64
      %50 = db.cast %49 : i64 -> !db.decimal<19, 0>
      %51 = db.div %48 : !db.nullable<!db.decimal<12, 2>>, %50 : !db.decimal<19, 0>
      %52 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_1_sum : !db.nullable<!db.decimal<12, 2>>
      %53 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_1_count : i64
      %54 = db.cast %53 : i64 -> !db.decimal<19, 0>
      %55 = db.div %52 : !db.nullable<!db.decimal<12, 2>>, %54 : !db.decimal<19, 0>
      %56 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_2_sum : !db.nullable<!db.decimal<12, 2>>
      %57 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_2_count : i64
      %58 = db.cast %57 : i64 -> !db.decimal<19, 0>
      %59 = db.div %56 : !db.nullable<!db.decimal<12, 2>>, %58 : !db.decimal<19, 0>
      %60 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_3_sum : !db.nullable<!db.decimal<12, 2>>
      %61 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_3_count : i64
      %62 = db.cast %61 : i64 -> !db.decimal<19, 0>
      %63 = db.div %60 : !db.nullable<!db.decimal<12, 2>>, %62 : !db.decimal<19, 0>
      %64 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_4_sum : !db.nullable<!db.decimal<12, 2>>
      %65 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_4_count : i64
      %66 = db.cast %65 : i64 -> !db.decimal<19, 0>
      %67 = db.div %64 : !db.nullable<!db.decimal<12, 2>>, %66 : !db.decimal<19, 0>
      %68 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_5_sum : !db.nullable<!db.decimal<12, 2>>
      %69 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_5_count : i64
      %70 = db.cast %69 : i64 -> !db.decimal<19, 0>
      %71 = db.div %68 : !db.nullable<!db.decimal<12, 2>>, %70 : !db.decimal<19, 0>
      %72 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_6_sum : !db.nullable<!db.decimal<12, 2>>
      %73 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_6_count : i64
      %74 = db.cast %73 : i64 -> !db.decimal<19, 0>
      %75 = db.div %72 : !db.nullable<!db.decimal<12, 2>>, %74 : !db.decimal<19, 0>
      tuples.return %51, %55, %59, %63, %67, %71, %75 : !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>
    } attributes {rows = 474.78173287556228 : f64}
    %17 = dbq.map %16 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.char<16>>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<!db.string>}),@groupingSetMapToNull_0::@tmp_2__notnull({type = !db.char<2>}),@groupingSetMapToNull_0::@tmp_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @item::@i_item_id : !db.char<16>
      %49 = db.as_nullable %48 : !db.char<16> -> <!db.char<16>>
      %50 = tuples.getcol %arg0 @customer_address::@ca_country : !db.nullable<!db.string>
      %51 = tuples.getcol %arg0 @customer_address::@ca_state__notnull : !db.char<2>
      %52 = tuples.getcol %arg0 @customer_address::@ca_county : !db.nullable<!db.string>
      tuples.return %49, %50, %51, %52 : !db.nullable<!db.char<16>>, !db.nullable<!db.string>, !db.char<2>, !db.nullable<!db.string>
    } attributes {rows = 474.78173287556228 : f64}
    %18 = dbq.map %17 computes : [@aggMap::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 474.78173287556228 : f64}
    %19 = dbq.map %18 computes : [@groupingSetMapToNull_0::@tmp_2({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @groupingSetMapToNull_0::@tmp_2__notnull : !db.char<2>
      %49 = db.as_nullable %48 : !db.char<2> -> <!db.char<2>>
      tuples.return %49 : !db.nullable<!db.char<2>>
    }
    %20 = dbq.aggregate %15#0 [@item::@i_item_id,@customer_address::@ca_country,@customer_address::@ca_state__notnull] computes : [@groupingSetAgg_1::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_1::@avg_0_count({type = i64}),@groupingSetAgg_1::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_1::@avg_1_count({type = i64}),@groupingSetAgg_1::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_1::@avg_2_count({type = i64}),@groupingSetAgg_1::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_1::@avg_3_count({type = i64}),@groupingSetAgg_1::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_1::@avg_4_count({type = i64}),@groupingSetAgg_1::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_1::@avg_5_count({type = i64}),@groupingSetAgg_1::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_1::@avg_6_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %48 = relalg.aggrfn sum @groupingSetAgg_0::@avg_0_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %49 = relalg.aggrfn sum @groupingSetAgg_0::@avg_0_count %arg0 : i64
      %50 = relalg.aggrfn sum @groupingSetAgg_0::@avg_1_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %51 = relalg.aggrfn sum @groupingSetAgg_0::@avg_1_count %arg0 : i64
      %52 = relalg.aggrfn sum @groupingSetAgg_0::@avg_2_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %53 = relalg.aggrfn sum @groupingSetAgg_0::@avg_2_count %arg0 : i64
      %54 = relalg.aggrfn sum @groupingSetAgg_0::@avg_3_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %55 = relalg.aggrfn sum @groupingSetAgg_0::@avg_3_count %arg0 : i64
      %56 = relalg.aggrfn sum @groupingSetAgg_0::@avg_4_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %57 = relalg.aggrfn sum @groupingSetAgg_0::@avg_4_count %arg0 : i64
      %58 = relalg.aggrfn sum @groupingSetAgg_0::@avg_5_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %59 = relalg.aggrfn sum @groupingSetAgg_0::@avg_5_count %arg0 : i64
      %60 = relalg.aggrfn sum @groupingSetAgg_0::@avg_6_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %61 = relalg.aggrfn sum @groupingSetAgg_0::@avg_6_count %arg0 : i64
      tuples.return %48, %49, %50, %51, %52, %53, %54, %55, %56, %57, %58, %59, %60, %61 : !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64
    } strategy = hash attributes {rows = 474.78173287556228 : f64}
    %21:2 = dbq.tmp %20 [@item::@i_item_id,@customer_address::@ca_state__notnull,@groupingSetAgg_1::@avg_1_count,@groupingSetAgg_1::@avg_2_sum,@groupingSetAgg_1::@avg_6_sum,@customer_address::@ca_country,@groupingSetAgg_1::@avg_4_sum,@groupingSetAgg_1::@avg_2_count,@groupingSetAgg_1::@avg_4_count,@groupingSetAgg_1::@avg_5_sum,@groupingSetAgg_1::@avg_3_count,@groupingSetAgg_1::@avg_1_sum,@groupingSetAgg_1::@avg_3_sum,@groupingSetAgg_1::@avg_0_count,@groupingSetAgg_1::@avg_5_count,@groupingSetAgg_1::@avg_6_count,@groupingSetAgg_1::@avg_0_sum] -> !tuples.tuplestream, !tuples.tuplestream
    %22 = dbq.map %21#1 computes : [@groupingSetAgg_1::@avg_0({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_1::@avg_1({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_1::@avg_2({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_1::@avg_3({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_1::@avg_4({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_1::@avg_5({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_1::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_0_sum : !db.nullable<!db.decimal<12, 2>>
      %49 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_0_count : i64
      %50 = db.cast %49 : i64 -> !db.decimal<19, 0>
      %51 = db.div %48 : !db.nullable<!db.decimal<12, 2>>, %50 : !db.decimal<19, 0>
      %52 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_1_sum : !db.nullable<!db.decimal<12, 2>>
      %53 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_1_count : i64
      %54 = db.cast %53 : i64 -> !db.decimal<19, 0>
      %55 = db.div %52 : !db.nullable<!db.decimal<12, 2>>, %54 : !db.decimal<19, 0>
      %56 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_2_sum : !db.nullable<!db.decimal<12, 2>>
      %57 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_2_count : i64
      %58 = db.cast %57 : i64 -> !db.decimal<19, 0>
      %59 = db.div %56 : !db.nullable<!db.decimal<12, 2>>, %58 : !db.decimal<19, 0>
      %60 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_3_sum : !db.nullable<!db.decimal<12, 2>>
      %61 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_3_count : i64
      %62 = db.cast %61 : i64 -> !db.decimal<19, 0>
      %63 = db.div %60 : !db.nullable<!db.decimal<12, 2>>, %62 : !db.decimal<19, 0>
      %64 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_4_sum : !db.nullable<!db.decimal<12, 2>>
      %65 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_4_count : i64
      %66 = db.cast %65 : i64 -> !db.decimal<19, 0>
      %67 = db.div %64 : !db.nullable<!db.decimal<12, 2>>, %66 : !db.decimal<19, 0>
      %68 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_5_sum : !db.nullable<!db.decimal<12, 2>>
      %69 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_5_count : i64
      %70 = db.cast %69 : i64 -> !db.decimal<19, 0>
      %71 = db.div %68 : !db.nullable<!db.decimal<12, 2>>, %70 : !db.decimal<19, 0>
      %72 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_6_sum : !db.nullable<!db.decimal<12, 2>>
      %73 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_6_count : i64
      %74 = db.cast %73 : i64 -> !db.decimal<19, 0>
      %75 = db.div %72 : !db.nullable<!db.decimal<12, 2>>, %74 : !db.decimal<19, 0>
      tuples.return %51, %55, %59, %63, %67, %71, %75 : !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>
    } attributes {rows = 474.78173287556228 : f64}
    %23 = dbq.map %22 computes : [@groupingSet_1::@tmp_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %48 = db.null : <!db.string>
      tuples.return %48 : !db.nullable<!db.string>
    } attributes {rows = 474.78173287556228 : f64}
    %24 = dbq.map %23 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.char<16>>}),@groupingSetMapToNull_1::@tmp_1({type = !db.nullable<!db.string>}),@groupingSetMapToNull_1::@tmp_2__notnull({type = !db.char<2>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @item::@i_item_id : !db.char<16>
      %49 = db.as_nullable %48 : !db.char<16> -> <!db.char<16>>
      %50 = tuples.getcol %arg0 @customer_address::@ca_country : !db.nullable<!db.string>
      %51 = tuples.getcol %arg0 @customer_address::@ca_state__notnull : !db.char<2>
      tuples.return %49, %50, %51 : !db.nullable<!db.char<16>>, !db.nullable<!db.string>, !db.char<2>
    } attributes {rows = 474.78173287556228 : f64}
    %25 = dbq.map %24 computes : [@aggMap::@intval8({type = i64})] (%arg0: !tuples.tuple){
      %c8_i64 = arith.constant 8 : i64
      tuples.return %c8_i64 : i64
    } attributes {rows = 474.78173287556228 : f64}
    %26 = dbq.map %25 computes : [@groupingSetMapToNull_1::@tmp_2({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @groupingSetMapToNull_1::@tmp_2__notnull : !db.char<2>
      %49 = db.as_nullable %48 : !db.char<2> -> <!db.char<2>>
      tuples.return %49 : !db.nullable<!db.char<2>>
    }
    %27 = dbq.fence %19, %26 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %48 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.char<16>>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSetMapToNull_1::@tmp_1], @rollupUnion1::@tmp_2({type = !db.nullable<!db.char<2>>})=[@groupingSetMapToNull_0::@tmp_2,@groupingSetMapToNull_1::@tmp_2], @rollupUnion1::@tmp_3({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_3,@groupingSet_1::@tmp_3], @rollupUnion1::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@groupingSetAgg_0::@avg_0_sum,@groupingSetAgg_1::@avg_0_sum], @rollupUnion1::@avg_0_count({type = i64})=[@groupingSetAgg_0::@avg_0_count,@groupingSetAgg_1::@avg_0_count], @rollupUnion1::@avg_0({type = !db.nullable<!db.decimal<31, 21>>})=[@groupingSetAgg_0::@avg_0,@groupingSetAgg_1::@avg_0], @rollupUnion1::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@groupingSetAgg_0::@avg_1_sum,@groupingSetAgg_1::@avg_1_sum], @rollupUnion1::@avg_1_count({type = i64})=[@groupingSetAgg_0::@avg_1_count,@groupingSetAgg_1::@avg_1_count], @rollupUnion1::@avg_1({type = !db.nullable<!db.decimal<31, 21>>})=[@groupingSetAgg_0::@avg_1,@groupingSetAgg_1::@avg_1], @rollupUnion1::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@groupingSetAgg_0::@avg_2_sum,@groupingSetAgg_1::@avg_2_sum], @rollupUnion1::@avg_2_count({type = i64})=[@groupingSetAgg_0::@avg_2_count,@groupingSetAgg_1::@avg_2_count], @rollupUnion1::@avg_2({type = !db.nullable<!db.decimal<31, 21>>})=[@groupingSetAgg_0::@avg_2,@groupingSetAgg_1::@avg_2], @rollupUnion1::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@groupingSetAgg_0::@avg_3_sum,@groupingSetAgg_1::@avg_3_sum], @rollupUnion1::@avg_3_count({type = i64})=[@groupingSetAgg_0::@avg_3_count,@groupingSetAgg_1::@avg_3_count], @rollupUnion1::@avg_3({type = !db.nullable<!db.decimal<31, 21>>})=[@groupingSetAgg_0::@avg_3,@groupingSetAgg_1::@avg_3], @rollupUnion1::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@groupingSetAgg_0::@avg_4_sum,@groupingSetAgg_1::@avg_4_sum], @rollupUnion1::@avg_4_count({type = i64})=[@groupingSetAgg_0::@avg_4_count,@groupingSetAgg_1::@avg_4_count], @rollupUnion1::@avg_4({type = !db.nullable<!db.decimal<31, 21>>})=[@groupingSetAgg_0::@avg_4,@groupingSetAgg_1::@avg_4], @rollupUnion1::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@groupingSetAgg_0::@avg_5_sum,@groupingSetAgg_1::@avg_5_sum], @rollupUnion1::@avg_5_count({type = i64})=[@groupingSetAgg_0::@avg_5_count,@groupingSetAgg_1::@avg_5_count], @rollupUnion1::@avg_5({type = !db.nullable<!db.decimal<31, 21>>})=[@groupingSetAgg_0::@avg_5,@groupingSetAgg_1::@avg_5], @rollupUnion1::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@groupingSetAgg_0::@avg_6_sum,@groupingSetAgg_1::@avg_6_sum], @rollupUnion1::@avg_6_count({type = i64})=[@groupingSetAgg_0::@avg_6_count,@groupingSetAgg_1::@avg_6_count], @rollupUnion1::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})=[@groupingSetAgg_0::@avg_6,@groupingSetAgg_1::@avg_6], @rollupUnion1::@intval0({type = i64})=[@aggMap::@intval0,@aggMap::@intval8]}
      tuples.return %48 : !tuples.tuplestream
    } attributes {rows = 949.56346575112457 : f64}
    %28 = dbq.aggregate %21#0 [@item::@i_item_id,@customer_address::@ca_country] computes : [@groupingSetAgg_2::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_2::@avg_0_count({type = i64}),@groupingSetAgg_2::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_2::@avg_1_count({type = i64}),@groupingSetAgg_2::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_2::@avg_2_count({type = i64}),@groupingSetAgg_2::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_2::@avg_3_count({type = i64}),@groupingSetAgg_2::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_2::@avg_4_count({type = i64}),@groupingSetAgg_2::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_2::@avg_5_count({type = i64}),@groupingSetAgg_2::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_2::@avg_6_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %48 = relalg.aggrfn sum @groupingSetAgg_1::@avg_0_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %49 = relalg.aggrfn sum @groupingSetAgg_1::@avg_0_count %arg0 : i64
      %50 = relalg.aggrfn sum @groupingSetAgg_1::@avg_1_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %51 = relalg.aggrfn sum @groupingSetAgg_1::@avg_1_count %arg0 : i64
      %52 = relalg.aggrfn sum @groupingSetAgg_1::@avg_2_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %53 = relalg.aggrfn sum @groupingSetAgg_1::@avg_2_count %arg0 : i64
      %54 = relalg.aggrfn sum @groupingSetAgg_1::@avg_3_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %55 = relalg.aggrfn sum @groupingSetAgg_1::@avg_3_count %arg0 : i64
      %56 = relalg.aggrfn sum @groupingSetAgg_1::@avg_4_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %57 = relalg.aggrfn sum @groupingSetAgg_1::@avg_4_count %arg0 : i64
      %58 = relalg.aggrfn sum @groupingSetAgg_1::@avg_5_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %59 = relalg.aggrfn sum @groupingSetAgg_1::@avg_5_count %arg0 : i64
      %60 = relalg.aggrfn sum @groupingSetAgg_1::@avg_6_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %61 = relalg.aggrfn sum @groupingSetAgg_1::@avg_6_count %arg0 : i64
      tuples.return %48, %49, %50, %51, %52, %53, %54, %55, %56, %57, %58, %59, %60, %61 : !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64
    } strategy = hash attributes {rows = 474.78173287556228 : f64}
    %29:2 = dbq.tmp %28 [@groupingSetAgg_2::@avg_6_sum,@item::@i_item_id,@groupingSetAgg_2::@avg_1_sum,@groupingSetAgg_2::@avg_5_sum,@groupingSetAgg_2::@avg_6_count,@groupingSetAgg_2::@avg_4_count,@groupingSetAgg_2::@avg_1_count,@customer_address::@ca_country,@groupingSetAgg_2::@avg_3_count,@groupingSetAgg_2::@avg_3_sum,@groupingSetAgg_2::@avg_0_count,@groupingSetAgg_2::@avg_2_sum,@groupingSetAgg_2::@avg_4_sum,@groupingSetAgg_2::@avg_0_sum,@groupingSetAgg_2::@avg_5_count,@groupingSetAgg_2::@avg_2_count] -> !tuples.tuplestream, !tuples.tuplestream
    %30 = dbq.map %29#1 computes : [@groupingSetAgg_2::@avg_0({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_2::@avg_1({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_2::@avg_2({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_2::@avg_3({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_2::@avg_4({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_2::@avg_5({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_2::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_0_sum : !db.nullable<!db.decimal<12, 2>>
      %49 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_0_count : i64
      %50 = db.cast %49 : i64 -> !db.decimal<19, 0>
      %51 = db.div %48 : !db.nullable<!db.decimal<12, 2>>, %50 : !db.decimal<19, 0>
      %52 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_1_sum : !db.nullable<!db.decimal<12, 2>>
      %53 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_1_count : i64
      %54 = db.cast %53 : i64 -> !db.decimal<19, 0>
      %55 = db.div %52 : !db.nullable<!db.decimal<12, 2>>, %54 : !db.decimal<19, 0>
      %56 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_2_sum : !db.nullable<!db.decimal<12, 2>>
      %57 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_2_count : i64
      %58 = db.cast %57 : i64 -> !db.decimal<19, 0>
      %59 = db.div %56 : !db.nullable<!db.decimal<12, 2>>, %58 : !db.decimal<19, 0>
      %60 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_3_sum : !db.nullable<!db.decimal<12, 2>>
      %61 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_3_count : i64
      %62 = db.cast %61 : i64 -> !db.decimal<19, 0>
      %63 = db.div %60 : !db.nullable<!db.decimal<12, 2>>, %62 : !db.decimal<19, 0>
      %64 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_4_sum : !db.nullable<!db.decimal<12, 2>>
      %65 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_4_count : i64
      %66 = db.cast %65 : i64 -> !db.decimal<19, 0>
      %67 = db.div %64 : !db.nullable<!db.decimal<12, 2>>, %66 : !db.decimal<19, 0>
      %68 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_5_sum : !db.nullable<!db.decimal<12, 2>>
      %69 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_5_count : i64
      %70 = db.cast %69 : i64 -> !db.decimal<19, 0>
      %71 = db.div %68 : !db.nullable<!db.decimal<12, 2>>, %70 : !db.decimal<19, 0>
      %72 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_6_sum : !db.nullable<!db.decimal<12, 2>>
      %73 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_6_count : i64
      %74 = db.cast %73 : i64 -> !db.decimal<19, 0>
      %75 = db.div %72 : !db.nullable<!db.decimal<12, 2>>, %74 : !db.decimal<19, 0>
      tuples.return %51, %55, %59, %63, %67, %71, %75 : !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>
    } attributes {rows = 474.78173287556228 : f64}
    %31 = dbq.map %30 computes : [@groupingSet_2::@tmp_2({type = !db.nullable<!db.char<2>>}),@groupingSet_2::@tmp_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %48 = db.null : <!db.char<2>>
      %49 = db.null : <!db.string>
      tuples.return %48, %49 : !db.nullable<!db.char<2>>, !db.nullable<!db.string>
    } attributes {rows = 474.78173287556228 : f64}
    %32 = dbq.map %31 computes : [@groupingSetMapToNull_2::@tmp_0({type = !db.nullable<!db.char<16>>}),@groupingSetMapToNull_2::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @item::@i_item_id : !db.char<16>
      %49 = db.as_nullable %48 : !db.char<16> -> <!db.char<16>>
      %50 = tuples.getcol %arg0 @customer_address::@ca_country : !db.nullable<!db.string>
      tuples.return %49, %50 : !db.nullable<!db.char<16>>, !db.nullable<!db.string>
    } attributes {rows = 474.78173287556228 : f64}
    %33 = dbq.map %32 computes : [@aggMap::@intval12({type = i64})] (%arg0: !tuples.tuple){
      %c12_i64 = arith.constant 12 : i64
      tuples.return %c12_i64 : i64
    } attributes {rows = 474.78173287556228 : f64}
    %34 = dbq.fence %27, %33 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %48 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.char<16>>})=[@rollupUnion1::@tmp_0,@groupingSetMapToNull_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_1,@groupingSetMapToNull_2::@tmp_1], @rollupUnion_u_12::@tmp_2({type = !db.nullable<!db.char<2>>})=[@rollupUnion1::@tmp_2,@groupingSet_2::@tmp_2], @rollupUnion_u_12::@tmp_3({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_3,@groupingSet_2::@tmp_3], @rollupUnion_u_12::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion1::@avg_0_sum,@groupingSetAgg_2::@avg_0_sum], @rollupUnion_u_12::@avg_0_count({type = i64})=[@rollupUnion1::@avg_0_count,@groupingSetAgg_2::@avg_0_count], @rollupUnion_u_12::@avg_0({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion1::@avg_0,@groupingSetAgg_2::@avg_0], @rollupUnion_u_12::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion1::@avg_1_sum,@groupingSetAgg_2::@avg_1_sum], @rollupUnion_u_12::@avg_1_count({type = i64})=[@rollupUnion1::@avg_1_count,@groupingSetAgg_2::@avg_1_count], @rollupUnion_u_12::@avg_1({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion1::@avg_1,@groupingSetAgg_2::@avg_1], @rollupUnion_u_12::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion1::@avg_2_sum,@groupingSetAgg_2::@avg_2_sum], @rollupUnion_u_12::@avg_2_count({type = i64})=[@rollupUnion1::@avg_2_count,@groupingSetAgg_2::@avg_2_count], @rollupUnion_u_12::@avg_2({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion1::@avg_2,@groupingSetAgg_2::@avg_2], @rollupUnion_u_12::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion1::@avg_3_sum,@groupingSetAgg_2::@avg_3_sum], @rollupUnion_u_12::@avg_3_count({type = i64})=[@rollupUnion1::@avg_3_count,@groupingSetAgg_2::@avg_3_count], @rollupUnion_u_12::@avg_3({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion1::@avg_3,@groupingSetAgg_2::@avg_3], @rollupUnion_u_12::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion1::@avg_4_sum,@groupingSetAgg_2::@avg_4_sum], @rollupUnion_u_12::@avg_4_count({type = i64})=[@rollupUnion1::@avg_4_count,@groupingSetAgg_2::@avg_4_count], @rollupUnion_u_12::@avg_4({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion1::@avg_4,@groupingSetAgg_2::@avg_4], @rollupUnion_u_12::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion1::@avg_5_sum,@groupingSetAgg_2::@avg_5_sum], @rollupUnion_u_12::@avg_5_count({type = i64})=[@rollupUnion1::@avg_5_count,@groupingSetAgg_2::@avg_5_count], @rollupUnion_u_12::@avg_5({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion1::@avg_5,@groupingSetAgg_2::@avg_5], @rollupUnion_u_12::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion1::@avg_6_sum,@groupingSetAgg_2::@avg_6_sum], @rollupUnion_u_12::@avg_6_count({type = i64})=[@rollupUnion1::@avg_6_count,@groupingSetAgg_2::@avg_6_count], @rollupUnion_u_12::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion1::@avg_6,@groupingSetAgg_2::@avg_6], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap::@intval12]}
      tuples.return %48 : !tuples.tuplestream
    } attributes {rows = 1424.3451986266869 : f64}
    %35 = dbq.aggregate %29#0 [@item::@i_item_id] computes : [@groupingSetAgg_3::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_3::@avg_0_count({type = i64}),@groupingSetAgg_3::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_3::@avg_1_count({type = i64}),@groupingSetAgg_3::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_3::@avg_2_count({type = i64}),@groupingSetAgg_3::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_3::@avg_3_count({type = i64}),@groupingSetAgg_3::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_3::@avg_4_count({type = i64}),@groupingSetAgg_3::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_3::@avg_5_count({type = i64}),@groupingSetAgg_3::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_3::@avg_6_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %48 = relalg.aggrfn sum @groupingSetAgg_2::@avg_0_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %49 = relalg.aggrfn sum @groupingSetAgg_2::@avg_0_count %arg0 : i64
      %50 = relalg.aggrfn sum @groupingSetAgg_2::@avg_1_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %51 = relalg.aggrfn sum @groupingSetAgg_2::@avg_1_count %arg0 : i64
      %52 = relalg.aggrfn sum @groupingSetAgg_2::@avg_2_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %53 = relalg.aggrfn sum @groupingSetAgg_2::@avg_2_count %arg0 : i64
      %54 = relalg.aggrfn sum @groupingSetAgg_2::@avg_3_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %55 = relalg.aggrfn sum @groupingSetAgg_2::@avg_3_count %arg0 : i64
      %56 = relalg.aggrfn sum @groupingSetAgg_2::@avg_4_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %57 = relalg.aggrfn sum @groupingSetAgg_2::@avg_4_count %arg0 : i64
      %58 = relalg.aggrfn sum @groupingSetAgg_2::@avg_5_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %59 = relalg.aggrfn sum @groupingSetAgg_2::@avg_5_count %arg0 : i64
      %60 = relalg.aggrfn sum @groupingSetAgg_2::@avg_6_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %61 = relalg.aggrfn sum @groupingSetAgg_2::@avg_6_count %arg0 : i64
      tuples.return %48, %49, %50, %51, %52, %53, %54, %55, %56, %57, %58, %59, %60, %61 : !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64
    } strategy = hash attributes {rows = 474.78173287556228 : f64}
    %36:2 = dbq.tmp %35 [@item::@i_item_id,@groupingSetAgg_3::@avg_0_count,@groupingSetAgg_3::@avg_2_sum,@groupingSetAgg_3::@avg_4_sum,@groupingSetAgg_3::@avg_0_sum,@groupingSetAgg_3::@avg_3_count,@groupingSetAgg_3::@avg_6_count,@groupingSetAgg_3::@avg_6_sum,@groupingSetAgg_3::@avg_1_count,@groupingSetAgg_3::@avg_3_sum,@groupingSetAgg_3::@avg_2_count,@groupingSetAgg_3::@avg_5_count,@groupingSetAgg_3::@avg_5_sum,@groupingSetAgg_3::@avg_4_count,@groupingSetAgg_3::@avg_1_sum] -> !tuples.tuplestream, !tuples.tuplestream
    %37 = dbq.map %36#1 computes : [@groupingSetAgg_3::@avg_0({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_3::@avg_1({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_3::@avg_2({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_3::@avg_3({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_3::@avg_4({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_3::@avg_5({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_3::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_0_sum : !db.nullable<!db.decimal<12, 2>>
      %49 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_0_count : i64
      %50 = db.cast %49 : i64 -> !db.decimal<19, 0>
      %51 = db.div %48 : !db.nullable<!db.decimal<12, 2>>, %50 : !db.decimal<19, 0>
      %52 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_1_sum : !db.nullable<!db.decimal<12, 2>>
      %53 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_1_count : i64
      %54 = db.cast %53 : i64 -> !db.decimal<19, 0>
      %55 = db.div %52 : !db.nullable<!db.decimal<12, 2>>, %54 : !db.decimal<19, 0>
      %56 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_2_sum : !db.nullable<!db.decimal<12, 2>>
      %57 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_2_count : i64
      %58 = db.cast %57 : i64 -> !db.decimal<19, 0>
      %59 = db.div %56 : !db.nullable<!db.decimal<12, 2>>, %58 : !db.decimal<19, 0>
      %60 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_3_sum : !db.nullable<!db.decimal<12, 2>>
      %61 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_3_count : i64
      %62 = db.cast %61 : i64 -> !db.decimal<19, 0>
      %63 = db.div %60 : !db.nullable<!db.decimal<12, 2>>, %62 : !db.decimal<19, 0>
      %64 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_4_sum : !db.nullable<!db.decimal<12, 2>>
      %65 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_4_count : i64
      %66 = db.cast %65 : i64 -> !db.decimal<19, 0>
      %67 = db.div %64 : !db.nullable<!db.decimal<12, 2>>, %66 : !db.decimal<19, 0>
      %68 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_5_sum : !db.nullable<!db.decimal<12, 2>>
      %69 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_5_count : i64
      %70 = db.cast %69 : i64 -> !db.decimal<19, 0>
      %71 = db.div %68 : !db.nullable<!db.decimal<12, 2>>, %70 : !db.decimal<19, 0>
      %72 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_6_sum : !db.nullable<!db.decimal<12, 2>>
      %73 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_6_count : i64
      %74 = db.cast %73 : i64 -> !db.decimal<19, 0>
      %75 = db.div %72 : !db.nullable<!db.decimal<12, 2>>, %74 : !db.decimal<19, 0>
      tuples.return %51, %55, %59, %63, %67, %71, %75 : !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>
    } attributes {rows = 474.78173287556228 : f64}
    %38 = dbq.map %37 computes : [@groupingSet_3::@tmp_1({type = !db.nullable<!db.string>}),@groupingSet_3::@tmp_2({type = !db.nullable<!db.char<2>>}),@groupingSet_3::@tmp_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %48 = db.null : <!db.string>
      %49 = db.null : <!db.char<2>>
      tuples.return %48, %49, %48 : !db.nullable<!db.string>, !db.nullable<!db.char<2>>, !db.nullable<!db.string>
    } attributes {rows = 474.78173287556228 : f64}
    %39 = dbq.map %38 computes : [@groupingSetMapToNull_3::@tmp_0({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @item::@i_item_id : !db.char<16>
      %49 = db.as_nullable %48 : !db.char<16> -> <!db.char<16>>
      tuples.return %49 : !db.nullable<!db.char<16>>
    } attributes {rows = 474.78173287556228 : f64}
    %40 = dbq.map %39 computes : [@aggMap::@intval14({type = i64})] (%arg0: !tuples.tuple){
      %c14_i64 = arith.constant 14 : i64
      tuples.return %c14_i64 : i64
    } attributes {rows = 474.78173287556228 : f64}
    %41 = dbq.fence %34, %40 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %48 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_23::@tmp_0({type = !db.nullable<!db.char<16>>})=[@rollupUnion_u_12::@tmp_0,@groupingSetMapToNull_3::@tmp_0], @rollupUnion_u_23::@tmp_1({type = !db.nullable<!db.string>})=[@rollupUnion_u_12::@tmp_1,@groupingSet_3::@tmp_1], @rollupUnion_u_23::@tmp_2({type = !db.nullable<!db.char<2>>})=[@rollupUnion_u_12::@tmp_2,@groupingSet_3::@tmp_2], @rollupUnion_u_23::@tmp_3({type = !db.nullable<!db.string>})=[@rollupUnion_u_12::@tmp_3,@groupingSet_3::@tmp_3], @rollupUnion_u_23::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_12::@avg_0_sum,@groupingSetAgg_3::@avg_0_sum], @rollupUnion_u_23::@avg_0_count({type = i64})=[@rollupUnion_u_12::@avg_0_count,@groupingSetAgg_3::@avg_0_count], @rollupUnion_u_23::@avg_0({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_12::@avg_0,@groupingSetAgg_3::@avg_0], @rollupUnion_u_23::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_12::@avg_1_sum,@groupingSetAgg_3::@avg_1_sum], @rollupUnion_u_23::@avg_1_count({type = i64})=[@rollupUnion_u_12::@avg_1_count,@groupingSetAgg_3::@avg_1_count], @rollupUnion_u_23::@avg_1({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_12::@avg_1,@groupingSetAgg_3::@avg_1], @rollupUnion_u_23::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_12::@avg_2_sum,@groupingSetAgg_3::@avg_2_sum], @rollupUnion_u_23::@avg_2_count({type = i64})=[@rollupUnion_u_12::@avg_2_count,@groupingSetAgg_3::@avg_2_count], @rollupUnion_u_23::@avg_2({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_12::@avg_2,@groupingSetAgg_3::@avg_2], @rollupUnion_u_23::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_12::@avg_3_sum,@groupingSetAgg_3::@avg_3_sum], @rollupUnion_u_23::@avg_3_count({type = i64})=[@rollupUnion_u_12::@avg_3_count,@groupingSetAgg_3::@avg_3_count], @rollupUnion_u_23::@avg_3({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_12::@avg_3,@groupingSetAgg_3::@avg_3], @rollupUnion_u_23::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_12::@avg_4_sum,@groupingSetAgg_3::@avg_4_sum], @rollupUnion_u_23::@avg_4_count({type = i64})=[@rollupUnion_u_12::@avg_4_count,@groupingSetAgg_3::@avg_4_count], @rollupUnion_u_23::@avg_4({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_12::@avg_4,@groupingSetAgg_3::@avg_4], @rollupUnion_u_23::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_12::@avg_5_sum,@groupingSetAgg_3::@avg_5_sum], @rollupUnion_u_23::@avg_5_count({type = i64})=[@rollupUnion_u_12::@avg_5_count,@groupingSetAgg_3::@avg_5_count], @rollupUnion_u_23::@avg_5({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_12::@avg_5,@groupingSetAgg_3::@avg_5], @rollupUnion_u_23::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_12::@avg_6_sum,@groupingSetAgg_3::@avg_6_sum], @rollupUnion_u_23::@avg_6_count({type = i64})=[@rollupUnion_u_12::@avg_6_count,@groupingSetAgg_3::@avg_6_count], @rollupUnion_u_23::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_12::@avg_6,@groupingSetAgg_3::@avg_6], @rollupUnion_u_23::@intval0({type = i64})=[@rollupUnion_u_12::@intval0,@aggMap::@intval14]}
      tuples.return %48 : !tuples.tuplestream
    } attributes {rows = 1899.1269315022491 : f64}
    %42 = dbq.aggregate %36#0 [] computes : [@groupingSetAgg_4::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_4::@avg_0_count({type = i64}),@groupingSetAgg_4::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_4::@avg_1_count({type = i64}),@groupingSetAgg_4::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_4::@avg_2_count({type = i64}),@groupingSetAgg_4::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_4::@avg_3_count({type = i64}),@groupingSetAgg_4::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_4::@avg_4_count({type = i64}),@groupingSetAgg_4::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_4::@avg_5_count({type = i64}),@groupingSetAgg_4::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>}),@groupingSetAgg_4::@avg_6_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %48 = relalg.aggrfn sum @groupingSetAgg_3::@avg_0_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %49 = relalg.aggrfn sum @groupingSetAgg_3::@avg_0_count %arg0 : i64
      %50 = relalg.aggrfn sum @groupingSetAgg_3::@avg_1_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %51 = relalg.aggrfn sum @groupingSetAgg_3::@avg_1_count %arg0 : i64
      %52 = relalg.aggrfn sum @groupingSetAgg_3::@avg_2_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %53 = relalg.aggrfn sum @groupingSetAgg_3::@avg_2_count %arg0 : i64
      %54 = relalg.aggrfn sum @groupingSetAgg_3::@avg_3_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %55 = relalg.aggrfn sum @groupingSetAgg_3::@avg_3_count %arg0 : i64
      %56 = relalg.aggrfn sum @groupingSetAgg_3::@avg_4_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %57 = relalg.aggrfn sum @groupingSetAgg_3::@avg_4_count %arg0 : i64
      %58 = relalg.aggrfn sum @groupingSetAgg_3::@avg_5_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %59 = relalg.aggrfn sum @groupingSetAgg_3::@avg_5_count %arg0 : i64
      %60 = relalg.aggrfn sum @groupingSetAgg_3::@avg_6_sum %arg0 : !db.nullable<!db.decimal<12, 2>>
      %61 = relalg.aggrfn sum @groupingSetAgg_3::@avg_6_count %arg0 : i64
      tuples.return %48, %49, %50, %51, %52, %53, %54, %55, %56, %57, %58, %59, %60, %61 : !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64, !db.nullable<!db.decimal<12, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %43 = dbq.map %42 computes : [@groupingSetAgg_4::@avg_0({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_4::@avg_1({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_4::@avg_2({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_4::@avg_3({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_4::@avg_4({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_4::@avg_5({type = !db.nullable<!db.decimal<31, 21>>}),@groupingSetAgg_4::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})] (%arg0: !tuples.tuple){
      %48 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_0_sum : !db.nullable<!db.decimal<12, 2>>
      %49 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_0_count : i64
      %50 = db.cast %49 : i64 -> !db.decimal<19, 0>
      %51 = db.div %48 : !db.nullable<!db.decimal<12, 2>>, %50 : !db.decimal<19, 0>
      %52 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_1_sum : !db.nullable<!db.decimal<12, 2>>
      %53 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_1_count : i64
      %54 = db.cast %53 : i64 -> !db.decimal<19, 0>
      %55 = db.div %52 : !db.nullable<!db.decimal<12, 2>>, %54 : !db.decimal<19, 0>
      %56 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_2_sum : !db.nullable<!db.decimal<12, 2>>
      %57 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_2_count : i64
      %58 = db.cast %57 : i64 -> !db.decimal<19, 0>
      %59 = db.div %56 : !db.nullable<!db.decimal<12, 2>>, %58 : !db.decimal<19, 0>
      %60 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_3_sum : !db.nullable<!db.decimal<12, 2>>
      %61 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_3_count : i64
      %62 = db.cast %61 : i64 -> !db.decimal<19, 0>
      %63 = db.div %60 : !db.nullable<!db.decimal<12, 2>>, %62 : !db.decimal<19, 0>
      %64 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_4_sum : !db.nullable<!db.decimal<12, 2>>
      %65 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_4_count : i64
      %66 = db.cast %65 : i64 -> !db.decimal<19, 0>
      %67 = db.div %64 : !db.nullable<!db.decimal<12, 2>>, %66 : !db.decimal<19, 0>
      %68 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_5_sum : !db.nullable<!db.decimal<12, 2>>
      %69 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_5_count : i64
      %70 = db.cast %69 : i64 -> !db.decimal<19, 0>
      %71 = db.div %68 : !db.nullable<!db.decimal<12, 2>>, %70 : !db.decimal<19, 0>
      %72 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_6_sum : !db.nullable<!db.decimal<12, 2>>
      %73 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_6_count : i64
      %74 = db.cast %73 : i64 -> !db.decimal<19, 0>
      %75 = db.div %72 : !db.nullable<!db.decimal<12, 2>>, %74 : !db.decimal<19, 0>
      tuples.return %51, %55, %59, %63, %67, %71, %75 : !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>, !db.nullable<!db.decimal<31, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %44 = dbq.map %43 computes : [@groupingSet_4::@tmp_0({type = !db.nullable<!db.char<16>>}),@groupingSet_4::@tmp_1({type = !db.nullable<!db.string>}),@groupingSet_4::@tmp_2({type = !db.nullable<!db.char<2>>}),@groupingSet_4::@tmp_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %48 = db.null : <!db.char<16>>
      %49 = db.null : <!db.string>
      %50 = db.null : <!db.char<2>>
      tuples.return %48, %49, %50, %49 : !db.nullable<!db.char<16>>, !db.nullable<!db.string>, !db.nullable<!db.char<2>>, !db.nullable<!db.string>
    } attributes {rows = 1.000000e+00 : f64}
    %45 = dbq.map %44 computes : [@aggMap::@intval15({type = i64})] (%arg0: !tuples.tuple){
      %c15_i64 = arith.constant 15 : i64
      tuples.return %c15_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %46 = dbq.fence %41, %45 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %48 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_34::@tmp_0({type = !db.nullable<!db.char<16>>})=[@rollupUnion_u_23::@tmp_0,@groupingSet_4::@tmp_0], @rollupUnion_u_34::@tmp_1({type = !db.nullable<!db.string>})=[@rollupUnion_u_23::@tmp_1,@groupingSet_4::@tmp_1], @rollupUnion_u_34::@tmp_2({type = !db.nullable<!db.char<2>>})=[@rollupUnion_u_23::@tmp_2,@groupingSet_4::@tmp_2], @rollupUnion_u_34::@tmp_3({type = !db.nullable<!db.string>})=[@rollupUnion_u_23::@tmp_3,@groupingSet_4::@tmp_3], @rollupUnion_u_34::@avg_0_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_23::@avg_0_sum,@groupingSetAgg_4::@avg_0_sum], @rollupUnion_u_34::@avg_0_count({type = i64})=[@rollupUnion_u_23::@avg_0_count,@groupingSetAgg_4::@avg_0_count], @rollupUnion_u_34::@avg_0({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_23::@avg_0,@groupingSetAgg_4::@avg_0], @rollupUnion_u_34::@avg_1_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_23::@avg_1_sum,@groupingSetAgg_4::@avg_1_sum], @rollupUnion_u_34::@avg_1_count({type = i64})=[@rollupUnion_u_23::@avg_1_count,@groupingSetAgg_4::@avg_1_count], @rollupUnion_u_34::@avg_1({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_23::@avg_1,@groupingSetAgg_4::@avg_1], @rollupUnion_u_34::@avg_2_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_23::@avg_2_sum,@groupingSetAgg_4::@avg_2_sum], @rollupUnion_u_34::@avg_2_count({type = i64})=[@rollupUnion_u_23::@avg_2_count,@groupingSetAgg_4::@avg_2_count], @rollupUnion_u_34::@avg_2({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_23::@avg_2,@groupingSetAgg_4::@avg_2], @rollupUnion_u_34::@avg_3_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_23::@avg_3_sum,@groupingSetAgg_4::@avg_3_sum], @rollupUnion_u_34::@avg_3_count({type = i64})=[@rollupUnion_u_23::@avg_3_count,@groupingSetAgg_4::@avg_3_count], @rollupUnion_u_34::@avg_3({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_23::@avg_3,@groupingSetAgg_4::@avg_3], @rollupUnion_u_34::@avg_4_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_23::@avg_4_sum,@groupingSetAgg_4::@avg_4_sum], @rollupUnion_u_34::@avg_4_count({type = i64})=[@rollupUnion_u_23::@avg_4_count,@groupingSetAgg_4::@avg_4_count], @rollupUnion_u_34::@avg_4({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_23::@avg_4,@groupingSetAgg_4::@avg_4], @rollupUnion_u_34::@avg_5_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_23::@avg_5_sum,@groupingSetAgg_4::@avg_5_sum], @rollupUnion_u_34::@avg_5_count({type = i64})=[@rollupUnion_u_23::@avg_5_count,@groupingSetAgg_4::@avg_5_count], @rollupUnion_u_34::@avg_5({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_23::@avg_5,@groupingSetAgg_4::@avg_5], @rollupUnion_u_34::@avg_6_sum({type = !db.nullable<!db.decimal<12, 2>>})=[@rollupUnion_u_23::@avg_6_sum,@groupingSetAgg_4::@avg_6_sum], @rollupUnion_u_34::@avg_6_count({type = i64})=[@rollupUnion_u_23::@avg_6_count,@groupingSetAgg_4::@avg_6_count], @rollupUnion_u_34::@avg_6({type = !db.nullable<!db.decimal<31, 21>>})=[@rollupUnion_u_23::@avg_6,@groupingSetAgg_4::@avg_6], @rollupUnion_u_34::@intval0({type = i64})=[@rollupUnion_u_23::@intval0,@aggMap::@intval15]}
      tuples.return %48 : !tuples.tuplestream
    } attributes {rows = 1900.1269315022491 : f64}
    %47 = dbq.topk 100 %46 [(@rollupUnion_u_34::@tmp_1,asc),(@rollupUnion_u_34::@tmp_2,asc),(@rollupUnion_u_34::@tmp_3,asc),(@rollupUnion_u_34::@tmp_0,asc)] strategy = heap
    dbq.result %47 [@rollupUnion_u_34::@tmp_0,@rollupUnion_u_34::@tmp_1,@rollupUnion_u_34::@tmp_2,@rollupUnion_u_34::@tmp_3,@rollupUnion_u_34::@avg_0,@rollupUnion_u_34::@avg_1,@rollupUnion_u_34::@avg_2,@rollupUnion_u_34::@avg_3,@rollupUnion_u_34::@avg_4,@rollupUnion_u_34::@avg_5,@rollupUnion_u_34::@avg_6] => ["i_item_id", "ca_country", "ca_state", "ca_county", "agg1", "agg2", "agg3", "agg4", "agg5", "agg6", "agg7"] : !subop.local_table<[tmp_0$0 : !db.nullable<!db.char<16>>, tmp_1$0 : !db.nullable<!db.string>, tmp_2$0 : !db.nullable<!db.char<2>>, tmp_3$0 : !db.nullable<!db.string>, avg_0$0 : !db.nullable<!db.decimal<31, 21>>, avg_1$0 : !db.nullable<!db.decimal<31, 21>>, avg_2$0 : !db.nullable<!db.decimal<31, 21>>, avg_3$0 : !db.nullable<!db.decimal<31, 21>>, avg_4$0 : !db.nullable<!db.decimal<31, 21>>, avg_5$0 : !db.nullable<!db.decimal<31, 21>>, avg_6$0 : !db.nullable<!db.decimal<31, 21>>], ["i_item_id", "ca_country", "ca_state", "ca_county", "agg1", "agg2", "agg3", "agg4", "agg5", "agg6", "agg7"]> {result_id = 0 : i32}
    return
  }
}

