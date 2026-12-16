module {
  dbq.table @catalog_sales {columns = {cs_ext_list_price = DECIMAL(7,2), cs_net_paid_inc_ship = DECIMAL(7,2), cs_quantity = INTEGER, cs_ship_mode_sk = INTEGER, cs_sold_date_sk = INTEGER, cs_sold_time_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @ship_mode {columns = {sm_carrier = VARCHAR, sm_ship_mode_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_time = INTEGER, t_time_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_city = VARCHAR, w_country = VARCHAR, w_county = VARCHAR, w_state = VARCHAR, w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER, w_warehouse_sq_ft = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL(7,2), ws_net_paid_inc_tax = DECIMAL(7,2), ws_quantity = INTEGER, ws_ship_mode_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_sold_time_sk = INTEGER, ws_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_net_paid_inc_tax => @web_sales::@ws_net_paid_inc_tax({type = DECIMAL(7,2)}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_ship_mode_sk => @web_sales::@ws_ship_mode_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_sold_time_sk => @web_sales::@ws_sold_time_sk({type = INTEGER}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_city => @warehouse::@w_city({type = VARCHAR}), w_country => @warehouse::@w_country({type = VARCHAR}), w_county => @warehouse::@w_county({type = VARCHAR}), w_state => @warehouse::@w_state({type = VARCHAR}), w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER}), w_warehouse_sq_ft => @warehouse::@w_warehouse_sq_ft({type = INTEGER})}
    %2 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 17280.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_time => @time_dim::@t_time({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 20.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64} strategy = full columns: {sm_carrier => @ship_mode::@sm_carrier({type = VARCHAR}), sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_list_price => @catalog_sales::@cs_ext_list_price({type = DECIMAL(7,2)}), cs_net_paid_inc_ship => @catalog_sales::@cs_net_paid_inc_ship({type = DECIMAL(7,2)}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_ship_mode_sk => @catalog_sales::@cs_ship_mode_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_sold_time_sk => @catalog_sales::@cs_sold_time_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_city => @warehouse_2::@w_city({type = VARCHAR}), w_country => @warehouse_2::@w_country({type = VARCHAR}), w_county => @warehouse_2::@w_county({type = VARCHAR}), w_state => @warehouse_2::@w_state({type = VARCHAR}), w_warehouse_name => @warehouse_2::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse_2::@w_warehouse_sk({type = INTEGER}), w_warehouse_sq_ft => @warehouse_2::@w_warehouse_sq_ft({type = INTEGER})}
    %7 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %8 = dbq.scan  {rows = 17280.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_time => @time_dim_2::@t_time({type = INTEGER}), t_time_sk => @time_dim_2::@t_time_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 20.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64} strategy = full columns: {sm_carrier => @ship_mode_2::@sm_carrier({type = VARCHAR}), sm_ship_mode_sk => @ship_mode_2::@sm_ship_mode_sk({type = INTEGER})}
    %10 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %11 = dbq.fence %10, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %12 = dbq.fence %11, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %13 = dbq.fence %12, %4 computes : [@t6::@c0({type = VARCHAR}),@t6::@c1({type = INTEGER}),@t6::@c2({type = VARCHAR}),@t6::@c3({type = VARCHAR}),@t6::@c4({type = VARCHAR}),@t6::@c5({type = VARCHAR}),@t6::@c6({type = VARCHAR}),@t6::@c7({type = INTEGER}),@t6::@c8({type = DECIMAL(38,2)}),@t6::@c9({type = DECIMAL(38,2)}),@t6::@c10({type = DECIMAL(38,2)}),@t6::@c11({type = DECIMAL(38,2)}),@t6::@c12({type = DECIMAL(38,2)}),@t6::@c13({type = DECIMAL(38,2)}),@t6::@c14({type = DECIMAL(38,2)}),@t6::@c15({type = DECIMAL(38,2)}),@t6::@c16({type = DECIMAL(38,2)}),@t6::@c17({type = DECIMAL(38,2)}),@t6::@c18({type = DECIMAL(38,2)}),@t6::@c19({type = DECIMAL(38,2)}),@t6::@c20({type = DECIMAL(38,2)}),@t6::@c21({type = DECIMAL(38,2)}),@t6::@c22({type = DECIMAL(38,2)}),@t6::@c23({type = DECIMAL(38,2)}),@t6::@c24({type = DECIMAL(38,2)}),@t6::@c25({type = DECIMAL(38,2)}),@t6::@c26({type = DECIMAL(38,2)}),@t6::@c27({type = DECIMAL(38,2)}),@t6::@c28({type = DECIMAL(38,2)}),@t6::@c29({type = DECIMAL(38,2)}),@t6::@c30({type = DECIMAL(38,2)}),@t6::@c31({type = DECIMAL(38,2)}),@t7::@c0({type = VARCHAR}),@t7::@c1({type = INTEGER}),@t7::@c2({type = VARCHAR}),@t7::@c3({type = VARCHAR}),@t7::@c4({type = VARCHAR}),@t7::@c5({type = VARCHAR}),@t7::@c6({type = INTEGER}),@t8::@c0({type = DECIMAL(38,2)}),@t8::@c1({type = DECIMAL(38,2)}),@t8::@c2({type = DECIMAL(38,2)}),@t8::@c3({type = DECIMAL(38,2)}),@t8::@c4({type = DECIMAL(38,2)}),@t8::@c5({type = DECIMAL(38,2)}),@t8::@c6({type = DECIMAL(38,2)}),@t8::@c7({type = DECIMAL(38,2)}),@t8::@c8({type = DECIMAL(38,2)}),@t8::@c9({type = DECIMAL(38,2)}),@t8::@c10({type = DECIMAL(38,2)}),@t8::@c11({type = DECIMAL(38,2)}),@t8::@c12({type = DECIMAL(38,2)}),@t8::@c13({type = DECIMAL(38,2)}),@t8::@c14({type = DECIMAL(38,2)}),@t8::@c15({type = DECIMAL(38,2)}),@t8::@c16({type = DECIMAL(38,2)}),@t8::@c17({type = DECIMAL(38,2)}),@t8::@c18({type = DECIMAL(38,2)}),@t8::@c19({type = DECIMAL(38,2)}),@t8::@c20({type = DECIMAL(38,2)}),@t8::@c21({type = DECIMAL(38,2)}),@t8::@c22({type = DECIMAL(38,2)}),@t8::@c23({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection w_warehouse_name : VARCHAR
      duck.projection w_warehouse_sq_ft : INTEGER
      duck.projection w_city : VARCHAR
      duck.projection w_county : VARCHAR
      duck.projection w_state : VARCHAR
      duck.projection w_country : VARCHAR
      duck.projection ('DHL,' || 'TBS') : VARCHAR
      duck.projection year : INTEGER
      duck.projection jan_sales : DECIMAL(38,2)
      duck.projection feb_sales : DECIMAL(38,2)
      duck.projection mar_sales : DECIMAL(38,2)
      duck.projection apr_sales : DECIMAL(38,2)
      duck.projection may_sales : DECIMAL(38,2)
      duck.projection jun_sales : DECIMAL(38,2)
      duck.projection jul_sales : DECIMAL(38,2)
      duck.projection aug_sales : DECIMAL(38,2)
      duck.projection sep_sales : DECIMAL(38,2)
      duck.projection oct_sales : DECIMAL(38,2)
      duck.projection nov_sales : DECIMAL(38,2)
      duck.projection dec_sales : DECIMAL(38,2)
      duck.projection jan_net : DECIMAL(38,2)
      duck.projection feb_net : DECIMAL(38,2)
      duck.projection mar_net : DECIMAL(38,2)
      duck.projection apr_net : DECIMAL(38,2)
      duck.projection may_net : DECIMAL(38,2)
      duck.projection jun_net : DECIMAL(38,2)
      duck.projection jul_net : DECIMAL(38,2)
      duck.projection aug_net : DECIMAL(38,2)
      duck.projection sep_net : DECIMAL(38,2)
      duck.projection oct_net : DECIMAL(38,2)
      duck.projection nov_net : DECIMAL(38,2)
      duck.projection dec_net : DECIMAL(38,2)
      duck.aggregate @warehouse::@w_warehouse_name : VARCHAR
      duck.aggregate @warehouse::@w_warehouse_sq_ft : INTEGER
      duck.aggregate @warehouse::@w_city : VARCHAR
      duck.aggregate @warehouse::@w_county : VARCHAR
      duck.aggregate @warehouse::@w_state : VARCHAR
      duck.aggregate @warehouse::@w_country : VARCHAR
      duck.aggregate @date_dim::@d_year : INTEGER
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(1 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(2 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(3 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(4 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(5 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(6 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(7 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(8 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(9 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(10 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(11 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(12 AS INTEGER))) THEN ((CAST(@web_sales::@ws_ext_sales_price AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(1 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(2 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(3 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(4 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(5 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(6 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(7 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(8 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(9 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(10 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(11 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_moy = CAST(12 AS INTEGER))) THEN ((CAST(@web_sales::@ws_net_paid_inc_tax AS DECIMAL(17,2)) * CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.filter (@web_sales::@ws_warehouse_sk = @warehouse::@w_warehouse_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_time_sk = @time_dim::@t_time_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_ship_mode_sk = @ship_mode::@sm_ship_mode_sk) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(2002 AS INTEGER)) : BOOLEAN
      duck.filter (@time_dim::@t_time >= CAST(51277 AS INTEGER)) : BOOLEAN
      duck.filter (@ship_mode::@sm_carrier IN (CAST('DHL' AS VARCHAR), CAST('TBS' AS VARCHAR))) : BOOLEAN
      duck.filter (@time_dim::@t_time <= (51277 + 28800)) : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %5, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %15 = dbq.fence %14, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %16 = dbq.fence %15, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %17 = dbq.fence %16, %9 computes : [@t17::@c0({type = VARCHAR}),@t17::@c1({type = INTEGER}),@t17::@c2({type = VARCHAR}),@t17::@c3({type = VARCHAR}),@t17::@c4({type = VARCHAR}),@t17::@c5({type = VARCHAR}),@t17::@c6({type = VARCHAR}),@t17::@c7({type = INTEGER}),@t17::@c8({type = DECIMAL(38,2)}),@t17::@c9({type = DECIMAL(38,2)}),@t17::@c10({type = DECIMAL(38,2)}),@t17::@c11({type = DECIMAL(38,2)}),@t17::@c12({type = DECIMAL(38,2)}),@t17::@c13({type = DECIMAL(38,2)}),@t17::@c14({type = DECIMAL(38,2)}),@t17::@c15({type = DECIMAL(38,2)}),@t17::@c16({type = DECIMAL(38,2)}),@t17::@c17({type = DECIMAL(38,2)}),@t17::@c18({type = DECIMAL(38,2)}),@t17::@c19({type = DECIMAL(38,2)}),@t17::@c20({type = DECIMAL(38,2)}),@t17::@c21({type = DECIMAL(38,2)}),@t17::@c22({type = DECIMAL(38,2)}),@t17::@c23({type = DECIMAL(38,2)}),@t17::@c24({type = DECIMAL(38,2)}),@t17::@c25({type = DECIMAL(38,2)}),@t17::@c26({type = DECIMAL(38,2)}),@t17::@c27({type = DECIMAL(38,2)}),@t17::@c28({type = DECIMAL(38,2)}),@t17::@c29({type = DECIMAL(38,2)}),@t17::@c30({type = DECIMAL(38,2)}),@t17::@c31({type = DECIMAL(38,2)}),@t18::@c0({type = VARCHAR}),@t18::@c1({type = INTEGER}),@t18::@c2({type = VARCHAR}),@t18::@c3({type = VARCHAR}),@t18::@c4({type = VARCHAR}),@t18::@c5({type = VARCHAR}),@t18::@c6({type = INTEGER}),@t19::@c0({type = DECIMAL(38,2)}),@t19::@c1({type = DECIMAL(38,2)}),@t19::@c2({type = DECIMAL(38,2)}),@t19::@c3({type = DECIMAL(38,2)}),@t19::@c4({type = DECIMAL(38,2)}),@t19::@c5({type = DECIMAL(38,2)}),@t19::@c6({type = DECIMAL(38,2)}),@t19::@c7({type = DECIMAL(38,2)}),@t19::@c8({type = DECIMAL(38,2)}),@t19::@c9({type = DECIMAL(38,2)}),@t19::@c10({type = DECIMAL(38,2)}),@t19::@c11({type = DECIMAL(38,2)}),@t19::@c12({type = DECIMAL(38,2)}),@t19::@c13({type = DECIMAL(38,2)}),@t19::@c14({type = DECIMAL(38,2)}),@t19::@c15({type = DECIMAL(38,2)}),@t19::@c16({type = DECIMAL(38,2)}),@t19::@c17({type = DECIMAL(38,2)}),@t19::@c18({type = DECIMAL(38,2)}),@t19::@c19({type = DECIMAL(38,2)}),@t19::@c20({type = DECIMAL(38,2)}),@t19::@c21({type = DECIMAL(38,2)}),@t19::@c22({type = DECIMAL(38,2)}),@t19::@c23({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection w_warehouse_name : VARCHAR
      duck.projection w_warehouse_sq_ft : INTEGER
      duck.projection w_city : VARCHAR
      duck.projection w_county : VARCHAR
      duck.projection w_state : VARCHAR
      duck.projection w_country : VARCHAR
      duck.projection ('DHL,' || 'TBS') : VARCHAR
      duck.projection year : INTEGER
      duck.projection jan_sales : DECIMAL(38,2)
      duck.projection feb_sales : DECIMAL(38,2)
      duck.projection mar_sales : DECIMAL(38,2)
      duck.projection apr_sales : DECIMAL(38,2)
      duck.projection may_sales : DECIMAL(38,2)
      duck.projection jun_sales : DECIMAL(38,2)
      duck.projection jul_sales : DECIMAL(38,2)
      duck.projection aug_sales : DECIMAL(38,2)
      duck.projection sep_sales : DECIMAL(38,2)
      duck.projection oct_sales : DECIMAL(38,2)
      duck.projection nov_sales : DECIMAL(38,2)
      duck.projection dec_sales : DECIMAL(38,2)
      duck.projection jan_net : DECIMAL(38,2)
      duck.projection feb_net : DECIMAL(38,2)
      duck.projection mar_net : DECIMAL(38,2)
      duck.projection apr_net : DECIMAL(38,2)
      duck.projection may_net : DECIMAL(38,2)
      duck.projection jun_net : DECIMAL(38,2)
      duck.projection jul_net : DECIMAL(38,2)
      duck.projection aug_net : DECIMAL(38,2)
      duck.projection sep_net : DECIMAL(38,2)
      duck.projection oct_net : DECIMAL(38,2)
      duck.projection nov_net : DECIMAL(38,2)
      duck.projection dec_net : DECIMAL(38,2)
      duck.aggregate @warehouse_2::@w_warehouse_name : VARCHAR
      duck.aggregate @warehouse_2::@w_warehouse_sq_ft : INTEGER
      duck.aggregate @warehouse_2::@w_city : VARCHAR
      duck.aggregate @warehouse_2::@w_county : VARCHAR
      duck.aggregate @warehouse_2::@w_state : VARCHAR
      duck.aggregate @warehouse_2::@w_country : VARCHAR
      duck.aggregate @date_dim_2::@d_year : INTEGER
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(1 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(2 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(3 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(4 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(5 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(6 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(7 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(8 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(9 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(10 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(11 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(12 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_ext_list_price AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(1 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(2 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(3 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(4 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(5 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(6 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(7 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(8 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(9 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(10 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(11 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim_2::@d_moy = CAST(12 AS INTEGER))) THEN ((CAST(@catalog_sales::@cs_net_paid_inc_ship AS DECIMAL(17,2)) * CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)))) ELSE CAST(0 AS DECIMAL(17,2)) END) : DECIMAL(38,2)
      duck.filter (@catalog_sales::@cs_warehouse_sk = @warehouse_2::@w_warehouse_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_time_sk = @time_dim_2::@t_time_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_ship_mode_sk = @ship_mode_2::@sm_ship_mode_sk) : BOOLEAN
      duck.filter (@date_dim_2::@d_year = CAST(2002 AS INTEGER)) : BOOLEAN
      duck.filter (@time_dim_2::@t_time >= CAST(51277 AS INTEGER)) : BOOLEAN
      duck.filter (@ship_mode_2::@sm_carrier IN (CAST('DHL' AS VARCHAR), CAST('TBS' AS VARCHAR))) : BOOLEAN
      duck.filter (@time_dim_2::@t_time <= (51277 + 28800)) : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %13, %17 computes : [@out::@w_warehouse_name({type = VARCHAR}),@out::@w_warehouse_sq_ft({type = INTEGER}),@out::@w_city({type = VARCHAR}),@out::@w_county({type = VARCHAR}),@out::@w_state({type = VARCHAR}),@out::@w_country({type = VARCHAR}),@out::@ship_carriers({type = VARCHAR}),@out::@year({type = INTEGER}),@out::@jan_sales({type = DECIMAL(38,2)}),@out::@feb_sales({type = DECIMAL(38,2)}),@out::@mar_sales({type = DECIMAL(38,2)}),@out::@apr_sales({type = DECIMAL(38,2)}),@out::@may_sales({type = DECIMAL(38,2)}),@out::@jun_sales({type = DECIMAL(38,2)}),@out::@jul_sales({type = DECIMAL(38,2)}),@out::@aug_sales({type = DECIMAL(38,2)}),@out::@sep_sales({type = DECIMAL(38,2)}),@out::@oct_sales({type = DECIMAL(38,2)}),@out::@nov_sales({type = DECIMAL(38,2)}),@out::@dec_sales({type = DECIMAL(38,2)}),@out::@jan_sales_per_sq_foot({type = DOUBLE}),@out::@feb_sales_per_sq_foot({type = DOUBLE}),@out::@mar_sales_per_sq_foot({type = DOUBLE}),@out::@apr_sales_per_sq_foot({type = DOUBLE}),@out::@may_sales_per_sq_foot({type = DOUBLE}),@out::@jun_sales_per_sq_foot({type = DOUBLE}),@out::@jul_sales_per_sq_foot({type = DOUBLE}),@out::@aug_sales_per_sq_foot({type = DOUBLE}),@out::@sep_sales_per_sq_foot({type = DOUBLE}),@out::@oct_sales_per_sq_foot({type = DOUBLE}),@out::@nov_sales_per_sq_foot({type = DOUBLE}),@out::@dec_sales_per_sq_foot({type = DOUBLE}),@out::@jan_net({type = DECIMAL(38,2)}),@out::@feb_net({type = DECIMAL(38,2)}),@out::@mar_net({type = DECIMAL(38,2)}),@out::@apr_net({type = DECIMAL(38,2)}),@out::@may_net({type = DECIMAL(38,2)}),@out::@jun_net({type = DECIMAL(38,2)}),@out::@jul_net({type = DECIMAL(38,2)}),@out::@aug_net({type = DECIMAL(38,2)}),@out::@sep_net({type = DECIMAL(38,2)}),@out::@oct_net({type = DECIMAL(38,2)}),@out::@nov_net({type = DECIMAL(38,2)}),@out::@dec_net({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection w_warehouse_name : VARCHAR
      duck.projection w_warehouse_sq_ft : INTEGER
      duck.projection w_city : VARCHAR
      duck.projection w_county : VARCHAR
      duck.projection w_state : VARCHAR
      duck.projection w_country : VARCHAR
      duck.projection ship_carriers : VARCHAR
      duck.projection year : INTEGER
      duck.projection jan_sales : DECIMAL(38,2)
      duck.projection feb_sales : DECIMAL(38,2)
      duck.projection mar_sales : DECIMAL(38,2)
      duck.projection apr_sales : DECIMAL(38,2)
      duck.projection may_sales : DECIMAL(38,2)
      duck.projection jun_sales : DECIMAL(38,2)
      duck.projection jul_sales : DECIMAL(38,2)
      duck.projection aug_sales : DECIMAL(38,2)
      duck.projection sep_sales : DECIMAL(38,2)
      duck.projection oct_sales : DECIMAL(38,2)
      duck.projection nov_sales : DECIMAL(38,2)
      duck.projection dec_sales : DECIMAL(38,2)
      duck.projection jan_sales_per_sq_foot : DOUBLE
      duck.projection feb_sales_per_sq_foot : DOUBLE
      duck.projection mar_sales_per_sq_foot : DOUBLE
      duck.projection apr_sales_per_sq_foot : DOUBLE
      duck.projection may_sales_per_sq_foot : DOUBLE
      duck.projection jun_sales_per_sq_foot : DOUBLE
      duck.projection jul_sales_per_sq_foot : DOUBLE
      duck.projection aug_sales_per_sq_foot : DOUBLE
      duck.projection sep_sales_per_sq_foot : DOUBLE
      duck.projection oct_sales_per_sq_foot : DOUBLE
      duck.projection nov_sales_per_sq_foot : DOUBLE
      duck.projection dec_sales_per_sq_foot : DOUBLE
      duck.projection jan_net : DECIMAL(38,2)
      duck.projection feb_net : DECIMAL(38,2)
      duck.projection mar_net : DECIMAL(38,2)
      duck.projection apr_net : DECIMAL(38,2)
      duck.projection may_net : DECIMAL(38,2)
      duck.projection jun_net : DECIMAL(38,2)
      duck.projection jul_net : DECIMAL(38,2)
      duck.projection aug_net : DECIMAL(38,2)
      duck.projection sep_net : DECIMAL(38,2)
      duck.projection oct_net : DECIMAL(38,2)
      duck.projection nov_net : DECIMAL(38,2)
      duck.projection dec_net : DECIMAL(38,2)
      duck.aggregate w_warehouse_name : VARCHAR
      duck.aggregate w_warehouse_sq_ft : INTEGER
      duck.aggregate w_city : VARCHAR
      duck.aggregate w_county : VARCHAR
      duck.aggregate w_state : VARCHAR
      duck.aggregate w_country : VARCHAR
      duck.aggregate ship_carriers : VARCHAR
      duck.aggregate year : INTEGER
      duck.aggregate sum(jan_sales) : DECIMAL(38,2)
      duck.aggregate sum(feb_sales) : DECIMAL(38,2)
      duck.aggregate sum(mar_sales) : DECIMAL(38,2)
      duck.aggregate sum(apr_sales) : DECIMAL(38,2)
      duck.aggregate sum(may_sales) : DECIMAL(38,2)
      duck.aggregate sum(jun_sales) : DECIMAL(38,2)
      duck.aggregate sum(jul_sales) : DECIMAL(38,2)
      duck.aggregate sum(aug_sales) : DECIMAL(38,2)
      duck.aggregate sum(sep_sales) : DECIMAL(38,2)
      duck.aggregate sum(oct_sales) : DECIMAL(38,2)
      duck.aggregate sum(nov_sales) : DECIMAL(38,2)
      duck.aggregate sum(dec_sales) : DECIMAL(38,2)
      duck.aggregate sum((CAST(jan_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(feb_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(mar_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(apr_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(may_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(jun_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(jul_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(aug_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(sep_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(oct_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(nov_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum((CAST(dec_sales AS DOUBLE) / CAST(w_warehouse_sq_ft AS DOUBLE))) : DOUBLE
      duck.aggregate sum(jan_net) : DECIMAL(38,2)
      duck.aggregate sum(feb_net) : DECIMAL(38,2)
      duck.aggregate sum(mar_net) : DECIMAL(38,2)
      duck.aggregate sum(apr_net) : DECIMAL(38,2)
      duck.aggregate sum(may_net) : DECIMAL(38,2)
      duck.aggregate sum(jun_net) : DECIMAL(38,2)
      duck.aggregate sum(jul_net) : DECIMAL(38,2)
      duck.aggregate sum(aug_net) : DECIMAL(38,2)
      duck.aggregate sum(sep_net) : DECIMAL(38,2)
      duck.aggregate sum(oct_net) : DECIMAL(38,2)
      duck.aggregate sum(nov_net) : DECIMAL(38,2)
      duck.aggregate sum(dec_net) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %18 [@out::@w_warehouse_name,@out::@w_warehouse_sq_ft,@out::@w_city,@out::@w_county,@out::@w_state,@out::@w_country,@out::@ship_carriers,@out::@year,@out::@jan_sales,@out::@feb_sales,@out::@mar_sales,@out::@apr_sales,@out::@may_sales,@out::@jun_sales,@out::@jul_sales,@out::@aug_sales,@out::@sep_sales,@out::@oct_sales,@out::@nov_sales,@out::@dec_sales,@out::@jan_sales_per_sq_foot,@out::@feb_sales_per_sq_foot,@out::@mar_sales_per_sq_foot,@out::@apr_sales_per_sq_foot,@out::@may_sales_per_sq_foot,@out::@jun_sales_per_sq_foot,@out::@jul_sales_per_sq_foot,@out::@aug_sales_per_sq_foot,@out::@sep_sales_per_sq_foot,@out::@oct_sales_per_sq_foot,@out::@nov_sales_per_sq_foot,@out::@dec_sales_per_sq_foot,@out::@jan_net,@out::@feb_net,@out::@mar_net,@out::@apr_net,@out::@may_net,@out::@jun_net,@out::@jul_net,@out::@aug_net,@out::@sep_net,@out::@oct_net,@out::@nov_net,@out::@dec_net] => ["w_warehouse_name", "w_warehouse_sq_ft", "w_city", "w_county", "w_state", "w_country", "ship_carriers", "year", "jan_sales", "feb_sales", "mar_sales", "apr_sales", "may_sales", "jun_sales", "jul_sales", "aug_sales", "sep_sales", "oct_sales", "nov_sales", "dec_sales", "jan_sales_per_sq_foot", "feb_sales_per_sq_foot", "mar_sales_per_sq_foot", "apr_sales_per_sq_foot", "may_sales_per_sq_foot", "jun_sales_per_sq_foot", "jul_sales_per_sq_foot", "aug_sales_per_sq_foot", "sep_sales_per_sq_foot", "oct_sales_per_sq_foot", "nov_sales_per_sq_foot", "dec_sales_per_sq_foot", "jan_net", "feb_net", "mar_net", "apr_net", "may_net", "jun_net", "jul_net", "aug_net", "sep_net", "oct_net", "nov_net", "dec_net"] {result_id = 0 : i32, workers = 8}
    return
  }
}
