module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER, cr_refunded_cash = DECIMAL, cr_reversed_charge = DECIMAL, cr_store_credit = DECIMAL}}
  dbq.table @catalog_sales {columns = {cs_ext_list_price = DECIMAL, cs_item_sk = INTEGER, cs_order_number = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_current_hdemo_sk = INTEGER, c_customer_sk = INTEGER, c_first_sales_date_sk = INTEGER, c_first_shipto_date_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR, ca_street_name = VARCHAR, ca_street_number = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_income_band_sk = INTEGER}}
  dbq.table @income_band {columns = {ib_income_band_sk = INTEGER}}
  dbq.table @item {columns = {i_color = VARCHAR, i_current_price = DECIMAL, i_item_sk = INTEGER, i_product_name = VARCHAR}}
  dbq.table @promotion {columns = {p_promo_sk = INTEGER}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER, s_zip = VARCHAR}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_cdemo_sk = INTEGER, ss_coupon_amt = DECIMAL, ss_customer_sk = INTEGER, ss_hdemo_sk = INTEGER, ss_item_sk = INTEGER, ss_list_price = DECIMAL, ss_promo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER, ss_wholesale_cost = DECIMAL}}
  func.func @main() {
    %0 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @ad1::@ca_address_sk({type = INTEGER}), ca_city => @ad1::@ca_city({type = VARCHAR}), ca_street_name => @ad1::@ca_street_name({type = VARCHAR}), ca_street_number => @ad1::@ca_street_number({type = VARCHAR}), ca_zip => @ad1::@ca_zip({type = VARCHAR})}
    %1 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @ad1_2::@ca_address_sk({type = INTEGER}), ca_city => @ad1_2::@ca_city({type = VARCHAR}), ca_street_name => @ad1_2::@ca_street_name({type = VARCHAR}), ca_street_number => @ad1_2::@ca_street_number({type = VARCHAR}), ca_zip => @ad1_2::@ca_zip({type = VARCHAR})}
    %2 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @ad2::@ca_address_sk({type = INTEGER}), ca_city => @ad2::@ca_city({type = VARCHAR}), ca_street_name => @ad2::@ca_street_name({type = VARCHAR}), ca_street_number => @ad2::@ca_street_number({type = VARCHAR}), ca_zip => @ad2::@ca_zip({type = VARCHAR})}
    %3 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @ad2_2::@ca_address_sk({type = INTEGER}), ca_city => @ad2_2::@ca_city({type = VARCHAR}), ca_street_name => @ad2_2::@ca_street_name({type = VARCHAR}), ca_street_number => @ad2_2::@ca_street_number({type = VARCHAR}), ca_zip => @ad2_2::@ca_zip({type = VARCHAR})}
    %4 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_refunded_cash => @catalog_returns::@cr_refunded_cash({type = DECIMAL}), cr_reversed_charge => @catalog_returns::@cr_reversed_charge({type = DECIMAL}), cr_store_credit => @catalog_returns::@cr_store_credit({type = DECIMAL})}
    %5 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns_2::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns_2::@cr_order_number({type = INTEGER}), cr_refunded_cash => @catalog_returns_2::@cr_refunded_cash({type = DECIMAL}), cr_reversed_charge => @catalog_returns_2::@cr_reversed_charge({type = DECIMAL}), cr_store_credit => @catalog_returns_2::@cr_store_credit({type = DECIMAL})}
    %6 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_list_price => @catalog_sales::@cs_ext_list_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER})}
    %7 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_list_price => @catalog_sales_2::@cs_ext_list_price({type = DECIMAL}), cs_item_sk => @catalog_sales_2::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales_2::@cs_order_number({type = INTEGER})}
    %8 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = INTEGER}), cd_marital_status => @cd1::@cd_marital_status({type = VARCHAR})}
    %9 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd1_2::@cd_demo_sk({type = INTEGER}), cd_marital_status => @cd1_2::@cd_marital_status({type = VARCHAR})}
    %10 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = INTEGER}), cd_marital_status => @cd2::@cd_marital_status({type = VARCHAR})}
    %11 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd2_2::@cd_demo_sk({type = INTEGER}), cd_marital_status => @cd2_2::@cd_marital_status({type = VARCHAR})}
    %12 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_current_hdemo_sk => @customer::@c_current_hdemo_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_sales_date_sk => @customer::@c_first_sales_date_sk({type = INTEGER}), c_first_shipto_date_sk => @customer::@c_first_shipto_date_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer_2::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer_2::@c_current_cdemo_sk({type = INTEGER}), c_current_hdemo_sk => @customer_2::@c_current_hdemo_sk({type = INTEGER}), c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER}), c_first_sales_date_sk => @customer_2::@c_first_sales_date_sk({type = INTEGER}), c_first_shipto_date_sk => @customer_2::@c_first_shipto_date_sk({type = INTEGER})}
    %14 = dbq.scan  {pushdown = ["d_year = Int32(2001)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %15 = dbq.scan  {pushdown = ["d_year = Int32(2002)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1_2::@d_date_sk({type = INTEGER}), d_year => @d1_2::@d_year({type = INTEGER})}
    %16 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %17 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2_2::@d_date_sk({type = INTEGER}), d_year => @d2_2::@d_year({type = INTEGER})}
    %18 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = INTEGER}), d_year => @d3::@d_year({type = INTEGER})}
    %19 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3_2::@d_date_sk({type = INTEGER}), d_year => @d3_2::@d_year({type = INTEGER})}
    %20 = dbq.scan  {rows = 7200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @hd1::@hd_demo_sk({type = INTEGER}), hd_income_band_sk => @hd1::@hd_income_band_sk({type = INTEGER})}
    %21 = dbq.scan  {rows = 7200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @hd1_2::@hd_demo_sk({type = INTEGER}), hd_income_band_sk => @hd1_2::@hd_income_band_sk({type = INTEGER})}
    %22 = dbq.scan  {rows = 7200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @hd2::@hd_demo_sk({type = INTEGER}), hd_income_band_sk => @hd2::@hd_income_band_sk({type = INTEGER})}
    %23 = dbq.scan  {rows = 7200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @hd2_2::@hd_demo_sk({type = INTEGER}), hd_income_band_sk => @hd2_2::@hd_income_band_sk({type = INTEGER})}
    %24 = dbq.scan  {rows = 20.0 : f64, table_identifier = "income_band", total_rows = 20.0 : f64} strategy = full columns: {ib_income_band_sk => @ib1::@ib_income_band_sk({type = INTEGER})}
    %25 = dbq.scan  {rows = 20.0 : f64, table_identifier = "income_band", total_rows = 20.0 : f64} strategy = full columns: {ib_income_band_sk => @ib1_2::@ib_income_band_sk({type = INTEGER})}
    %26 = dbq.scan  {rows = 20.0 : f64, table_identifier = "income_band", total_rows = 20.0 : f64} strategy = full columns: {ib_income_band_sk => @ib2::@ib_income_band_sk({type = INTEGER})}
    %27 = dbq.scan  {rows = 20.0 : f64, table_identifier = "income_band", total_rows = 20.0 : f64} strategy = full columns: {ib_income_band_sk => @ib2_2::@ib_income_band_sk({type = INTEGER})}
    %28 = dbq.scan  {pushdown = ["(i_color IN ([Utf8('blue'), Utf8('dodger'), Utf8('navy'), Utf8('almond'), Utf8('khaki'), Utf8('tan')])) AND (i_current_price >= Decimal128(Some(2900),7,2)) AND (i_current_price <= Decimal128(Some(3900),7,2)) AND (i_current_price >= Decimal128(Some(3000),7,2)) AND (i_current_price <= Decimal128(Some(4400),7,2))"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @item::@i_color({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_product_name => @item::@i_product_name({type = VARCHAR})}
    %29 = dbq.scan  {pushdown = ["(i_color IN ([Utf8('blue'), Utf8('dodger'), Utf8('navy'), Utf8('almond'), Utf8('khaki'), Utf8('tan')])) AND (i_current_price >= Decimal128(Some(2900),7,2)) AND (i_current_price <= Decimal128(Some(3900),7,2)) AND (i_current_price >= Decimal128(Some(3000),7,2)) AND (i_current_price <= Decimal128(Some(4400),7,2))"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @item_2::@i_color({type = VARCHAR}), i_current_price => @item_2::@i_current_price({type = DECIMAL}), i_item_sk => @item_2::@i_item_sk({type = INTEGER}), i_product_name => @item_2::@i_product_name({type = VARCHAR})}
    %30 = dbq.scan  {rows = 500.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %31 = dbq.scan  {rows = 500.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_promo_sk => @promotion_2::@p_promo_sk({type = INTEGER})}
    %32 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER}), s_zip => @store::@s_zip({type = VARCHAR})}
    %33 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store_2::@s_store_name({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER}), s_zip => @store_2::@s_zip({type = VARCHAR})}
    %34 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %35 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns_2::@sr_item_sk({type = INTEGER}), sr_ticket_number => @store_returns_2::@sr_ticket_number({type = INTEGER})}
    %36 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL}), ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER}), ss_wholesale_cost => @store_sales::@ss_wholesale_cost({type = DECIMAL})}
    %37 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales_2::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales_2::@ss_cdemo_sk({type = INTEGER}), ss_coupon_amt => @store_sales_2::@ss_coupon_amt({type = DECIMAL}), ss_customer_sk => @store_sales_2::@ss_customer_sk({type = INTEGER}), ss_hdemo_sk => @store_sales_2::@ss_hdemo_sk({type = INTEGER}), ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales_2::@ss_list_price({type = DECIMAL}), ss_promo_sk => @store_sales_2::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales_2::@ss_ticket_number({type = INTEGER}), ss_wholesale_cost => @store_sales_2::@ss_wholesale_cost({type = DECIMAL})}
    %38 = dbq.join inner %4, %6  on [@catalog_returns::@cr_item_sk,@catalog_returns::@cr_order_number] = [@catalog_sales::@cs_item_sk,@catalog_sales::@cs_order_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 12958875.0 : f64}
    %39 = dbq.fence %38 computes : [@t40::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: cs_ui : VARCHAR
      duck.projection catalog_sales.cs_item_sk : INTEGER
      duck.filter Filter: CAST(sum(catalog_sales.cs_ext_list_price) AS Decimal128(38, 2)) > Decimal128(Some(2),20,0) * sum(catalog_returns.cr_refunded_cash + catalog_returns.cr_reversed_charge + catalog_returns.cr_store_credit) : VARCHAR
      duck.aggregate @catalog_sales::@cs_item_sk : INTEGER
      duck.aggregate sum(@catalog_sales::@cs_ext_list_price) : DECIMAL
      duck.aggregate sum(@catalog_returns::@cr_refunded_cash + @catalog_returns::@cr_reversed_charge + @catalog_returns::@cr_store_credit) : DECIMAL
      duck.projection @catalog_sales::@cs_item_sk : INTEGER
      duck.projection @catalog_sales::@cs_ext_list_price : DECIMAL
      duck.projection @catalog_returns::@cr_refunded_cash : DECIMAL
      duck.projection @catalog_returns::@cr_reversed_charge : DECIMAL
      duck.projection @catalog_returns::@cr_store_credit : DECIMAL
      tuples.return
    } attributes {rows = 2591775.0 : f64}
    %40 = dbq.join inner %34, %36  on [@store_returns::@sr_item_sk,@store_returns::@sr_ticket_number] = [@store_sales::@ss_item_sk,@store_sales::@ss_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 34506371.0 : f64}
    %41 = dbq.join inner %39, %40  on [@t40::@c0] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %42 = dbq.join inner %14, %41  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %43 = dbq.join inner %32, %42  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %44 = dbq.join inner %43, %12  on [@store_sales::@ss_customer_sk] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %45 = dbq.join inner %44, %16  on [@customer::@c_first_sales_date_sk] = [@d2::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %46 = dbq.join inner %45, %18  on [@customer::@c_first_shipto_date_sk] = [@d3::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %47 = dbq.join inner %46, %8  on [@store_sales::@ss_cdemo_sk] = [@cd1::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %48 = dbq.join inner %47, %10  on [@customer::@c_current_cdemo_sk] = [@cd2::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %49 = dbq.join inner %30, %48  on [@promotion::@p_promo_sk] = [@store_sales::@ss_promo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %50 = dbq.join inner %20, %49  on [@hd1::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %51 = dbq.join inner %22, %50  on [@hd2::@hd_demo_sk] = [@customer::@c_current_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %52 = dbq.join inner %51, %0  on [@store_sales::@ss_addr_sk] = [@ad1::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %53 = dbq.join inner %52, %2  on [@customer::@c_current_addr_sk] = [@ad2::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %54 = dbq.join inner %24, %53  on [@ib1::@ib_income_band_sk] = [@hd1::@hd_income_band_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %55 = dbq.join inner %26, %54  on [@ib2::@ib_income_band_sk] = [@hd2::@hd_income_band_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %56 = dbq.join inner %55, %28  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %57 = dbq.fence %56 computes : [@t38::@c0({type = VARCHAR}),@t38::@c1({type = INTEGER}),@t38::@c2({type = VARCHAR}),@t38::@c3({type = VARCHAR}),@t38::@c4({type = VARCHAR}),@t38::@c5({type = VARCHAR}),@t38::@c6({type = VARCHAR}),@t38::@c7({type = VARCHAR}),@t38::@c8({type = VARCHAR}),@t38::@c9({type = VARCHAR}),@t38::@c10({type = VARCHAR}),@t38::@c11({type = VARCHAR}),@t38::@c12({type = INTEGER}),@t38::@c13({type = BIGINT}),@t38::@c14({type = DECIMAL}),@t38::@c15({type = DECIMAL}),@t38::@c16({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: cs1 : VARCHAR
      duck.subqueryalias SubqueryAlias: cross_sales : VARCHAR
      duck.projection item.i_product_name AS product_name : VARCHAR
      duck.projection item.i_item_sk AS item_sk : INTEGER
      duck.projection store.s_store_name AS store_name : VARCHAR
      duck.projection store.s_zip AS store_zip : VARCHAR
      duck.projection ad1.ca_street_number AS b_street_number : VARCHAR
      duck.projection ad1.ca_street_name AS b_street_name : VARCHAR
      duck.projection ad1.ca_city AS b_city : VARCHAR
      duck.projection ad1.ca_zip AS b_zip : VARCHAR
      duck.projection ad2.ca_street_number AS c_street_number : VARCHAR
      duck.projection ad2.ca_street_name AS c_street_name : VARCHAR
      duck.projection ad2.ca_city AS c_city : VARCHAR
      duck.projection ad2.ca_zip AS c_zip : VARCHAR
      duck.projection d1.d_year AS syear : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt : BIGINT
      duck.projection sum(store_sales.ss_wholesale_cost) AS s1 : DECIMAL
      duck.projection sum(store_sales.ss_list_price) AS s2 : DECIMAL
      duck.projection sum(store_sales.ss_coupon_amt) AS s3 : DECIMAL
      duck.aggregate @item::@i_product_name : VARCHAR
      duck.aggregate @item::@i_item_sk : INTEGER
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate @store::@s_zip : VARCHAR
      duck.aggregate @ad1::@ca_street_number : VARCHAR
      duck.aggregate @ad1::@ca_street_name : VARCHAR
      duck.aggregate @ad1::@ca_city : VARCHAR
      duck.aggregate @ad1::@ca_zip : VARCHAR
      duck.aggregate @ad2::@ca_street_number : VARCHAR
      duck.aggregate @ad2::@ca_street_name : VARCHAR
      duck.aggregate @ad2::@ca_city : VARCHAR
      duck.aggregate @ad2::@ca_zip : VARCHAR
      duck.aggregate @d1::@d_year : INTEGER
      duck.aggregate @d2::@d_year : INTEGER
      duck.aggregate @d3::@d_year : INTEGER
      duck.aggregate count(Int64(1)) : BIGINT
      duck.aggregate sum(@store_sales::@ss_wholesale_cost) : DECIMAL
      duck.aggregate sum(@store_sales::@ss_list_price) : DECIMAL
      duck.aggregate sum(@store_sales::@ss_coupon_amt) : DECIMAL
      duck.projection @store_sales::@ss_wholesale_cost : DECIMAL
      duck.projection @store_sales::@ss_list_price : DECIMAL
      duck.projection @store_sales::@ss_coupon_amt : DECIMAL
      duck.projection @d1::@d_year : INTEGER
      duck.projection @d2::@d_year : INTEGER
      duck.projection @d3::@d_year : INTEGER
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @store::@s_zip : VARCHAR
      duck.projection @ad1::@ca_street_number : VARCHAR
      duck.projection @ad1::@ca_street_name : VARCHAR
      duck.projection @ad1::@ca_city : VARCHAR
      duck.projection @ad1::@ca_zip : VARCHAR
      duck.projection @ad2::@ca_street_number : VARCHAR
      duck.projection @ad2::@ca_street_name : VARCHAR
      duck.projection @ad2::@ca_city : VARCHAR
      duck.projection @ad2::@ca_zip : VARCHAR
      duck.projection @item::@i_item_sk : INTEGER
      duck.projection @item::@i_product_name : VARCHAR
      duck.filter @cd2::@cd_marital_status != @cd1::@cd_marital_status : BOOLEAN
      tuples.return
    }
    %58 = dbq.join inner %5, %7  on [@catalog_returns_2::@cr_item_sk,@catalog_returns_2::@cr_order_number] = [@catalog_sales_2::@cs_item_sk,@catalog_sales_2::@cs_order_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 12958875.0 : f64}
    %59 = dbq.fence %58 computes : [@t41::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: cs_ui : VARCHAR
      duck.projection catalog_sales.cs_item_sk : INTEGER
      duck.filter Filter: CAST(sum(catalog_sales.cs_ext_list_price) AS Decimal128(38, 2)) > Decimal128(Some(2),20,0) * sum(catalog_returns.cr_refunded_cash + catalog_returns.cr_reversed_charge + catalog_returns.cr_store_credit) : VARCHAR
      duck.aggregate @catalog_sales_2::@cs_item_sk : INTEGER
      duck.aggregate sum(@catalog_sales_2::@cs_ext_list_price) : DECIMAL
      duck.aggregate sum(@catalog_returns_2::@cr_refunded_cash + @catalog_returns_2::@cr_reversed_charge + @catalog_returns_2::@cr_store_credit) : DECIMAL
      duck.projection @catalog_sales_2::@cs_item_sk : INTEGER
      duck.projection @catalog_sales_2::@cs_ext_list_price : DECIMAL
      duck.projection @catalog_returns_2::@cr_refunded_cash : DECIMAL
      duck.projection @catalog_returns_2::@cr_reversed_charge : DECIMAL
      duck.projection @catalog_returns_2::@cr_store_credit : DECIMAL
      tuples.return
    } attributes {rows = 2591775.0 : f64}
    %60 = dbq.join inner %35, %37  on [@store_returns_2::@sr_item_sk,@store_returns_2::@sr_ticket_number] = [@store_sales_2::@ss_item_sk,@store_sales_2::@ss_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 34506371.0 : f64}
    %61 = dbq.join inner %59, %60  on [@t41::@c0] = [@store_sales_2::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %62 = dbq.join inner %15, %61  on [@d1_2::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %63 = dbq.join inner %33, %62  on [@store_2::@s_store_sk] = [@store_sales_2::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %64 = dbq.join inner %63, %13  on [@store_sales_2::@ss_customer_sk] = [@customer_2::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %65 = dbq.join inner %64, %17  on [@customer_2::@c_first_sales_date_sk] = [@d2_2::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %66 = dbq.join inner %65, %19  on [@customer_2::@c_first_shipto_date_sk] = [@d3_2::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %67 = dbq.join inner %66, %9  on [@store_sales_2::@ss_cdemo_sk] = [@cd1_2::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %68 = dbq.join inner %67, %11  on [@customer_2::@c_current_cdemo_sk] = [@cd2_2::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %69 = dbq.join inner %31, %68  on [@promotion_2::@p_promo_sk] = [@store_sales_2::@ss_promo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %70 = dbq.join inner %21, %69  on [@hd1_2::@hd_demo_sk] = [@store_sales_2::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %71 = dbq.join inner %23, %70  on [@hd2_2::@hd_demo_sk] = [@customer_2::@c_current_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %72 = dbq.join inner %71, %1  on [@store_sales_2::@ss_addr_sk] = [@ad1_2::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %73 = dbq.join inner %72, %3  on [@customer_2::@c_current_addr_sk] = [@ad2_2::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %74 = dbq.join inner %25, %73  on [@ib1_2::@ib_income_band_sk] = [@hd1_2::@hd_income_band_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %75 = dbq.join inner %27, %74  on [@ib2_2::@ib_income_band_sk] = [@hd2_2::@hd_income_band_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %76 = dbq.join inner %75, %29  on [@store_sales_2::@ss_item_sk] = [@item_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %77 = dbq.fence %76 computes : [@t39::@c0({type = INTEGER}),@t39::@c1({type = VARCHAR}),@t39::@c2({type = VARCHAR}),@t39::@c3({type = INTEGER}),@t39::@c4({type = BIGINT}),@t39::@c5({type = DECIMAL}),@t39::@c6({type = DECIMAL}),@t39::@c7({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: cs2 : VARCHAR
      duck.subqueryalias SubqueryAlias: cross_sales : VARCHAR
      duck.projection item.i_item_sk AS item_sk : INTEGER
      duck.projection store.s_store_name AS store_name : VARCHAR
      duck.projection store.s_zip AS store_zip : VARCHAR
      duck.projection d1.d_year AS syear : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt : BIGINT
      duck.projection sum(store_sales.ss_wholesale_cost) AS s1 : DECIMAL
      duck.projection sum(store_sales.ss_list_price) AS s2 : DECIMAL
      duck.projection sum(store_sales.ss_coupon_amt) AS s3 : DECIMAL
      duck.aggregate @item_2::@i_product_name : VARCHAR
      duck.aggregate @item_2::@i_item_sk : INTEGER
      duck.aggregate @store_2::@s_store_name : VARCHAR
      duck.aggregate @store_2::@s_zip : VARCHAR
      duck.aggregate @ad1_2::@ca_street_number : VARCHAR
      duck.aggregate @ad1_2::@ca_street_name : VARCHAR
      duck.aggregate @ad1_2::@ca_city : VARCHAR
      duck.aggregate @ad1_2::@ca_zip : VARCHAR
      duck.aggregate @ad2_2::@ca_street_number : VARCHAR
      duck.aggregate @ad2_2::@ca_street_name : VARCHAR
      duck.aggregate @ad2_2::@ca_city : VARCHAR
      duck.aggregate @ad2_2::@ca_zip : VARCHAR
      duck.aggregate @d1_2::@d_year : INTEGER
      duck.aggregate @d2_2::@d_year : INTEGER
      duck.aggregate @d3_2::@d_year : INTEGER
      duck.aggregate count(Int64(1)) : BIGINT
      duck.aggregate sum(@store_sales_2::@ss_wholesale_cost) : DECIMAL
      duck.aggregate sum(@store_sales_2::@ss_list_price) : DECIMAL
      duck.aggregate sum(@store_sales_2::@ss_coupon_amt) : DECIMAL
      duck.projection @store_sales_2::@ss_wholesale_cost : DECIMAL
      duck.projection @store_sales_2::@ss_list_price : DECIMAL
      duck.projection @store_sales_2::@ss_coupon_amt : DECIMAL
      duck.projection @d1_2::@d_year : INTEGER
      duck.projection @d2_2::@d_year : INTEGER
      duck.projection @d3_2::@d_year : INTEGER
      duck.projection @store_2::@s_store_name : VARCHAR
      duck.projection @store_2::@s_zip : VARCHAR
      duck.projection @ad1_2::@ca_street_number : VARCHAR
      duck.projection @ad1_2::@ca_street_name : VARCHAR
      duck.projection @ad1_2::@ca_city : VARCHAR
      duck.projection @ad1_2::@ca_zip : VARCHAR
      duck.projection @ad2_2::@ca_street_number : VARCHAR
      duck.projection @ad2_2::@ca_street_name : VARCHAR
      duck.projection @ad2_2::@ca_city : VARCHAR
      duck.projection @ad2_2::@ca_zip : VARCHAR
      duck.projection @item_2::@i_item_sk : INTEGER
      duck.projection @item_2::@i_product_name : VARCHAR
      duck.filter @cd2_2::@cd_marital_status != @cd1_2::@cd_marital_status : BOOLEAN
      tuples.return
    }
    %78 = dbq.join inner %57, %77  on [@t38::@c1,@t38::@c2,@t38::@c3] = [@t39::@c0,@t39::@c1,@t39::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %79 = dbq.aggregate %78 [] computes : [@out::@product_name({type = VARCHAR}),@out::@store_name({type = VARCHAR}),@out::@store_zip({type = VARCHAR}),@out::@b_street_number({type = VARCHAR}),@out::@b_street_name({type = VARCHAR}),@out::@b_city({type = VARCHAR}),@out::@b_zip({type = VARCHAR}),@out::@c_street_number({type = VARCHAR}),@out::@c_street_name({type = VARCHAR}),@out::@c_city({type = VARCHAR}),@out::@c_zip({type = VARCHAR}),@out::@syear({type = INTEGER}),@out::@cnt({type = BIGINT}),@out::@s11({type = DECIMAL}),@out::@s21({type = DECIMAL}),@out::@s31({type = DECIMAL}),@out::@s12({type = DECIMAL}),@out::@s22({type = DECIMAL}),@out::@s32({type = DECIMAL}),@out::@syear_20({type = INTEGER}),@out::@cnt_21({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t38::@c0 : VARCHAR
      duck.projection @t38::@c2 : VARCHAR
      duck.projection @t38::@c3 : VARCHAR
      duck.projection @t38::@c4 : VARCHAR
      duck.projection @t38::@c5 : VARCHAR
      duck.projection @t38::@c6 : VARCHAR
      duck.projection @t38::@c7 : VARCHAR
      duck.projection @t38::@c8 : VARCHAR
      duck.projection @t38::@c9 : VARCHAR
      duck.projection @t38::@c10 : VARCHAR
      duck.projection @t38::@c11 : VARCHAR
      duck.projection @t38::@c12 : INTEGER
      duck.projection @t38::@c13 : BIGINT
      duck.projection s11 : DECIMAL
      duck.projection s21 : DECIMAL
      duck.projection s31 : DECIMAL
      duck.projection s12 : DECIMAL
      duck.projection s22 : DECIMAL
      duck.projection s32 : DECIMAL
      duck.projection @t39::@c3 : INTEGER
      duck.projection @t39::@c4 : BIGINT
      duck.sort Sort: cs1.product_name ASC NULLS LAST, cs1.store_name ASC NULLS LAST, cs2.cnt ASC NULLS LAST, cs1.s1 ASC NULLS LAST, cs2.s1 ASC NULLS LAST : VARCHAR
      duck.projection @t38::@c0 : VARCHAR
      duck.projection @t38::@c2 : VARCHAR
      duck.projection @t38::@c3 : VARCHAR
      duck.projection @t38::@c4 : VARCHAR
      duck.projection @t38::@c5 : VARCHAR
      duck.projection @t38::@c6 : VARCHAR
      duck.projection @t38::@c7 : VARCHAR
      duck.projection @t38::@c8 : VARCHAR
      duck.projection @t38::@c9 : VARCHAR
      duck.projection @t38::@c10 : VARCHAR
      duck.projection @t38::@c11 : VARCHAR
      duck.projection @t38::@c12 : INTEGER
      duck.projection @t38::@c13 : BIGINT
      duck.projection @t38::@c14 AS s11 : DECIMAL
      duck.projection @t38::@c15 AS s21 : DECIMAL
      duck.projection @t38::@c16 AS s31 : DECIMAL
      duck.projection @t39::@c5 AS s12 : DECIMAL
      duck.projection @t39::@c6 AS s22 : DECIMAL
      duck.projection @t39::@c7 AS s32 : DECIMAL
      duck.projection @t39::@c3 : INTEGER
      duck.projection @t39::@c4 : BIGINT
      duck.projection @t38::@c14 : DECIMAL
      duck.projection @t39::@c5 : DECIMAL
      duck.filter @t39::@c4 <= @t38::@c13 : BOOLEAN
      tuples.return
    }
    dbq.result %79 [@out::@product_name,@out::@store_name,@out::@store_zip,@out::@b_street_number,@out::@b_street_name,@out::@b_city,@out::@b_zip,@out::@c_street_number,@out::@c_street_name,@out::@c_city,@out::@c_zip,@out::@syear,@out::@cnt,@out::@s11,@out::@s21,@out::@s31,@out::@s12,@out::@s22,@out::@s32,@out::@syear_20,@out::@cnt_21] => ["product_name", "store_name", "store_zip", "b_street_number", "b_street_name", "b_city", "b_zip", "c_street_number", "c_street_name", "c_city", "c_zip", "syear", "cnt", "s11", "s21", "s31", "s12", "s22", "s32", "syear_20", "cnt_21"] {result_id = 0 : i32, workers = 8}
    return
  }
}
