module {
  dbq.table @reason {columns = {r_reason_sk = i32}}
  dbq.table @store_returns {columns = {sr_addr_sk = !db.nullable<i32>, sr_cdemo_sk = !db.nullable<i32>, sr_customer_sk = !db.nullable<i32>, sr_fee = !db.nullable<!db.decimal<7, 2>>, sr_hdemo_sk = !db.nullable<i32>, sr_item_sk = i32, sr_net_loss = !db.nullable<!db.decimal<7, 2>>, sr_reason_sk = i32, sr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, sr_return_amt = !db.nullable<!db.decimal<7, 2>>, sr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, sr_return_quantity = !db.nullable<i32>, sr_return_ship_cost = !db.nullable<!db.decimal<7, 2>>, sr_return_tax = !db.nullable<!db.decimal<7, 2>>, sr_return_time_sk = !db.nullable<i32>, sr_returned_date_sk = !db.nullable<i32>, sr_reversed_charge = !db.nullable<!db.decimal<7, 2>>, sr_store_credit = !db.nullable<!db.decimal<7, 2>>, sr_store_sk = !db.nullable<i32>, sr_ticket_number = i32}}
  dbq.table @store_sales {columns = {ss_customer_sk = !db.nullable<i32>, ss_item_sk = i32, ss_quantity = !db.nullable<i32>, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_ticket_number = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x417B777DF0000000 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64, virtual} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = !db.nullable<i32>}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_quantity => @store_sales::@ss_quantity({type = !db.nullable<i32>}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_ticket_number => @store_sales::@ss_ticket_number({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["r_reason_desc not null", "r_reason_desc == 'reason 47'"], rows = 1.000000e+00 : f64, table_identifier = "reason", total_rows = 7.500000e+01 : f64} strategy = full columns: {r_reason_sk => @reason::@r_reason_sk({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000D00000000000000725F726561736F6E5F6465736300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000725F726561736F6E5F646573630000010000000000000000000100020000020003000000000000000000030004000900000000000000726561736F6E2034370400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["sr_reason_sk not null"], rows = 2774342.59375 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_addr_sk => @store_returns::@sr_addr_sk({type = !db.nullable<i32>}), sr_cdemo_sk => @store_returns::@sr_cdemo_sk({type = !db.nullable<i32>}), sr_customer_sk => @store_returns::@sr_customer_sk({type = !db.nullable<i32>}), sr_fee => @store_returns::@sr_fee({type = !db.nullable<!db.decimal<7, 2>>}), sr_hdemo_sk => @store_returns::@sr_hdemo_sk({type = !db.nullable<i32>}), sr_item_sk => @store_returns::@sr_item_sk({type = i32}), sr_net_loss => @store_returns::@sr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), sr_reason_sk => @store_returns::@sr_reason_sk__notnull({type = i32}), sr_refunded_cash => @store_returns::@sr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_amt => @store_returns::@sr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_amt_inc_tax => @store_returns::@sr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_quantity => @store_returns::@sr_return_quantity({type = !db.nullable<i32>}), sr_return_ship_cost => @store_returns::@sr_return_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_tax => @store_returns::@sr_return_tax({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_time_sk => @store_returns::@sr_return_time_sk({type = !db.nullable<i32>}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = !db.nullable<i32>}), sr_reversed_charge => @store_returns::@sr_reversed_charge({type = !db.nullable<!db.decimal<7, 2>>}), sr_store_credit => @store_returns::@sr_store_credit({type = !db.nullable<!db.decimal<7, 2>>}), sr_store_sk => @store_returns::@sr_store_sk({type = !db.nullable<i32>}), sr_ticket_number => @store_returns::@sr_ticket_number({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000C0000000000000073725F726561736F6E5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %1, %2  on [@reason::@r_reason_sk] = [@store_returns::@sr_reason_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 36991.234583333338 : f64}
    %4 = dbq.join inner %0, %3  on [@store_sales::@ss_ticket_number,@store_sales::@ss_item_sk] = [@store_returns::@sr_ticket_number,@store_returns::@sr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "store_sales.pk", nulls_equal = [0 : i8, 0 : i8], rows = 10653842143.134724 : f64, table = "store_sales"}
    %5 = dbq.map %4 computes : [@map_u_3::@tmp_attr({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %8 = tuples.getcol %arg0 @store_returns::@sr_return_quantity : !db.nullable<i32>
      %9 = db.isnull %8 : <i32>
      %10 = db.not %9 : i1
      %11 = db.derive_truth %10 : i1
      %12 = scf.if %11 -> (!db.nullable<!db.decimal<26, 2>>) {
        %13 = tuples.getcol %arg0 @store_sales::@ss_quantity : !db.nullable<i32>
        %14 = db.sub %13 : !db.nullable<i32>, %8 : !db.nullable<i32>
        %15 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        %16 = db.cast %14 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %17 = db.mul %16 : !db.nullable<!db.decimal<19, 0>>, %15 : !db.nullable<!db.decimal<7, 2>>
        scf.yield %17 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %13 = tuples.getcol %arg0 @store_sales::@ss_quantity : !db.nullable<i32>
        %14 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        %15 = db.cast %13 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %16 = db.mul %15 : !db.nullable<!db.decimal<19, 0>>, %14 : !db.nullable<!db.decimal<7, 2>>
        scf.yield %16 : !db.nullable<!db.decimal<26, 2>>
      }
      tuples.return %12 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 10653842143.134724 : f64}
    %6 = dbq.aggregate %5 [@store_sales::@ss_customer_sk] computes : [@tmp_attr_u_1::@sum_1({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %8 = relalg.aggrfn sum @map_u_3::@tmp_attr %arg0 : !db.nullable<!db.decimal<26, 2>>
      tuples.return %8 : !db.nullable<!db.decimal<26, 2>>
    } strategy = hash attributes {rows = 10653842143.134724 : f64}
    %7 = dbq.topk 100 %6 [(@tmp_attr_u_1::@sum_1,asc),(@store_sales::@ss_customer_sk,asc)] strategy = heap
    dbq.result %7 [@store_sales::@ss_customer_sk,@tmp_attr_u_1::@sum_1] => ["ss_customer_sk", "sumsales"] : !subop.local_table<[ss_customer_sk$0 : !db.nullable<i32>, sum_1$0 : !db.nullable<!db.decimal<26, 2>>], ["ss_customer_sk", "sumsales"]> {result_id = 0 : i32, workers = 16 : i64}
    return
  }
}

