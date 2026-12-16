module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER, hd_vehicle_count = INTEGER}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_hdemo_sk = INTEGER, ss_sold_time_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_minute = INTEGER, t_time_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["((hd_dep_count = 0) AND (hd_vehicle_count <= 2)) OR ((hd_dep_count = '-1') AND (hd_vehicle_count <= 1)) OR ((hd_dep_count = 1) AND (hd_vehicle_count <= 3))"], rows = 1040.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["((hd_dep_count = 0) AND (hd_vehicle_count <= 2)) OR ((hd_dep_count = '-1') AND (hd_vehicle_count <= 1)) OR ((hd_dep_count = 1) AND (hd_vehicle_count <= 3))"], rows = 1040.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics_1::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_1::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_1::@hd_vehicle_count({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["((hd_dep_count = 0) AND (hd_vehicle_count <= 2)) OR ((hd_dep_count = '-1') AND (hd_vehicle_count <= 1)) OR ((hd_dep_count = 1) AND (hd_vehicle_count <= 3))"], rows = 1040.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics_2::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_2::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_2::@hd_vehicle_count({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["((hd_dep_count = 0) AND (hd_vehicle_count <= 2)) OR ((hd_dep_count = '-1') AND (hd_vehicle_count <= 1)) OR ((hd_dep_count = 1) AND (hd_vehicle_count <= 3))"], rows = 1040.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics_3::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_3::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_3::@hd_vehicle_count({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["((hd_dep_count = 0) AND (hd_vehicle_count <= 2)) OR ((hd_dep_count = '-1') AND (hd_vehicle_count <= 1)) OR ((hd_dep_count = 1) AND (hd_vehicle_count <= 3))"], rows = 1040.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics_4::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_4::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_4::@hd_vehicle_count({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["((hd_dep_count = 0) AND (hd_vehicle_count <= 2)) OR ((hd_dep_count = '-1') AND (hd_vehicle_count <= 1)) OR ((hd_dep_count = 1) AND (hd_vehicle_count <= 3))"], rows = 1040.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics_5::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_5::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_5::@hd_vehicle_count({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["((hd_dep_count = 0) AND (hd_vehicle_count <= 2)) OR ((hd_dep_count = '-1') AND (hd_vehicle_count <= 1)) OR ((hd_dep_count = 1) AND (hd_vehicle_count <= 3))"], rows = 1040.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics_6::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_6::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_6::@hd_vehicle_count({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["((hd_dep_count = 0) AND (hd_vehicle_count <= 2)) OR ((hd_dep_count = '-1') AND (hd_vehicle_count <= 1)) OR ((hd_dep_count = 1) AND (hd_vehicle_count <= 3))"], rows = 1040.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics_7::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_7::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_7::@hd_vehicle_count({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store_1::@s_store_name({type = VARCHAR}), s_store_sk => @store_1::@s_store_sk({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store_2::@s_store_name({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store_3::@s_store_name({type = VARCHAR}), s_store_sk => @store_3::@s_store_sk({type = INTEGER})}
    %12 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store_4::@s_store_name({type = VARCHAR}), s_store_sk => @store_4::@s_store_sk({type = INTEGER})}
    %13 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store_5::@s_store_name({type = VARCHAR}), s_store_sk => @store_5::@s_store_sk({type = INTEGER})}
    %14 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store_6::@s_store_name({type = VARCHAR}), s_store_sk => @store_6::@s_store_sk({type = INTEGER})}
    %15 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store_7::@s_store_name({type = VARCHAR}), s_store_sk => @store_7::@s_store_sk({type = INTEGER})}
    %16 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %17 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales_1::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_1::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_1::@ss_store_sk({type = INTEGER})}
    %18 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales_2::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_2::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %19 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales_3::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_3::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_3::@ss_store_sk({type = INTEGER})}
    %20 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales_4::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_4::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_4::@ss_store_sk({type = INTEGER})}
    %21 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales_5::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_5::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_5::@ss_store_sk({type = INTEGER})}
    %22 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales_6::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_6::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_6::@ss_store_sk({type = INTEGER})}
    %23 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales_7::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_7::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_7::@ss_store_sk({type = INTEGER})}
    %24 = dbq.scan  {pushdown = ["(t_minute >= 30) AND (t_hour = 8)"], rows = 1759.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_minute => @time_dim::@t_minute({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %25 = dbq.scan  {pushdown = ["(t_minute < 30) AND (t_hour = 9)"], rows = 1812.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim_1::@t_hour({type = INTEGER}), t_minute => @time_dim_1::@t_minute({type = INTEGER}), t_time_sk => @time_dim_1::@t_time_sk({type = INTEGER})}
    %26 = dbq.scan  {pushdown = ["(t_minute >= 30) AND (t_hour = 9)"], rows = 1825.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim_2::@t_hour({type = INTEGER}), t_minute => @time_dim_2::@t_minute({type = INTEGER}), t_time_sk => @time_dim_2::@t_time_sk({type = INTEGER})}
    %27 = dbq.scan  {pushdown = ["(t_minute < 30) AND (t_hour = 10)"], rows = 1842.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim_3::@t_hour({type = INTEGER}), t_minute => @time_dim_3::@t_minute({type = INTEGER}), t_time_sk => @time_dim_3::@t_time_sk({type = INTEGER})}
    %28 = dbq.scan  {pushdown = ["(t_minute >= 30) AND (t_hour = 10)"], rows = 1856.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim_4::@t_hour({type = INTEGER}), t_minute => @time_dim_4::@t_minute({type = INTEGER}), t_time_sk => @time_dim_4::@t_time_sk({type = INTEGER})}
    %29 = dbq.scan  {pushdown = ["(t_minute < 30) AND (t_hour = 11)"], rows = 1811.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim_5::@t_hour({type = INTEGER}), t_minute => @time_dim_5::@t_minute({type = INTEGER}), t_time_sk => @time_dim_5::@t_time_sk({type = INTEGER})}
    %30 = dbq.scan  {pushdown = ["(t_minute >= 30) AND (t_hour = 11)"], rows = 1824.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim_6::@t_hour({type = INTEGER}), t_minute => @time_dim_6::@t_minute({type = INTEGER}), t_time_sk => @time_dim_6::@t_time_sk({type = INTEGER})}
    %31 = dbq.scan  {pushdown = ["(t_minute < 30) AND (t_hour = 12)"], rows = 1679.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim_7::@t_hour({type = INTEGER}), t_minute => @time_dim_7::@t_minute({type = INTEGER}), t_time_sk => @time_dim_7::@t_time_sk({type = INTEGER})}
    %32 = dbq.fence %16, %24 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_sold_time_sk = @time_dim::@t_time_sk : BOOLEAN
      tuples.return
    }
    %33 = dbq.fence %32, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_store_sk = @store::@s_store_sk : BOOLEAN
      tuples.return
    }
    %34 = dbq.fence %33, %0 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @household_demographics::@hd_demo_sk = @store_sales::@ss_hdemo_sk : BOOLEAN
      tuples.return
    }
    %35 = dbq.fence %17, %25 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_1::@ss_sold_time_sk = @time_dim_1::@t_time_sk : BOOLEAN
      tuples.return
    }
    %36 = dbq.fence %35, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_1::@ss_store_sk = @store_1::@s_store_sk : BOOLEAN
      tuples.return
    }
    %37 = dbq.fence %36, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @household_demographics_1::@hd_demo_sk = @store_sales_1::@ss_hdemo_sk : BOOLEAN
      tuples.return
    }
    %38 = dbq.fence %34, %37 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %39 = dbq.fence %18, %26 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_2::@ss_sold_time_sk = @time_dim_2::@t_time_sk : BOOLEAN
      tuples.return
    }
    %40 = dbq.fence %39, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_2::@ss_store_sk = @store_2::@s_store_sk : BOOLEAN
      tuples.return
    }
    %41 = dbq.fence %40, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @household_demographics_2::@hd_demo_sk = @store_sales_2::@ss_hdemo_sk : BOOLEAN
      tuples.return
    }
    %42 = dbq.fence %38, %41 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %43 = dbq.fence %19, %27 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_3::@ss_sold_time_sk = @time_dim_3::@t_time_sk : BOOLEAN
      tuples.return
    }
    %44 = dbq.fence %43, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_3::@ss_store_sk = @store_3::@s_store_sk : BOOLEAN
      tuples.return
    }
    %45 = dbq.fence %44, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @household_demographics_3::@hd_demo_sk = @store_sales_3::@ss_hdemo_sk : BOOLEAN
      tuples.return
    }
    %46 = dbq.fence %42, %45 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %47 = dbq.fence %20, %28 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_4::@ss_sold_time_sk = @time_dim_4::@t_time_sk : BOOLEAN
      tuples.return
    }
    %48 = dbq.fence %47, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_4::@ss_store_sk = @store_4::@s_store_sk : BOOLEAN
      tuples.return
    }
    %49 = dbq.fence %48, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @household_demographics_4::@hd_demo_sk = @store_sales_4::@ss_hdemo_sk : BOOLEAN
      tuples.return
    }
    %50 = dbq.fence %46, %49 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %51 = dbq.fence %21, %29 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_5::@ss_sold_time_sk = @time_dim_5::@t_time_sk : BOOLEAN
      tuples.return
    }
    %52 = dbq.fence %51, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_5::@ss_store_sk = @store_5::@s_store_sk : BOOLEAN
      tuples.return
    }
    %53 = dbq.fence %52, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @household_demographics_5::@hd_demo_sk = @store_sales_5::@ss_hdemo_sk : BOOLEAN
      tuples.return
    }
    %54 = dbq.fence %50, %53 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %55 = dbq.fence %22, %30 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_6::@ss_sold_time_sk = @time_dim_6::@t_time_sk : BOOLEAN
      tuples.return
    }
    %56 = dbq.fence %55, %14 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_6::@ss_store_sk = @store_6::@s_store_sk : BOOLEAN
      tuples.return
    }
    %57 = dbq.fence %56, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @household_demographics_6::@hd_demo_sk = @store_sales_6::@ss_hdemo_sk : BOOLEAN
      tuples.return
    }
    %58 = dbq.fence %54, %57 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %59 = dbq.fence %23, %31 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_7::@ss_sold_time_sk = @time_dim_7::@t_time_sk : BOOLEAN
      tuples.return
    }
    %60 = dbq.fence %59, %15 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_7::@ss_store_sk = @store_7::@s_store_sk : BOOLEAN
      tuples.return
    }
    %61 = dbq.fence %60, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @household_demographics_7::@hd_demo_sk = @store_sales_7::@ss_hdemo_sk : BOOLEAN
      tuples.return
    }
    %62 = dbq.fence %58, %61 computes : [@out::@h8_30_to_9({type = BIGINT}),@out::@h9_to_9_30({type = BIGINT}),@out::@h9_30_to_10({type = BIGINT}),@out::@h10_to_10_30({type = BIGINT}),@out::@h10_30_to_11({type = BIGINT}),@out::@h11_to_11_30({type = BIGINT}),@out::@h11_30_to_12({type = BIGINT}),@out::@h12_to_12_30({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection count(*) : BIGINT
      duck.projection count(*) : BIGINT
      duck.projection count(*) : BIGINT
      duck.projection count(*) : BIGINT
      duck.projection count(*) : BIGINT
      duck.projection count(*) : BIGINT
      duck.projection count(*) : BIGINT
      duck.projection count(*) : BIGINT
      tuples.return
    }
    dbq.result %62 [@out::@h8_30_to_9,@out::@h9_to_9_30,@out::@h9_30_to_10,@out::@h10_to_10_30,@out::@h10_30_to_11,@out::@h11_to_11_30,@out::@h11_30_to_12,@out::@h12_to_12_30] => ["h8_30_to_9", "h9_to_9_30", "h9_30_to_10", "h10_to_10_30", "h10_30_to_11", "h11_to_11_30", "h11_30_to_12", "h12_to_12_30"] {result_id = 0 : i32, workers = 2}
    return
  }
}
