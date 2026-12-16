module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER, cr_refunded_cash = DECIMAL(7,2), cr_reversed_charge = DECIMAL(7,2), cr_store_credit = DECIMAL(7,2)}}
  dbq.table @catalog_sales {columns = {cs_ext_list_price = DECIMAL(7,2), cs_item_sk = INTEGER, cs_order_number = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_current_hdemo_sk = INTEGER, c_customer_sk = INTEGER, c_first_sales_date_sk = INTEGER, c_first_shipto_date_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR, ca_street_name = VARCHAR, ca_street_number = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_income_band_sk = INTEGER}}
  dbq.table @income_band {columns = {ib_income_band_sk = INTEGER}}
  dbq.table @item {columns = {i_color = VARCHAR, i_current_price = DECIMAL(7,2), i_item_sk = INTEGER, i_product_name = VARCHAR}}
  dbq.table @promotion {columns = {p_promo_sk = INTEGER}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER, s_zip = VARCHAR}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_cdemo_sk = INTEGER, ss_coupon_amt = DECIMAL(7,2), ss_customer_sk = INTEGER, ss_hdemo_sk = INTEGER, ss_item_sk = INTEGER, ss_list_price = DECIMAL(7,2), ss_promo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER, ss_wholesale_cost = DECIMAL(7,2)}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL(7,2)}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER}), ss_wholesale_cost => @store_sales::@ss_wholesale_cost({type = DECIMAL(7,2)})}
    %1 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_list_price => @catalog_sales::@cs_ext_list_price({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER})}
    %3 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_refunded_cash => @catalog_returns::@cr_refunded_cash({type = DECIMAL(7,2)}), cr_reversed_charge => @catalog_returns::@cr_reversed_charge({type = DECIMAL(7,2)}), cr_store_credit => @catalog_returns::@cr_store_credit({type = DECIMAL(7,2)})}
    %4 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %6 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER}), s_zip => @store::@s_zip({type = VARCHAR})}
    %8 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_current_hdemo_sk => @customer::@c_current_hdemo_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_sales_date_sk => @customer::@c_first_sales_date_sk({type = INTEGER}), c_first_shipto_date_sk => @customer::@c_first_shipto_date_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %10 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics_2::@cd_demo_sk({type = INTEGER}), cd_marital_status => @customer_demographics_2::@cd_marital_status({type = VARCHAR})}
    %11 = dbq.scan  {rows = 500.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 7200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_income_band_sk => @household_demographics::@hd_income_band_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 7200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_2::@hd_demo_sk({type = INTEGER}), hd_income_band_sk => @household_demographics_2::@hd_income_band_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_city => @customer_address::@ca_city({type = VARCHAR}), ca_street_name => @customer_address::@ca_street_name({type = VARCHAR}), ca_street_number => @customer_address::@ca_street_number({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %15 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_city => @customer_address_2::@ca_city({type = VARCHAR}), ca_street_name => @customer_address_2::@ca_street_name({type = VARCHAR}), ca_street_number => @customer_address_2::@ca_street_number({type = VARCHAR}), ca_zip => @customer_address_2::@ca_zip({type = VARCHAR})}
    %16 = dbq.scan  {rows = 20.0 : f64, table_identifier = "income_band", total_rows = 20.0 : f64} strategy = full columns: {ib_income_band_sk => @income_band::@ib_income_band_sk({type = INTEGER})}
    %17 = dbq.scan  {rows = 20.0 : f64, table_identifier = "income_band", total_rows = 20.0 : f64} strategy = full columns: {ib_income_band_sk => @income_band_2::@ib_income_band_sk({type = INTEGER})}
    %18 = dbq.scan  {rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @item::@i_color({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL(7,2)}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_product_name => @item::@i_product_name({type = VARCHAR})}
    %19 = dbq.fence %2, %3 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL(38,2)}),@t6::@c2({type = DECIMAL(38,2)}),@t7::@c0({type = INTEGER}),@t8::@c0({type = DECIMAL(38,2)}),@t8::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection cs_item_sk : INTEGER
      duck.projection sale : DECIMAL(38,2)
      duck.projection refund : DECIMAL(38,2)
      duck.filter (sum(cs_ext_list_price) > (CAST(2 AS DECIMAL(38,0)) * sum(((cr_refunded_cash + cr_reversed_charge) + cr_store_credit)))) : BOOLEAN
      duck.aggregate @catalog_sales::@cs_item_sk : INTEGER
      duck.aggregate sum(@catalog_sales::@cs_ext_list_price) : DECIMAL(38,2)
      duck.aggregate sum(((@catalog_returns::@cr_refunded_cash + @catalog_returns::@cr_reversed_charge) + @catalog_returns::@cr_store_credit)) : DECIMAL(38,2)
      duck.filter (@catalog_sales::@cs_item_sk = @catalog_returns::@cr_item_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_order_number = @catalog_returns::@cr_order_number) : BOOLEAN
      tuples.return
    }
    %20 = dbq.fence %0, %1 computes : [@t12::@c0({type = INTEGER}),@t12::@c1({type = DECIMAL(38,2)}),@t12::@c2({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %21 = dbq.fence %20, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %22 = dbq.fence %21, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %23 = dbq.fence %22, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %24 = dbq.fence %23, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.fence %24, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %26 = dbq.fence %25, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %27 = dbq.fence %26, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %28 = dbq.fence %27, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %29 = dbq.fence %28, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %30 = dbq.fence %29, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %31 = dbq.fence %30, %14 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %32 = dbq.fence %31, %15 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %33 = dbq.fence %32, %16 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %34 = dbq.fence %33, %17 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %35 = dbq.fence %34, %18 computes : [@t28::@c0({type = VARCHAR}),@t28::@c1({type = INTEGER}),@t28::@c2({type = VARCHAR}),@t28::@c3({type = VARCHAR}),@t28::@c4({type = VARCHAR}),@t28::@c5({type = VARCHAR}),@t28::@c6({type = VARCHAR}),@t28::@c7({type = VARCHAR}),@t28::@c8({type = VARCHAR}),@t28::@c9({type = VARCHAR}),@t28::@c10({type = VARCHAR}),@t28::@c11({type = VARCHAR}),@t28::@c12({type = INTEGER}),@t28::@c13({type = INTEGER}),@t28::@c14({type = INTEGER}),@t28::@c15({type = BIGINT}),@t28::@c16({type = DECIMAL(38,2)}),@t28::@c17({type = DECIMAL(38,2)}),@t28::@c18({type = DECIMAL(38,2)}),@t29::@c0({type = VARCHAR}),@t29::@c1({type = INTEGER}),@t29::@c2({type = VARCHAR}),@t29::@c3({type = VARCHAR}),@t29::@c4({type = VARCHAR}),@t29::@c5({type = VARCHAR}),@t29::@c6({type = VARCHAR}),@t29::@c7({type = VARCHAR}),@t29::@c8({type = VARCHAR}),@t29::@c9({type = VARCHAR}),@t29::@c10({type = VARCHAR}),@t29::@c11({type = VARCHAR}),@t29::@c12({type = INTEGER}),@t29::@c13({type = INTEGER}),@t29::@c14({type = INTEGER}),@t30::@c0({type = BIGINT}),@t30::@c1({type = DECIMAL(38,2)}),@t30::@c2({type = DECIMAL(38,2)}),@t30::@c3({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection product_name : VARCHAR
      duck.projection item_sk : INTEGER
      duck.projection store_name : VARCHAR
      duck.projection store_zip : VARCHAR
      duck.projection b_street_number : VARCHAR
      duck.projection b_street_name : VARCHAR
      duck.projection b_city : VARCHAR
      duck.projection b_zip : VARCHAR
      duck.projection c_street_number : VARCHAR
      duck.projection c_street_name : VARCHAR
      duck.projection c_city : VARCHAR
      duck.projection c_zip : VARCHAR
      duck.projection syear : INTEGER
      duck.projection fsyear : INTEGER
      duck.projection s2year : INTEGER
      duck.projection cnt : BIGINT
      duck.projection s1 : DECIMAL(38,2)
      duck.projection s2 : DECIMAL(38,2)
      duck.projection s3 : DECIMAL(38,2)
      duck.aggregate @item::@i_product_name : VARCHAR
      duck.aggregate @item::@i_item_sk : INTEGER
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate @store::@s_zip : VARCHAR
      duck.aggregate @customer_address::@ca_street_number : VARCHAR
      duck.aggregate @customer_address::@ca_street_name : VARCHAR
      duck.aggregate @customer_address::@ca_city : VARCHAR
      duck.aggregate @customer_address::@ca_zip : VARCHAR
      duck.aggregate @customer_address_2::@ca_street_number : VARCHAR
      duck.aggregate @customer_address_2::@ca_street_name : VARCHAR
      duck.aggregate @customer_address_2::@ca_city : VARCHAR
      duck.aggregate @customer_address_2::@ca_zip : VARCHAR
      duck.aggregate @date_dim::@d_year : INTEGER
      duck.aggregate @date_dim_2::@d_year : INTEGER
      duck.aggregate @date_dim_3::@d_year : INTEGER
      duck.aggregate count_star() : BIGINT
      duck.aggregate sum(@store_sales::@ss_wholesale_cost) : DECIMAL(38,2)
      duck.aggregate sum(@store_sales::@ss_list_price) : DECIMAL(38,2)
      duck.aggregate sum(@store_sales::@ss_coupon_amt) : DECIMAL(38,2)
      duck.filter (@store_sales::@ss_store_sk = @store::@s_store_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_cdemo_sk = @customer_demographics::@cd_demo_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_hdemo_sk = @household_demographics::@hd_demo_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_addr_sk = @customer_address::@ca_address_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @store_returns::@sr_item_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_ticket_number = @store_returns::@sr_ticket_number) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @t12::@c0) : BOOLEAN
      duck.filter (@customer::@c_current_cdemo_sk = @customer_demographics_2::@cd_demo_sk) : BOOLEAN
      duck.filter (@customer::@c_current_hdemo_sk = @household_demographics_2::@hd_demo_sk) : BOOLEAN
      duck.filter (@customer::@c_current_addr_sk = @customer_address_2::@ca_address_sk) : BOOLEAN
      duck.filter (@customer::@c_first_sales_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@customer::@c_first_shipto_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_promo_sk = @promotion::@p_promo_sk) : BOOLEAN
      duck.filter (@household_demographics::@hd_income_band_sk = @income_band::@ib_income_band_sk) : BOOLEAN
      duck.filter (@household_demographics_2::@hd_income_band_sk = @income_band_2::@ib_income_band_sk) : BOOLEAN
      duck.filter (@customer_demographics::@cd_marital_status != @customer_demographics_2::@cd_marital_status) : BOOLEAN
      duck.filter (@item::@i_color IN (CAST('blue' AS VARCHAR), CAST('dodger' AS VARCHAR), CAST('navy' AS VARCHAR), CAST('almond' AS VARCHAR), CAST('khaki' AS VARCHAR), CAST('tan' AS VARCHAR))) : BOOLEAN
      duck.filter (CAST(@item::@i_current_price AS DECIMAL(12,2)) BETWEEN CAST(29 AS DECIMAL(12,2)) AND CAST((29 + 10) AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (CAST(@item::@i_current_price AS DECIMAL(12,2)) BETWEEN CAST((29 + 1) AS DECIMAL(12,2)) AND CAST((29 + 15) AS DECIMAL(12,2))) : BOOLEAN
      tuples.return
    }
    %36 = dbq.fence %35 computes : [@t36::@c0({type = VARCHAR}),@t36::@c1({type = VARCHAR}),@t36::@c2({type = VARCHAR}),@t36::@c3({type = VARCHAR}),@t36::@c4({type = VARCHAR}),@t36::@c5({type = VARCHAR}),@t36::@c6({type = VARCHAR}),@t36::@c7({type = VARCHAR}),@t36::@c8({type = VARCHAR}),@t36::@c9({type = VARCHAR}),@t36::@c10({type = VARCHAR}),@t36::@c11({type = INTEGER}),@t36::@c12({type = BIGINT}),@t36::@c13({type = DECIMAL(38,2)}),@t36::@c14({type = DECIMAL(38,2)}),@t36::@c15({type = DECIMAL(38,2)}),@t36::@c16({type = DECIMAL(38,2)}),@t36::@c17({type = DECIMAL(38,2)}),@t36::@c18({type = DECIMAL(38,2)}),@t36::@c19({type = INTEGER}),@t36::@c20({type = BIGINT}),@t34::@c0({type = VARCHAR}),@t34::@c1({type = INTEGER}),@t34::@c2({type = VARCHAR}),@t34::@c3({type = VARCHAR}),@t34::@c4({type = VARCHAR}),@t34::@c5({type = VARCHAR}),@t34::@c6({type = VARCHAR}),@t34::@c7({type = VARCHAR}),@t34::@c8({type = VARCHAR}),@t34::@c9({type = VARCHAR}),@t34::@c10({type = VARCHAR}),@t34::@c11({type = VARCHAR}),@t34::@c12({type = INTEGER}),@t34::@c13({type = INTEGER}),@t34::@c14({type = INTEGER}),@t34::@c15({type = BIGINT}),@t34::@c16({type = DECIMAL(38,2)}),@t34::@c17({type = DECIMAL(38,2)}),@t34::@c18({type = DECIMAL(38,2)}),@t35::@c0({type = VARCHAR}),@t35::@c1({type = INTEGER}),@t35::@c2({type = VARCHAR}),@t35::@c3({type = VARCHAR}),@t35::@c4({type = VARCHAR}),@t35::@c5({type = VARCHAR}),@t35::@c6({type = VARCHAR}),@t35::@c7({type = VARCHAR}),@t35::@c8({type = VARCHAR}),@t35::@c9({type = VARCHAR}),@t35::@c10({type = VARCHAR}),@t35::@c11({type = VARCHAR}),@t35::@c12({type = INTEGER}),@t35::@c13({type = INTEGER}),@t35::@c14({type = INTEGER}),@t35::@c15({type = BIGINT}),@t35::@c16({type = DECIMAL(38,2)}),@t35::@c17({type = DECIMAL(38,2)}),@t35::@c18({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection product_name : VARCHAR
      duck.projection store_name : VARCHAR
      duck.projection store_zip : VARCHAR
      duck.projection b_street_number : VARCHAR
      duck.projection b_street_name : VARCHAR
      duck.projection b_city : VARCHAR
      duck.projection b_zip : VARCHAR
      duck.projection c_street_number : VARCHAR
      duck.projection c_street_name : VARCHAR
      duck.projection c_city : VARCHAR
      duck.projection c_zip : VARCHAR
      duck.projection syear : INTEGER
      duck.projection cnt : BIGINT
      duck.projection s11 : DECIMAL(38,2)
      duck.projection s21 : DECIMAL(38,2)
      duck.projection s31 : DECIMAL(38,2)
      duck.projection s12 : DECIMAL(38,2)
      duck.projection s22 : DECIMAL(38,2)
      duck.projection s32 : DECIMAL(38,2)
      duck.projection syear : INTEGER
      duck.projection cnt : BIGINT
      duck.filter (item_sk = item_sk) : BOOLEAN
      duck.filter (syear = CAST(2001 AS INTEGER)) : BOOLEAN
      duck.filter (syear = (2001 + 1)) : BOOLEAN
      duck.filter (cnt <= cnt) : BOOLEAN
      duck.filter (store_name = store_name) : BOOLEAN
      duck.filter (store_zip = store_zip) : BOOLEAN
      tuples.return
    }
    %37 = dbq.fence %19, %36 computes : [@out::@cs_item_sk({type = INTEGER}),@out::@sale({type = DECIMAL(38,2)}),@out::@refund({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %37 [@out::@cs_item_sk,@out::@sale,@out::@refund] => ["cs_item_sk", "sale", "refund"] {result_id = 0 : i32, workers = 8}
    return
  }
}
