module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER, hd_vehicle_count = INTEGER}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_hdemo_sk = INTEGER, ss_sold_time_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_minute = INTEGER, t_time_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = INTEGER})}
    %2 = dbq.scan  {rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_minute => @time_dim::@t_minute({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_2::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_2::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["((hd_dep_count = CAST(0 AS INTEGER)) AND (hd_vehicle_count <= (0 + 2))) OR ((hd_dep_count = CAST(-1 AS INTEGER)) AND (hd_vehicle_count <= (-1 + 2))) OR ((hd_dep_count = CAST(1 AS INTEGER)) AND (hd_vehicle_count <= (1 + 2)))"], rows = 288.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_2::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_2::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_2::@hd_vehicle_count({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(t_hour = CAST(9 AS INTEGER)) AND (t_minute < CAST(30 AS INTEGER))"], rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_2::@t_hour({type = INTEGER}), t_minute => @time_dim_2::@t_minute({type = INTEGER}), t_time_sk => @time_dim_2::@t_time_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_2::@s_store_name({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_3::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_3::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_3::@ss_store_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["((hd_dep_count = CAST(0 AS INTEGER)) AND (hd_vehicle_count <= (0 + 2))) OR ((hd_dep_count = CAST(-1 AS INTEGER)) AND (hd_vehicle_count <= (-1 + 2))) OR ((hd_dep_count = CAST(1 AS INTEGER)) AND (hd_vehicle_count <= (1 + 2)))"], rows = 288.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_3::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_3::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_3::@hd_vehicle_count({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["(t_hour = CAST(9 AS INTEGER)) AND (t_minute >= CAST(30 AS INTEGER))"], rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_3::@t_hour({type = INTEGER}), t_minute => @time_dim_3::@t_minute({type = INTEGER}), t_time_sk => @time_dim_3::@t_time_sk({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_3::@s_store_name({type = VARCHAR}), s_store_sk => @store_3::@s_store_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_4::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_4::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_4::@ss_store_sk({type = INTEGER})}
    %13 = dbq.scan  {pushdown = ["((hd_dep_count = CAST(0 AS INTEGER)) AND (hd_vehicle_count <= (0 + 2))) OR ((hd_dep_count = CAST(-1 AS INTEGER)) AND (hd_vehicle_count <= (-1 + 2))) OR ((hd_dep_count = CAST(1 AS INTEGER)) AND (hd_vehicle_count <= (1 + 2)))"], rows = 288.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_4::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_4::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_4::@hd_vehicle_count({type = INTEGER})}
    %14 = dbq.scan  {pushdown = ["(t_hour = CAST(10 AS INTEGER)) AND (t_minute < CAST(30 AS INTEGER))"], rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_4::@t_hour({type = INTEGER}), t_minute => @time_dim_4::@t_minute({type = INTEGER}), t_time_sk => @time_dim_4::@t_time_sk({type = INTEGER})}
    %15 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_4::@s_store_name({type = VARCHAR}), s_store_sk => @store_4::@s_store_sk({type = INTEGER})}
    %16 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_5::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_5::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_5::@ss_store_sk({type = INTEGER})}
    %17 = dbq.scan  {pushdown = ["((hd_dep_count = CAST(0 AS INTEGER)) AND (hd_vehicle_count <= (0 + 2))) OR ((hd_dep_count = CAST(-1 AS INTEGER)) AND (hd_vehicle_count <= (-1 + 2))) OR ((hd_dep_count = CAST(1 AS INTEGER)) AND (hd_vehicle_count <= (1 + 2)))"], rows = 288.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_5::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_5::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_5::@hd_vehicle_count({type = INTEGER})}
    %18 = dbq.scan  {pushdown = ["(t_hour = CAST(10 AS INTEGER)) AND (t_minute >= CAST(30 AS INTEGER))"], rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_5::@t_hour({type = INTEGER}), t_minute => @time_dim_5::@t_minute({type = INTEGER}), t_time_sk => @time_dim_5::@t_time_sk({type = INTEGER})}
    %19 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_5::@s_store_name({type = VARCHAR}), s_store_sk => @store_5::@s_store_sk({type = INTEGER})}
    %20 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_6::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_6::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_6::@ss_store_sk({type = INTEGER})}
    %21 = dbq.scan  {pushdown = ["((hd_dep_count = CAST(0 AS INTEGER)) AND (hd_vehicle_count <= (0 + 2))) OR ((hd_dep_count = CAST(-1 AS INTEGER)) AND (hd_vehicle_count <= (-1 + 2))) OR ((hd_dep_count = CAST(1 AS INTEGER)) AND (hd_vehicle_count <= (1 + 2)))"], rows = 288.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_6::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_6::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_6::@hd_vehicle_count({type = INTEGER})}
    %22 = dbq.scan  {pushdown = ["(t_hour = CAST(11 AS INTEGER)) AND (t_minute < CAST(30 AS INTEGER))"], rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_6::@t_hour({type = INTEGER}), t_minute => @time_dim_6::@t_minute({type = INTEGER}), t_time_sk => @time_dim_6::@t_time_sk({type = INTEGER})}
    %23 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_6::@s_store_name({type = VARCHAR}), s_store_sk => @store_6::@s_store_sk({type = INTEGER})}
    %24 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_7::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_7::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_7::@ss_store_sk({type = INTEGER})}
    %25 = dbq.scan  {pushdown = ["((hd_dep_count = CAST(0 AS INTEGER)) AND (hd_vehicle_count <= (0 + 2))) OR ((hd_dep_count = CAST(-1 AS INTEGER)) AND (hd_vehicle_count <= (-1 + 2))) OR ((hd_dep_count = CAST(1 AS INTEGER)) AND (hd_vehicle_count <= (1 + 2)))"], rows = 288.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_7::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_7::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_7::@hd_vehicle_count({type = INTEGER})}
    %26 = dbq.scan  {pushdown = ["(t_hour = CAST(11 AS INTEGER)) AND (t_minute >= CAST(30 AS INTEGER))"], rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_7::@t_hour({type = INTEGER}), t_minute => @time_dim_7::@t_minute({type = INTEGER}), t_time_sk => @time_dim_7::@t_time_sk({type = INTEGER})}
    %27 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_7::@s_store_name({type = VARCHAR}), s_store_sk => @store_7::@s_store_sk({type = INTEGER})}
    %28 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_8::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_8::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_8::@ss_store_sk({type = INTEGER})}
    %29 = dbq.scan  {pushdown = ["((hd_dep_count = CAST(0 AS INTEGER)) AND (hd_vehicle_count <= (0 + 2))) OR ((hd_dep_count = CAST(-1 AS INTEGER)) AND (hd_vehicle_count <= (-1 + 2))) OR ((hd_dep_count = CAST(1 AS INTEGER)) AND (hd_vehicle_count <= (1 + 2)))"], rows = 288.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_8::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_8::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_8::@hd_vehicle_count({type = INTEGER})}
    %30 = dbq.scan  {pushdown = ["(t_hour = CAST(12 AS INTEGER)) AND (t_minute < CAST(30 AS INTEGER))"], rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_8::@t_hour({type = INTEGER}), t_minute => @time_dim_8::@t_minute({type = INTEGER}), t_time_sk => @time_dim_8::@t_time_sk({type = INTEGER})}
    %31 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_8::@s_store_name({type = VARCHAR}), s_store_sk => @store_8::@s_store_sk({type = INTEGER})}
    %32 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %33 = dbq.fence %32, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %34 = dbq.fence %33, %3 computes : [@t4::@c0({type = BIGINT}),@t6::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection h8_30_to_9 : BIGINT
      duck.aggregate count_star() : BIGINT
      duck.filter (@store_sales::@ss_sold_time_sk = @time_dim::@t_time_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_hdemo_sk = @household_demographics::@hd_demo_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_store_sk = @store::@s_store_sk) : BOOLEAN
      duck.filter (@time_dim::@t_hour = CAST(8 AS INTEGER)) : BOOLEAN
      duck.filter (@time_dim::@t_minute >= CAST(30 AS INTEGER)) : BOOLEAN
      duck.filter (((@household_demographics::@hd_dep_count = CAST(0 AS INTEGER)) AND (@household_demographics::@hd_vehicle_count <= (0 + 2))) OR ((@household_demographics::@hd_dep_count = CAST(-1 AS INTEGER)) AND (@household_demographics::@hd_vehicle_count <= (-1 + 2))) OR ((@household_demographics::@hd_dep_count = CAST(1 AS INTEGER)) AND (@household_demographics::@hd_vehicle_count <= (1 + 2)))) : BOOLEAN
      duck.filter (@store::@s_store_name = CAST('ese' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    %35 = dbq.join inner %6, %4  on [@time_dim_2::@t_time_sk] = [@store_sales_2::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1200041.0 : f64}
    %36 = dbq.join inner %5, %35  on [@household_demographics_2::@hd_demo_sk] = [@store_sales_2::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 51606.0 : f64}
    %37 = dbq.join inner %7, %36  on [@store_2::@s_store_sk] = [@store_sales_2::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6192.0 : f64}
    %38 = dbq.fence %37 computes : [@t14::@c0({type = BIGINT}),@t16::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection h9_to_9_30 : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    %39 = dbq.fence %34, %38 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %40 = dbq.join inner %10, %8  on [@time_dim_3::@t_time_sk] = [@store_sales_3::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1200041.0 : f64}
    %41 = dbq.join inner %9, %40  on [@household_demographics_3::@hd_demo_sk] = [@store_sales_3::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 51606.0 : f64}
    %42 = dbq.join inner %11, %41  on [@store_3::@s_store_sk] = [@store_sales_3::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6192.0 : f64}
    %43 = dbq.fence %42 computes : [@t24::@c0({type = BIGINT}),@t26::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection h9_30_to_10 : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    %44 = dbq.fence %39, %43 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %45 = dbq.join inner %14, %12  on [@time_dim_4::@t_time_sk] = [@store_sales_4::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1200041.0 : f64}
    %46 = dbq.join inner %13, %45  on [@household_demographics_4::@hd_demo_sk] = [@store_sales_4::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 51606.0 : f64}
    %47 = dbq.join inner %15, %46  on [@store_4::@s_store_sk] = [@store_sales_4::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6192.0 : f64}
    %48 = dbq.fence %47 computes : [@t34::@c0({type = BIGINT}),@t36::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection h10_to_10_30 : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    %49 = dbq.fence %44, %48 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %50 = dbq.join inner %18, %16  on [@time_dim_5::@t_time_sk] = [@store_sales_5::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1200041.0 : f64}
    %51 = dbq.join inner %17, %50  on [@household_demographics_5::@hd_demo_sk] = [@store_sales_5::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 51606.0 : f64}
    %52 = dbq.join inner %19, %51  on [@store_5::@s_store_sk] = [@store_sales_5::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6192.0 : f64}
    %53 = dbq.fence %52 computes : [@t44::@c0({type = BIGINT}),@t46::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection h10_30_to_11 : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    %54 = dbq.fence %49, %53 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %55 = dbq.join inner %22, %20  on [@time_dim_6::@t_time_sk] = [@store_sales_6::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1200041.0 : f64}
    %56 = dbq.join inner %21, %55  on [@household_demographics_6::@hd_demo_sk] = [@store_sales_6::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 51606.0 : f64}
    %57 = dbq.join inner %23, %56  on [@store_6::@s_store_sk] = [@store_sales_6::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6192.0 : f64}
    %58 = dbq.fence %57 computes : [@t54::@c0({type = BIGINT}),@t56::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection h11_to_11_30 : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    %59 = dbq.fence %54, %58 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %60 = dbq.join inner %26, %24  on [@time_dim_7::@t_time_sk] = [@store_sales_7::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1200041.0 : f64}
    %61 = dbq.join inner %25, %60  on [@household_demographics_7::@hd_demo_sk] = [@store_sales_7::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 51606.0 : f64}
    %62 = dbq.join inner %27, %61  on [@store_7::@s_store_sk] = [@store_sales_7::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6192.0 : f64}
    %63 = dbq.fence %62 computes : [@t64::@c0({type = BIGINT}),@t66::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection h11_30_to_12 : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    %64 = dbq.fence %59, %63 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %65 = dbq.join inner %30, %28  on [@time_dim_8::@t_time_sk] = [@store_sales_8::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1200041.0 : f64}
    %66 = dbq.join inner %29, %65  on [@household_demographics_8::@hd_demo_sk] = [@store_sales_8::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 51606.0 : f64}
    %67 = dbq.join inner %31, %66  on [@store_8::@s_store_sk] = [@store_sales_8::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6192.0 : f64}
    %68 = dbq.fence %67 computes : [@t74::@c0({type = BIGINT}),@t76::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection h12_to_12_30 : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    %69 = dbq.fence %64, %68 computes : [@out::@h8_30_to_9({type = BIGINT}),@out::@h9_to_9_30({type = BIGINT}),@out::@h9_30_to_10({type = BIGINT}),@out::@h10_to_10_30({type = BIGINT}),@out::@h10_30_to_11({type = BIGINT}),@out::@h11_to_11_30({type = BIGINT}),@out::@h11_30_to_12({type = BIGINT}),@out::@h12_to_12_30({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t4::@c0 : BIGINT
      duck.projection @t14::@c0 : BIGINT
      duck.projection @t24::@c0 : BIGINT
      duck.projection @t34::@c0 : BIGINT
      duck.projection @t44::@c0 : BIGINT
      duck.projection @t54::@c0 : BIGINT
      duck.projection @t64::@c0 : BIGINT
      duck.projection @t74::@c0 : BIGINT
      tuples.return
    }
    dbq.result %69 [@out::@h8_30_to_9,@out::@h9_to_9_30,@out::@h9_30_to_10,@out::@h10_to_10_30,@out::@h10_30_to_11,@out::@h11_to_11_30,@out::@h11_30_to_12,@out::@h12_to_12_30] => ["h8_30_to_9", "h9_to_9_30", "h9_30_to_10", "h10_to_10_30", "h10_30_to_11", "h11_to_11_30", "h11_30_to_12", "h12_to_12_30"] {result_id = 0 : i32, workers = 8}
    return
  }
}
