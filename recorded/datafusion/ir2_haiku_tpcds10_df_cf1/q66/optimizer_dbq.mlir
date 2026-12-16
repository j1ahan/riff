module {
  dbq.table @catalog_sales {columns = {cs_ext_list_price = DECIMAL, cs_net_paid_inc_ship = DECIMAL, cs_quantity = INTEGER, cs_ship_mode_sk = INTEGER, cs_sold_date_sk = INTEGER, cs_sold_time_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @ship_mode {columns = {sm_carrier = VARCHAR, sm_ship_mode_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_time = INTEGER, t_time_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_city = VARCHAR, w_country = VARCHAR, w_county = VARCHAR, w_state = VARCHAR, w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER, w_warehouse_sq_ft = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_net_paid_inc_tax = DECIMAL, ws_quantity = INTEGER, ws_ship_mode_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_sold_time_sk = INTEGER, ws_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_list_price => @catalog_sales::@cs_ext_list_price({type = DECIMAL}), cs_net_paid_inc_ship => @catalog_sales::@cs_net_paid_inc_ship({type = DECIMAL}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_ship_mode_sk => @catalog_sales::@cs_ship_mode_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_sold_time_sk => @catalog_sales::@cs_sold_time_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["d_year = Int32(2002)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_year = Int32(2002)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["sm_carrier = Utf8('DHL') OR sm_carrier = Utf8('TBS')"], rows = 4.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64} strategy = full columns: {sm_carrier => @ship_mode::@sm_carrier({type = VARCHAR}), sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["sm_carrier = Utf8('DHL') OR sm_carrier = Utf8('TBS')"], rows = 4.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64} strategy = full columns: {sm_carrier => @ship_mode_2::@sm_carrier({type = VARCHAR}), sm_ship_mode_sk => @ship_mode_2::@sm_ship_mode_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(t_time >= Int32(51277)) AND (t_time <= Int32(80077))"], rows = 28801.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_time => @time_dim::@t_time({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(t_time >= Int32(51277)) AND (t_time <= Int32(80077))"], rows = 28801.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_time => @time_dim_2::@t_time({type = INTEGER}), t_time_sk => @time_dim_2::@t_time_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_city => @warehouse::@w_city({type = VARCHAR}), w_country => @warehouse::@w_country({type = VARCHAR}), w_county => @warehouse::@w_county({type = VARCHAR}), w_state => @warehouse::@w_state({type = VARCHAR}), w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER}), w_warehouse_sq_ft => @warehouse::@w_warehouse_sq_ft({type = INTEGER})}
    %8 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_city => @warehouse_2::@w_city({type = VARCHAR}), w_country => @warehouse_2::@w_country({type = VARCHAR}), w_county => @warehouse_2::@w_county({type = VARCHAR}), w_state => @warehouse_2::@w_state({type = VARCHAR}), w_warehouse_name => @warehouse_2::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse_2::@w_warehouse_sk({type = INTEGER}), w_warehouse_sq_ft => @warehouse_2::@w_warehouse_sq_ft({type = INTEGER})}
    %9 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_net_paid_inc_tax => @web_sales::@ws_net_paid_inc_tax({type = DECIMAL}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_ship_mode_sk => @web_sales::@ws_ship_mode_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_sold_time_sk => @web_sales::@ws_sold_time_sk({type = INTEGER}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = INTEGER})}
    %10 = dbq.join inner %7, %9  on [@warehouse::@w_warehouse_sk] = [@web_sales::@ws_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %11 = dbq.join inner %1, %10  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1433997.0 : f64}
    %12 = dbq.join inner %5, %11  on [@time_dim::@t_time_sk] = [@web_sales::@ws_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 478021.0 : f64}
    %13 = dbq.join inner %3, %12  on [@ship_mode::@sm_ship_mode_sk] = [@web_sales::@ws_ship_mode_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 95604.0 : f64}
    %14 = dbq.fence %13 computes : [@t11::@c0({type = VARCHAR}),@t11::@c1({type = INTEGER}),@t11::@c2({type = VARCHAR}),@t11::@c3({type = VARCHAR}),@t11::@c4({type = VARCHAR}),@t11::@c5({type = VARCHAR}),@t11::@c6({type = VARCHAR}),@t11::@c7({type = INTEGER}),@t11::@c8({type = DECIMAL}),@t11::@c9({type = DECIMAL}),@t11::@c10({type = DECIMAL}),@t11::@c11({type = DECIMAL}),@t11::@c12({type = DECIMAL}),@t11::@c13({type = DECIMAL}),@t11::@c14({type = DECIMAL}),@t11::@c15({type = DECIMAL}),@t11::@c16({type = DECIMAL}),@t11::@c17({type = DECIMAL}),@t11::@c18({type = DECIMAL}),@t11::@c19({type = DECIMAL}),@t11::@c20({type = DECIMAL}),@t11::@c21({type = DECIMAL}),@t11::@c22({type = DECIMAL}),@t11::@c23({type = DECIMAL}),@t11::@c24({type = DECIMAL}),@t11::@c25({type = DECIMAL}),@t11::@c26({type = DECIMAL}),@t11::@c27({type = DECIMAL}),@t11::@c28({type = DECIMAL}),@t11::@c29({type = DECIMAL}),@t11::@c30({type = DECIMAL}),@t11::@c31({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection warehouse.w_warehouse_name : VARCHAR
      duck.projection warehouse.w_warehouse_sq_ft : INTEGER
      duck.projection warehouse.w_city : VARCHAR
      duck.projection warehouse.w_county : VARCHAR
      duck.projection warehouse.w_state : VARCHAR
      duck.projection warehouse.w_country : VARCHAR
      duck.projection Utf8('DHL,TBS') AS ship_carriers : VARCHAR
      duck.projection date_dim.d_year AS year : INTEGER
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(1) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS jan_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(2) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS feb_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(3) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS mar_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(4) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS apr_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(5) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS may_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(6) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS jun_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(7) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS jul_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(8) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS aug_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(9) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS sep_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(10) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS oct_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(11) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS nov_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(12) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) AS dec_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(1) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS jan_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(2) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS feb_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(3) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS mar_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(4) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS apr_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(5) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS may_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(6) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS jun_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(7) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS jul_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(8) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS aug_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(9) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS sep_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(10) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS oct_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(11) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS nov_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(12) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) AS dec_net : DECIMAL
      duck.aggregate @warehouse::@w_warehouse_name : VARCHAR
      duck.aggregate @warehouse::@w_warehouse_sq_ft : INTEGER
      duck.aggregate @warehouse::@w_city : VARCHAR
      duck.aggregate @warehouse::@w_county : VARCHAR
      duck.aggregate @warehouse::@w_state : VARCHAR
      duck.aggregate @warehouse::@w_country : VARCHAR
      duck.aggregate @date_dim::@d_year : INTEGER
      duck.aggregate sum(CASE WHEN __common_expr_2 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(1) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_3 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(2) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_4 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(3) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_5 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(4) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_6 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(5) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_7 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(6) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_8 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(7) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_9 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(8) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_10 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(9) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_11 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(10) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_12 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(11) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_13 THEN CAST(@web_sales::@ws_ext_sales_price * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(12) THEN web_sales.ws_ext_sales_price * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_2 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(1) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_3 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(2) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_4 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(3) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_5 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(4) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_6 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(5) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_7 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(6) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_8 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(7) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_9 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(8) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_10 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(9) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_11 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(10) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_12 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(11) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_13 THEN CAST(@web_sales::@ws_net_paid_inc_tax * CAST(@web_sales::@ws_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(12) THEN web_sales.ws_net_paid_inc_tax * web_sales.ws_quantity ELSE Int64(0) END) : DECIMAL
      duck.projection @date_dim::@d_moy = Int32(1) AS __common_expr_2 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(2) AS __common_expr_3 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(3) AS __common_expr_4 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(4) AS __common_expr_5 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(5) AS __common_expr_6 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(6) AS __common_expr_7 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(7) AS __common_expr_8 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(8) AS __common_expr_9 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(9) AS __common_expr_10 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(10) AS __common_expr_11 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(11) AS __common_expr_12 : BOOLEAN
      duck.projection @date_dim::@d_moy = Int32(12) AS __common_expr_13 : BOOLEAN
      duck.projection @web_sales::@ws_quantity : INTEGER
      duck.projection @web_sales::@ws_ext_sales_price : DECIMAL
      duck.projection @web_sales::@ws_net_paid_inc_tax : DECIMAL
      duck.projection @warehouse::@w_warehouse_name : VARCHAR
      duck.projection @warehouse::@w_warehouse_sq_ft : INTEGER
      duck.projection @warehouse::@w_city : VARCHAR
      duck.projection @warehouse::@w_county : VARCHAR
      duck.projection @warehouse::@w_state : VARCHAR
      duck.projection @warehouse::@w_country : VARCHAR
      duck.projection @date_dim::@d_year : INTEGER
      tuples.return
    }
    %15 = dbq.join inner %8, %0  on [@warehouse_2::@w_warehouse_sk] = [@catalog_sales::@cs_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %16 = dbq.join inner %2, %15  on [@date_dim_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2850494.0 : f64}
    %17 = dbq.join inner %6, %16  on [@time_dim_2::@t_time_sk] = [@catalog_sales::@cs_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 950197.0 : f64}
    %18 = dbq.join inner %4, %17  on [@ship_mode_2::@sm_ship_mode_sk] = [@catalog_sales::@cs_ship_mode_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 190039.0 : f64}
    %19 = dbq.fence %18 computes : [@t10::@c0({type = VARCHAR}),@t10::@c1({type = INTEGER}),@t10::@c2({type = VARCHAR}),@t10::@c3({type = VARCHAR}),@t10::@c4({type = VARCHAR}),@t10::@c5({type = VARCHAR}),@t10::@c6({type = VARCHAR}),@t10::@c7({type = INTEGER}),@t10::@c8({type = DECIMAL}),@t10::@c9({type = DECIMAL}),@t10::@c10({type = DECIMAL}),@t10::@c11({type = DECIMAL}),@t10::@c12({type = DECIMAL}),@t10::@c13({type = DECIMAL}),@t10::@c14({type = DECIMAL}),@t10::@c15({type = DECIMAL}),@t10::@c16({type = DECIMAL}),@t10::@c17({type = DECIMAL}),@t10::@c18({type = DECIMAL}),@t10::@c19({type = DECIMAL}),@t10::@c20({type = DECIMAL}),@t10::@c21({type = DECIMAL}),@t10::@c22({type = DECIMAL}),@t10::@c23({type = DECIMAL}),@t10::@c24({type = DECIMAL}),@t10::@c25({type = DECIMAL}),@t10::@c26({type = DECIMAL}),@t10::@c27({type = DECIMAL}),@t10::@c28({type = DECIMAL}),@t10::@c29({type = DECIMAL}),@t10::@c30({type = DECIMAL}),@t10::@c31({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection warehouse.w_warehouse_name : VARCHAR
      duck.projection warehouse.w_warehouse_sq_ft : INTEGER
      duck.projection warehouse.w_city : VARCHAR
      duck.projection warehouse.w_county : VARCHAR
      duck.projection warehouse.w_state : VARCHAR
      duck.projection warehouse.w_country : VARCHAR
      duck.projection Utf8('DHL,TBS') AS ship_carriers : VARCHAR
      duck.projection date_dim.d_year AS year : INTEGER
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(1) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS jan_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(2) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS feb_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(3) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS mar_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(4) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS apr_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(5) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS may_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(6) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS jun_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(7) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS jul_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(8) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS aug_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(9) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS sep_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(10) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS oct_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(11) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS nov_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(12) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) AS dec_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(1) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS jan_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(2) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS feb_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(3) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS mar_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(4) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS apr_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(5) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS may_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(6) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS jun_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(7) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS jul_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(8) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS aug_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(9) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS sep_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(10) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS oct_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(11) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS nov_net : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_moy = Int64(12) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) AS dec_net : DECIMAL
      duck.aggregate @warehouse_2::@w_warehouse_name : VARCHAR
      duck.aggregate @warehouse_2::@w_warehouse_sq_ft : INTEGER
      duck.aggregate @warehouse_2::@w_city : VARCHAR
      duck.aggregate @warehouse_2::@w_county : VARCHAR
      duck.aggregate @warehouse_2::@w_state : VARCHAR
      duck.aggregate @warehouse_2::@w_country : VARCHAR
      duck.aggregate @date_dim_2::@d_year : INTEGER
      duck.aggregate sum(CASE WHEN __common_expr_14 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(1) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_15 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(2) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_16 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(3) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_17 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(4) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_18 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(5) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_19 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(6) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_20 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(7) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_21 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(8) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_22 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(9) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_23 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(10) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_24 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(11) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_25 THEN CAST(@catalog_sales::@cs_ext_list_price * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(12) THEN catalog_sales.cs_ext_list_price * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_14 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(1) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_15 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(2) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_16 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(3) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_17 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(4) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_18 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(5) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_19 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(6) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_20 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(7) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_21 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(8) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_22 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(9) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_23 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(10) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_24 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(11) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_25 THEN CAST(@catalog_sales::@cs_net_paid_inc_ship * CAST(@catalog_sales::@cs_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)) ELSE Decimal128(Some(0),22,2) END) AS sum(CASE WHEN date_dim.d_moy = Int64(12) THEN catalog_sales.cs_net_paid_inc_ship * catalog_sales.cs_quantity ELSE Int64(0) END) : DECIMAL
      duck.projection @date_dim_2::@d_moy = Int32(1) AS __common_expr_14 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(2) AS __common_expr_15 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(3) AS __common_expr_16 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(4) AS __common_expr_17 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(5) AS __common_expr_18 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(6) AS __common_expr_19 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(7) AS __common_expr_20 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(8) AS __common_expr_21 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(9) AS __common_expr_22 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(10) AS __common_expr_23 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(11) AS __common_expr_24 : BOOLEAN
      duck.projection @date_dim_2::@d_moy = Int32(12) AS __common_expr_25 : BOOLEAN
      duck.projection @catalog_sales::@cs_quantity : INTEGER
      duck.projection @catalog_sales::@cs_ext_list_price : DECIMAL
      duck.projection @catalog_sales::@cs_net_paid_inc_ship : DECIMAL
      duck.projection @warehouse_2::@w_warehouse_name : VARCHAR
      duck.projection @warehouse_2::@w_warehouse_sq_ft : INTEGER
      duck.projection @warehouse_2::@w_city : VARCHAR
      duck.projection @warehouse_2::@w_county : VARCHAR
      duck.projection @warehouse_2::@w_state : VARCHAR
      duck.projection @warehouse_2::@w_country : VARCHAR
      duck.projection @date_dim_2::@d_year : INTEGER
      tuples.return
    }
    %20 = dbq.fence %14, %19 computes : [@out::@w_warehouse_name({type = VARCHAR}),@out::@w_warehouse_sq_ft({type = INTEGER}),@out::@w_city({type = VARCHAR}),@out::@w_county({type = VARCHAR}),@out::@w_state({type = VARCHAR}),@out::@w_country({type = VARCHAR}),@out::@ship_carriers({type = VARCHAR}),@out::@year({type = INTEGER}),@out::@jan_sales({type = DECIMAL}),@out::@feb_sales({type = DECIMAL}),@out::@mar_sales({type = DECIMAL}),@out::@apr_sales({type = DECIMAL}),@out::@may_sales({type = DECIMAL}),@out::@jun_sales({type = DECIMAL}),@out::@jul_sales({type = DECIMAL}),@out::@aug_sales({type = DECIMAL}),@out::@sep_sales({type = DECIMAL}),@out::@oct_sales({type = DECIMAL}),@out::@nov_sales({type = DECIMAL}),@out::@dec_sales({type = DECIMAL}),@out::@jan_sales_per_sq_foot({type = DECIMAL}),@out::@feb_sales_per_sq_foot({type = DECIMAL}),@out::@mar_sales_per_sq_foot({type = DECIMAL}),@out::@apr_sales_per_sq_foot({type = DECIMAL}),@out::@may_sales_per_sq_foot({type = DECIMAL}),@out::@jun_sales_per_sq_foot({type = DECIMAL}),@out::@jul_sales_per_sq_foot({type = DECIMAL}),@out::@aug_sales_per_sq_foot({type = DECIMAL}),@out::@sep_sales_per_sq_foot({type = DECIMAL}),@out::@oct_sales_per_sq_foot({type = DECIMAL}),@out::@nov_sales_per_sq_foot({type = DECIMAL}),@out::@dec_sales_per_sq_foot({type = DECIMAL}),@out::@jan_net({type = DECIMAL}),@out::@feb_net({type = DECIMAL}),@out::@mar_net({type = DECIMAL}),@out::@apr_net({type = DECIMAL}),@out::@may_net({type = DECIMAL}),@out::@jun_net({type = DECIMAL}),@out::@jul_net({type = DECIMAL}),@out::@aug_net({type = DECIMAL}),@out::@sep_net({type = DECIMAL}),@out::@oct_net({type = DECIMAL}),@out::@nov_net({type = DECIMAL}),@out::@dec_net({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: x.w_warehouse_name ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection x.w_warehouse_name : VARCHAR
      duck.projection x.w_warehouse_sq_ft : INTEGER
      duck.projection x.w_city : VARCHAR
      duck.projection x.w_county : VARCHAR
      duck.projection x.w_state : VARCHAR
      duck.projection x.w_country : VARCHAR
      duck.projection x.ship_carriers : VARCHAR
      duck.projection x.year : INTEGER
      duck.projection sum(x.jan_sales) AS jan_sales : DECIMAL
      duck.projection sum(x.feb_sales) AS feb_sales : DECIMAL
      duck.projection sum(x.mar_sales) AS mar_sales : DECIMAL
      duck.projection sum(x.apr_sales) AS apr_sales : DECIMAL
      duck.projection sum(x.may_sales) AS may_sales : DECIMAL
      duck.projection sum(x.jun_sales) AS jun_sales : DECIMAL
      duck.projection sum(x.jul_sales) AS jul_sales : DECIMAL
      duck.projection sum(x.aug_sales) AS aug_sales : DECIMAL
      duck.projection sum(x.sep_sales) AS sep_sales : DECIMAL
      duck.projection sum(x.oct_sales) AS oct_sales : DECIMAL
      duck.projection sum(x.nov_sales) AS nov_sales : DECIMAL
      duck.projection sum(x.dec_sales) AS dec_sales : DECIMAL
      duck.projection sum(x.jan_sales / x.w_warehouse_sq_ft) AS jan_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.feb_sales / x.w_warehouse_sq_ft) AS feb_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.mar_sales / x.w_warehouse_sq_ft) AS mar_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.apr_sales / x.w_warehouse_sq_ft) AS apr_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.may_sales / x.w_warehouse_sq_ft) AS may_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.jun_sales / x.w_warehouse_sq_ft) AS jun_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.jul_sales / x.w_warehouse_sq_ft) AS jul_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.aug_sales / x.w_warehouse_sq_ft) AS aug_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.sep_sales / x.w_warehouse_sq_ft) AS sep_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.oct_sales / x.w_warehouse_sq_ft) AS oct_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.nov_sales / x.w_warehouse_sq_ft) AS nov_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.dec_sales / x.w_warehouse_sq_ft) AS dec_sales_per_sq_foot : DECIMAL
      duck.projection sum(x.jan_net) AS jan_net : DECIMAL
      duck.projection sum(x.feb_net) AS feb_net : DECIMAL
      duck.projection sum(x.mar_net) AS mar_net : DECIMAL
      duck.projection sum(x.apr_net) AS apr_net : DECIMAL
      duck.projection sum(x.may_net) AS may_net : DECIMAL
      duck.projection sum(x.jun_net) AS jun_net : DECIMAL
      duck.projection sum(x.jul_net) AS jul_net : DECIMAL
      duck.projection sum(x.aug_net) AS aug_net : DECIMAL
      duck.projection sum(x.sep_net) AS sep_net : DECIMAL
      duck.projection sum(x.oct_net) AS oct_net : DECIMAL
      duck.projection sum(x.nov_net) AS nov_net : DECIMAL
      duck.projection sum(x.dec_net) AS dec_net : DECIMAL
      duck.aggregate x.w_warehouse_name : VARCHAR
      duck.aggregate x.w_warehouse_sq_ft : INTEGER
      duck.aggregate x.w_city : VARCHAR
      duck.aggregate x.w_county : VARCHAR
      duck.aggregate x.w_state : VARCHAR
      duck.aggregate x.w_country : VARCHAR
      duck.aggregate x.ship_carriers : VARCHAR
      duck.aggregate x.year : INTEGER
      duck.aggregate sum(x.jan_sales) : DECIMAL
      duck.aggregate sum(x.feb_sales) : DECIMAL
      duck.aggregate sum(x.mar_sales) : DECIMAL
      duck.aggregate sum(x.apr_sales) : DECIMAL
      duck.aggregate sum(x.may_sales) : DECIMAL
      duck.aggregate sum(x.jun_sales) : DECIMAL
      duck.aggregate sum(x.jul_sales) : DECIMAL
      duck.aggregate sum(x.aug_sales) : DECIMAL
      duck.aggregate sum(x.sep_sales) : DECIMAL
      duck.aggregate sum(x.oct_sales) : DECIMAL
      duck.aggregate sum(x.nov_sales) : DECIMAL
      duck.aggregate sum(x.dec_sales) : DECIMAL
      duck.aggregate sum(x.jan_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.feb_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.mar_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.apr_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.may_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.jun_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.jul_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.aug_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.sep_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.oct_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.nov_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.dec_sales / __common_expr_1 AS x.w_warehouse_sq_ft) : DECIMAL
      duck.aggregate sum(x.jan_net) : DECIMAL
      duck.aggregate sum(x.feb_net) : DECIMAL
      duck.aggregate sum(x.mar_net) : DECIMAL
      duck.aggregate sum(x.apr_net) : DECIMAL
      duck.aggregate sum(x.may_net) : DECIMAL
      duck.aggregate sum(x.jun_net) : DECIMAL
      duck.aggregate sum(x.jul_net) : DECIMAL
      duck.aggregate sum(x.aug_net) : DECIMAL
      duck.aggregate sum(x.sep_net) : DECIMAL
      duck.aggregate sum(x.oct_net) : DECIMAL
      duck.aggregate sum(x.nov_net) : DECIMAL
      duck.aggregate sum(x.dec_net) : DECIMAL
      duck.projection CAST(x.w_warehouse_sq_ft AS Decimal128(10, 0)) AS __common_expr_1 : DECIMAL
      duck.projection x.w_warehouse_name : VARCHAR
      duck.projection x.w_warehouse_sq_ft : INTEGER
      duck.projection x.w_city : VARCHAR
      duck.projection x.w_county : VARCHAR
      duck.projection x.w_state : VARCHAR
      duck.projection x.w_country : VARCHAR
      duck.projection x.ship_carriers : VARCHAR
      duck.projection x.year : INTEGER
      duck.projection x.jan_sales : DECIMAL
      duck.projection x.feb_sales : DECIMAL
      duck.projection x.mar_sales : DECIMAL
      duck.projection x.apr_sales : DECIMAL
      duck.projection x.may_sales : DECIMAL
      duck.projection x.jun_sales : DECIMAL
      duck.projection x.jul_sales : DECIMAL
      duck.projection x.aug_sales : DECIMAL
      duck.projection x.sep_sales : DECIMAL
      duck.projection x.oct_sales : DECIMAL
      duck.projection x.nov_sales : DECIMAL
      duck.projection x.dec_sales : DECIMAL
      duck.projection x.jan_net : DECIMAL
      duck.projection x.feb_net : DECIMAL
      duck.projection x.mar_net : DECIMAL
      duck.projection x.apr_net : DECIMAL
      duck.projection x.may_net : DECIMAL
      duck.projection x.jun_net : DECIMAL
      duck.projection x.jul_net : DECIMAL
      duck.projection x.aug_net : DECIMAL
      duck.projection x.sep_net : DECIMAL
      duck.projection x.oct_net : DECIMAL
      duck.projection x.nov_net : DECIMAL
      duck.projection x.dec_net : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    dbq.result %20 [@out::@w_warehouse_name,@out::@w_warehouse_sq_ft,@out::@w_city,@out::@w_county,@out::@w_state,@out::@w_country,@out::@ship_carriers,@out::@year,@out::@jan_sales,@out::@feb_sales,@out::@mar_sales,@out::@apr_sales,@out::@may_sales,@out::@jun_sales,@out::@jul_sales,@out::@aug_sales,@out::@sep_sales,@out::@oct_sales,@out::@nov_sales,@out::@dec_sales,@out::@jan_sales_per_sq_foot,@out::@feb_sales_per_sq_foot,@out::@mar_sales_per_sq_foot,@out::@apr_sales_per_sq_foot,@out::@may_sales_per_sq_foot,@out::@jun_sales_per_sq_foot,@out::@jul_sales_per_sq_foot,@out::@aug_sales_per_sq_foot,@out::@sep_sales_per_sq_foot,@out::@oct_sales_per_sq_foot,@out::@nov_sales_per_sq_foot,@out::@dec_sales_per_sq_foot,@out::@jan_net,@out::@feb_net,@out::@mar_net,@out::@apr_net,@out::@may_net,@out::@jun_net,@out::@jul_net,@out::@aug_net,@out::@sep_net,@out::@oct_net,@out::@nov_net,@out::@dec_net] => ["w_warehouse_name", "w_warehouse_sq_ft", "w_city", "w_county", "w_state", "w_country", "ship_carriers", "year", "jan_sales", "feb_sales", "mar_sales", "apr_sales", "may_sales", "jun_sales", "jul_sales", "aug_sales", "sep_sales", "oct_sales", "nov_sales", "dec_sales", "jan_sales_per_sq_foot", "feb_sales_per_sq_foot", "mar_sales_per_sq_foot", "apr_sales_per_sq_foot", "may_sales_per_sq_foot", "jun_sales_per_sq_foot", "jul_sales_per_sq_foot", "aug_sales_per_sq_foot", "sep_sales_per_sq_foot", "oct_sales_per_sq_foot", "nov_sales_per_sq_foot", "dec_sales_per_sq_foot", "jan_net", "feb_net", "mar_net", "apr_net", "may_net", "jun_net", "jul_net", "aug_net", "sep_net", "oct_net", "nov_net", "dec_net"] {result_id = 0 : i32, workers = 8}
    return
  }
}
