module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @cte_wswscs {columns = {d_week_seq = VARCHAR, fri_sales = VARCHAR, mon_sales = VARCHAR, sat_sales = VARCHAR, sun_sales = VARCHAR, thu_sales = VARCHAR, tue_sales = VARCHAR, wed_sales = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_day_name = VARCHAR, d_week_seq = INTEGER, d_year = INTEGER}}
  dbq.table @web_sales {columns = {}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["d_year = 1998"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_week_seq => @date_dim::@d_week_seq({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_year = 1999"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_week_seq => @date_dim_1::@d_week_seq({type = INTEGER}), d_year => @date_dim_1::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_day_name => @date_dim_2::@d_day_name({type = VARCHAR}), d_week_seq => @date_dim_2::@d_week_seq({type = INTEGER})}
    %4 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {}
    %5 = dbq.scan  {table_identifier = "cte_wswscs", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {d_week_seq => @wswscs::@d_week_seq({type = VARCHAR}), fri_sales => @wswscs::@fri_sales({type = VARCHAR}), mon_sales => @wswscs::@mon_sales({type = VARCHAR}), sat_sales => @wswscs::@sat_sales({type = VARCHAR}), sun_sales => @wswscs::@sun_sales({type = VARCHAR}), thu_sales => @wswscs::@thu_sales({type = VARCHAR}), tue_sales => @wswscs::@tue_sales({type = VARCHAR}), wed_sales => @wswscs::@wed_sales({type = VARCHAR})}
    %6 = dbq.scan  {table_identifier = "cte_wswscs", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {d_week_seq => @wswscs_1::@d_week_seq({type = VARCHAR}), fri_sales => @wswscs_1::@fri_sales({type = VARCHAR}), mon_sales => @wswscs_1::@mon_sales({type = VARCHAR}), sat_sales => @wswscs_1::@sat_sales({type = VARCHAR}), sun_sales => @wswscs_1::@sun_sales({type = VARCHAR}), thu_sales => @wswscs_1::@thu_sales({type = VARCHAR}), tue_sales => @wswscs_1::@tue_sales({type = VARCHAR}), wed_sales => @wswscs_1::@wed_sales({type = VARCHAR})}
    %7 = dbq.fence %0, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    } attributes {rows = 21597422.0 : f64}
    %8 = dbq.join inner %3, %7  on [@date_dim_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 21597422.0 : f64, pg_method = "hash"}
    %9 = dbq.fence %8, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %6, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @wswscs_1::@d_week_seq = @date_dim_1::@d_week_seq : BOOLEAN
      tuples.return
    }
    %11 = dbq.fence %10, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner ((@wswscs_1::@d_week_seq - 53)) = @date_dim::@d_week_seq : BOOLEAN
      tuples.return
    }
    %12 = dbq.fence %9, %11 computes : [@out::@d_week_seq1({type = INTEGER}),@out::@round({type = DECIMAL}),@out::@round_3({type = DECIMAL}),@out::@round_4({type = DECIMAL}),@out::@round_5({type = DECIMAL}),@out::@round_6({type = DECIMAL}),@out::@round_7({type = DECIMAL}),@out::@round_8({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @wswscs::@d_week_seq : INTEGER
      duck.projection round((@wswscs::@sun_sales / @wswscs_1::@sun_sales), 2) : DECIMAL
      duck.projection round((@wswscs::@mon_sales / @wswscs_1::@mon_sales), 2) : DECIMAL
      duck.projection round((@wswscs::@tue_sales / @wswscs_1::@tue_sales), 2) : DECIMAL
      duck.projection round((@wswscs::@wed_sales / @wswscs_1::@wed_sales), 2) : DECIMAL
      duck.projection round((@wswscs::@thu_sales / @wswscs_1::@thu_sales), 2) : DECIMAL
      duck.projection round((@wswscs::@fri_sales / @wswscs_1::@fri_sales), 2) : DECIMAL
      duck.projection round((@wswscs::@sat_sales / @wswscs_1::@sat_sales), 2) : DECIMAL
      duck.join inner @wswscs::@d_week_seq = @date_dim::@d_week_seq : BOOLEAN
      tuples.return
    }
    dbq.result %12 [@out::@d_week_seq1,@out::@round,@out::@round_3,@out::@round_4,@out::@round_5,@out::@round_6,@out::@round_7,@out::@round_8] => ["d_week_seq1", "round", "round_3", "round_4", "round_5", "round_6", "round_7", "round_8"] {result_id = 0 : i32, workers = 2}
    return
  }
}
