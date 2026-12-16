module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER, hd_vehicle_count = INTEGER}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_hdemo_sk = INTEGER, ss_sold_time_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_minute = INTEGER, t_time_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0) AND hd_vehicle_count <= Int32(2) OR hd_dep_count = Int32(-1) AND hd_vehicle_count <= Int32(1) OR hd_dep_count = Int32(1) AND hd_vehicle_count <= Int32(3)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0) AND hd_vehicle_count <= Int32(2) OR hd_dep_count = Int32(-1) AND hd_vehicle_count <= Int32(1) OR hd_dep_count = Int32(1) AND hd_vehicle_count <= Int32(3)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_2::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_2::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_2::@hd_vehicle_count({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0) AND hd_vehicle_count <= Int32(2) OR hd_dep_count = Int32(-1) AND hd_vehicle_count <= Int32(1) OR hd_dep_count = Int32(1) AND hd_vehicle_count <= Int32(3)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_3::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_3::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_3::@hd_vehicle_count({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0) AND hd_vehicle_count <= Int32(2) OR hd_dep_count = Int32(-1) AND hd_vehicle_count <= Int32(1) OR hd_dep_count = Int32(1) AND hd_vehicle_count <= Int32(3)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_4::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_4::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_4::@hd_vehicle_count({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0) AND hd_vehicle_count <= Int32(2) OR hd_dep_count = Int32(-1) AND hd_vehicle_count <= Int32(1) OR hd_dep_count = Int32(1) AND hd_vehicle_count <= Int32(3)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_5::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_5::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_5::@hd_vehicle_count({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0) AND hd_vehicle_count <= Int32(2) OR hd_dep_count = Int32(-1) AND hd_vehicle_count <= Int32(1) OR hd_dep_count = Int32(1) AND hd_vehicle_count <= Int32(3)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_6::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_6::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_6::@hd_vehicle_count({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0) AND hd_vehicle_count <= Int32(2) OR hd_dep_count = Int32(-1) AND hd_vehicle_count <= Int32(1) OR hd_dep_count = Int32(1) AND hd_vehicle_count <= Int32(3)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_7::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_7::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_7::@hd_vehicle_count({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0) AND hd_vehicle_count <= Int32(2) OR hd_dep_count = Int32(-1) AND hd_vehicle_count <= Int32(1) OR hd_dep_count = Int32(1) AND hd_vehicle_count <= Int32(3)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_8::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_8::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics_8::@hd_vehicle_count({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_2::@s_store_name({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_3::@s_store_name({type = VARCHAR}), s_store_sk => @store_3::@s_store_sk({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_4::@s_store_name({type = VARCHAR}), s_store_sk => @store_4::@s_store_sk({type = INTEGER})}
    %12 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_5::@s_store_name({type = VARCHAR}), s_store_sk => @store_5::@s_store_sk({type = INTEGER})}
    %13 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_6::@s_store_name({type = VARCHAR}), s_store_sk => @store_6::@s_store_sk({type = INTEGER})}
    %14 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_7::@s_store_name({type = VARCHAR}), s_store_sk => @store_7::@s_store_sk({type = INTEGER})}
    %15 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_8::@s_store_name({type = VARCHAR}), s_store_sk => @store_8::@s_store_sk({type = INTEGER})}
    %16 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %17 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_2::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_2::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %18 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_3::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_3::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_3::@ss_store_sk({type = INTEGER})}
    %19 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_4::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_4::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_4::@ss_store_sk({type = INTEGER})}
    %20 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_5::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_5::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_5::@ss_store_sk({type = INTEGER})}
    %21 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_6::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_6::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_6::@ss_store_sk({type = INTEGER})}
    %22 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_7::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_7::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_7::@ss_store_sk({type = INTEGER})}
    %23 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales_8::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales_8::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales_8::@ss_store_sk({type = INTEGER})}
    %24 = dbq.scan  {pushdown = ["(t_hour = Int32(8)) AND (t_minute >= Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_minute => @time_dim::@t_minute({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %25 = dbq.scan  {pushdown = ["(t_hour = Int32(9)) AND (t_minute < Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_2::@t_hour({type = INTEGER}), t_minute => @time_dim_2::@t_minute({type = INTEGER}), t_time_sk => @time_dim_2::@t_time_sk({type = INTEGER})}
    %26 = dbq.scan  {pushdown = ["(t_hour = Int32(9)) AND (t_minute >= Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_3::@t_hour({type = INTEGER}), t_minute => @time_dim_3::@t_minute({type = INTEGER}), t_time_sk => @time_dim_3::@t_time_sk({type = INTEGER})}
    %27 = dbq.scan  {pushdown = ["(t_hour = Int32(10)) AND (t_minute < Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_4::@t_hour({type = INTEGER}), t_minute => @time_dim_4::@t_minute({type = INTEGER}), t_time_sk => @time_dim_4::@t_time_sk({type = INTEGER})}
    %28 = dbq.scan  {pushdown = ["(t_hour = Int32(10)) AND (t_minute >= Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_5::@t_hour({type = INTEGER}), t_minute => @time_dim_5::@t_minute({type = INTEGER}), t_time_sk => @time_dim_5::@t_time_sk({type = INTEGER})}
    %29 = dbq.scan  {pushdown = ["(t_hour = Int32(11)) AND (t_minute < Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_6::@t_hour({type = INTEGER}), t_minute => @time_dim_6::@t_minute({type = INTEGER}), t_time_sk => @time_dim_6::@t_time_sk({type = INTEGER})}
    %30 = dbq.scan  {pushdown = ["(t_hour = Int32(11)) AND (t_minute >= Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_7::@t_hour({type = INTEGER}), t_minute => @time_dim_7::@t_minute({type = INTEGER}), t_time_sk => @time_dim_7::@t_time_sk({type = INTEGER})}
    %31 = dbq.scan  {pushdown = ["(t_hour = Int32(12)) AND (t_minute < Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_8::@t_hour({type = INTEGER}), t_minute => @time_dim_8::@t_minute({type = INTEGER}), t_time_sk => @time_dim_8::@t_time_sk({type = INTEGER})}
    %32 = dbq.join inner %0, %16  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %33 = dbq.join inner %24, %32  on [@time_dim::@t_time_sk] = [@store_sales::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %34 = dbq.join inner %8, %33  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %35 = dbq.fence %34 computes : [@t38::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: s1 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS h8_30_to_9 : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %36 = dbq.join inner %1, %17  on [@household_demographics_2::@hd_demo_sk] = [@store_sales_2::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %37 = dbq.join inner %25, %36  on [@time_dim_2::@t_time_sk] = [@store_sales_2::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %38 = dbq.join inner %9, %37  on [@store_2::@s_store_sk] = [@store_sales_2::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %39 = dbq.fence %38 computes : [@t39::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: s2 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS h9_to_9_30 : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %40 = dbq.fence %35, %39 computes : [@t37::@c0({type = BIGINT}),@t37::@c1({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %41 = dbq.join inner %2, %18  on [@household_demographics_3::@hd_demo_sk] = [@store_sales_3::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %42 = dbq.join inner %26, %41  on [@time_dim_3::@t_time_sk] = [@store_sales_3::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %43 = dbq.join inner %10, %42  on [@store_3::@s_store_sk] = [@store_sales_3::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %44 = dbq.fence %43 computes : [@t40::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: s3 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS h9_30_to_10 : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %45 = dbq.fence %40, %44 computes : [@t36::@c0({type = BIGINT}),@t36::@c1({type = BIGINT}),@t36::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %46 = dbq.join inner %3, %19  on [@household_demographics_4::@hd_demo_sk] = [@store_sales_4::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %47 = dbq.join inner %27, %46  on [@time_dim_4::@t_time_sk] = [@store_sales_4::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %48 = dbq.join inner %11, %47  on [@store_4::@s_store_sk] = [@store_sales_4::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %49 = dbq.fence %48 computes : [@t41::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: s4 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS h10_to_10_30 : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %50 = dbq.fence %45, %49 computes : [@t35::@c0({type = BIGINT}),@t35::@c1({type = BIGINT}),@t35::@c2({type = BIGINT}),@t35::@c3({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %51 = dbq.join inner %4, %20  on [@household_demographics_5::@hd_demo_sk] = [@store_sales_5::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %52 = dbq.join inner %28, %51  on [@time_dim_5::@t_time_sk] = [@store_sales_5::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %53 = dbq.join inner %12, %52  on [@store_5::@s_store_sk] = [@store_sales_5::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %54 = dbq.fence %53 computes : [@t42::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: s5 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS h10_30_to_11 : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %55 = dbq.fence %50, %54 computes : [@t34::@c0({type = BIGINT}),@t34::@c1({type = BIGINT}),@t34::@c2({type = BIGINT}),@t34::@c3({type = BIGINT}),@t34::@c4({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %56 = dbq.join inner %5, %21  on [@household_demographics_6::@hd_demo_sk] = [@store_sales_6::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %57 = dbq.join inner %29, %56  on [@time_dim_6::@t_time_sk] = [@store_sales_6::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %58 = dbq.join inner %13, %57  on [@store_6::@s_store_sk] = [@store_sales_6::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %59 = dbq.fence %58 computes : [@t43::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: s6 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS h11_to_11_30 : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %60 = dbq.fence %55, %59 computes : [@t33::@c0({type = BIGINT}),@t33::@c1({type = BIGINT}),@t33::@c2({type = BIGINT}),@t33::@c3({type = BIGINT}),@t33::@c4({type = BIGINT}),@t33::@c5({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %61 = dbq.join inner %6, %22  on [@household_demographics_7::@hd_demo_sk] = [@store_sales_7::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %62 = dbq.join inner %30, %61  on [@time_dim_7::@t_time_sk] = [@store_sales_7::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %63 = dbq.join inner %14, %62  on [@store_7::@s_store_sk] = [@store_sales_7::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %64 = dbq.fence %63 computes : [@t44::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: s7 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS h11_30_to_12 : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %65 = dbq.fence %60, %64 computes : [@t32::@c0({type = BIGINT}),@t32::@c1({type = BIGINT}),@t32::@c2({type = BIGINT}),@t32::@c3({type = BIGINT}),@t32::@c4({type = BIGINT}),@t32::@c5({type = BIGINT}),@t32::@c6({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %66 = dbq.join inner %7, %23  on [@household_demographics_8::@hd_demo_sk] = [@store_sales_8::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %67 = dbq.join inner %31, %66  on [@time_dim_8::@t_time_sk] = [@store_sales_8::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %68 = dbq.join inner %15, %67  on [@store_8::@s_store_sk] = [@store_sales_8::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 221546.0 : f64}
    %69 = dbq.fence %68 computes : [@t45::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: s8 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS h12_to_12_30 : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %70 = dbq.fence %65, %69 computes : [@out::@c({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    dbq.result %70 [@out::@c] => ["c"] {result_id = 0 : i32, workers = 8}
    return
  }
}
