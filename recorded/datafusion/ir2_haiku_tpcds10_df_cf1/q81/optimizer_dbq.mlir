module {
  dbq.table @catalog_returns {columns = {cr_return_amt_inc_tax = DECIMAL, cr_returned_date_sk = INTEGER, cr_returning_addr_sk = INTEGER, cr_returning_customer_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_id = VARCHAR, c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR, c_salutation = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR, ca_country = VARCHAR, ca_county = VARCHAR, ca_gmt_offset = DECIMAL, ca_location_type = VARCHAR, ca_state = VARCHAR, ca_street_name = VARCHAR, ca_street_number = VARCHAR, ca_street_type = VARCHAR, ca_suite_number = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_return_amt_inc_tax => @catalog_returns::@cr_return_amt_inc_tax({type = DECIMAL}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER}), cr_returning_addr_sk => @catalog_returns::@cr_returning_addr_sk({type = INTEGER}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_return_amt_inc_tax => @catalog_returns_2::@cr_return_amt_inc_tax({type = DECIMAL}), cr_returned_date_sk => @catalog_returns_2::@cr_returned_date_sk({type = INTEGER}), cr_returning_addr_sk => @catalog_returns_2::@cr_returning_addr_sk({type = INTEGER}), cr_returning_customer_sk => @catalog_returns_2::@cr_returning_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_id => @customer::@c_customer_id({type = VARCHAR}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR}), c_salutation => @customer::@c_salutation({type = VARCHAR})}
    %3 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["ca_state = Utf8('CO')"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_city => @customer_address_2::@ca_city({type = VARCHAR}), ca_country => @customer_address_2::@ca_country({type = VARCHAR}), ca_county => @customer_address_2::@ca_county({type = VARCHAR}), ca_gmt_offset => @customer_address_2::@ca_gmt_offset({type = DECIMAL}), ca_location_type => @customer_address_2::@ca_location_type({type = VARCHAR}), ca_state => @customer_address_2::@ca_state({type = VARCHAR}), ca_street_name => @customer_address_2::@ca_street_name({type = VARCHAR}), ca_street_number => @customer_address_2::@ca_street_number({type = VARCHAR}), ca_street_type => @customer_address_2::@ca_street_type({type = VARCHAR}), ca_suite_number => @customer_address_2::@ca_suite_number({type = VARCHAR}), ca_zip => @customer_address_2::@ca_zip({type = VARCHAR})}
    %5 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_3::@ca_address_sk({type = INTEGER}), ca_state => @customer_address_3::@ca_state({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["d_year = Int32(1999)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["d_year = Int32(1999)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %8 = dbq.join inner %6, %0  on [@date_dim::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 249319.0 : f64}
    %9 = dbq.join inner %8, %3  on [@catalog_returns::@cr_returning_addr_sk] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 249319.0 : f64}
    %10 = dbq.fence %9 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = VARCHAR}),@t9::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ctr1 : VARCHAR
      duck.subqueryalias SubqueryAlias: customer_total_return : VARCHAR
      duck.projection catalog_returns.cr_returning_customer_sk AS ctr_customer_sk : INTEGER
      duck.projection customer_address.ca_state AS ctr_state : VARCHAR
      duck.projection sum(catalog_returns.cr_return_amt_inc_tax) AS ctr_total_return : DECIMAL
      duck.aggregate @catalog_returns::@cr_returning_customer_sk : INTEGER
      duck.aggregate @customer_address::@ca_state : VARCHAR
      duck.aggregate sum(@catalog_returns::@cr_return_amt_inc_tax) : DECIMAL
      duck.projection @catalog_returns::@cr_returning_customer_sk : INTEGER
      duck.projection @catalog_returns::@cr_return_amt_inc_tax : DECIMAL
      duck.projection @customer_address::@ca_state : VARCHAR
      tuples.return
    } attributes {rows = 249319.0 : f64}
    %11 = dbq.join inner %10, %2  on [@t9::@c0] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %12 = dbq.join inner %11, %4  on [@customer::@c_current_addr_sk] = [@customer_address_2::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %13 = dbq.fence %12 computes : [@t8::@c0({type = VARCHAR}),@t8::@c1({type = DECIMAL}),@t8::@c2({type = VARCHAR}),@t8::@c3({type = VARCHAR}),@t8::@c4({type = VARCHAR}),@t8::@c5({type = VARCHAR}),@t8::@c6({type = VARCHAR}),@t8::@c7({type = VARCHAR}),@t8::@c8({type = VARCHAR}),@t8::@c9({type = VARCHAR}),@t8::@c10({type = VARCHAR}),@t8::@c11({type = DECIMAL}),@t8::@c12({type = VARCHAR}),@t8::@c13({type = VARCHAR}),@t8::@c14({type = VARCHAR}),@t8::@c15({type = VARCHAR}),@t8::@c16({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t9::@c1 : VARCHAR
      duck.projection @t9::@c2 : DECIMAL
      duck.projection @customer_address_2::@ca_street_number : VARCHAR
      duck.projection @customer_address_2::@ca_street_name : VARCHAR
      duck.projection @customer_address_2::@ca_street_type : VARCHAR
      duck.projection @customer_address_2::@ca_suite_number : VARCHAR
      duck.projection @customer_address_2::@ca_city : VARCHAR
      duck.projection @customer_address_2::@ca_county : VARCHAR
      duck.projection @customer_address_2::@ca_state : VARCHAR
      duck.projection @customer_address_2::@ca_zip : VARCHAR
      duck.projection @customer_address_2::@ca_country : VARCHAR
      duck.projection @customer_address_2::@ca_gmt_offset : DECIMAL
      duck.projection @customer_address_2::@ca_location_type : VARCHAR
      duck.projection @customer::@c_customer_id : VARCHAR
      duck.projection @customer::@c_salutation : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @customer::@c_last_name : VARCHAR
      tuples.return
    }
    %14 = dbq.join inner %7, %1  on [@date_dim_2::@d_date_sk] = [@catalog_returns_2::@cr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 249319.0 : f64}
    %15 = dbq.join inner %14, %5  on [@catalog_returns_2::@cr_returning_addr_sk] = [@customer_address_3::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 249319.0 : f64}
    %16 = dbq.fence %15 computes : [@t10::@c0({type = DECIMAL}),@t10::@c1({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection CAST(CAST(avg(ctr2.ctr_total_return) AS Float64) * Float64(1.2) AS Decimal128(30, 15)) : DECIMAL
      duck.projection ctr2.ctr_state : VARCHAR
      duck.aggregate ctr2.ctr_state : VARCHAR
      duck.aggregate avg(ctr2.ctr_total_return) : DECIMAL
      duck.subqueryalias SubqueryAlias: ctr2 : VARCHAR
      duck.subqueryalias SubqueryAlias: customer_total_return : VARCHAR
      duck.projection customer_address.ca_state AS ctr_state : VARCHAR
      duck.projection sum(catalog_returns.cr_return_amt_inc_tax) AS ctr_total_return : DECIMAL
      duck.aggregate @catalog_returns_2::@cr_returning_customer_sk : INTEGER
      duck.aggregate @customer_address_3::@ca_state : VARCHAR
      duck.aggregate sum(@catalog_returns_2::@cr_return_amt_inc_tax) : DECIMAL
      duck.projection @catalog_returns_2::@cr_returning_customer_sk : INTEGER
      duck.projection @catalog_returns_2::@cr_return_amt_inc_tax : DECIMAL
      duck.projection @customer_address_3::@ca_state : VARCHAR
      tuples.return
    }
    %17 = dbq.fence %13, %16 computes : [@out::@c_customer_id({type = VARCHAR}),@out::@c_salutation({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@c_last_name({type = VARCHAR}),@out::@ca_street_number({type = VARCHAR}),@out::@ca_street_name({type = VARCHAR}),@out::@ca_street_type({type = VARCHAR}),@out::@ca_suite_number({type = VARCHAR}),@out::@ca_city({type = VARCHAR}),@out::@ca_county({type = VARCHAR}),@out::@ca_state({type = VARCHAR}),@out::@ca_zip({type = VARCHAR}),@out::@ca_country({type = VARCHAR}),@out::@ca_gmt_offset({type = DECIMAL}),@out::@ca_location_type({type = VARCHAR}),@out::@ctr_total_return({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: customer.c_customer_id ASC NULLS LAST, customer.c_salutation ASC NULLS LAST, customer.c_first_name ASC NULLS LAST, customer.c_last_name ASC NULLS LAST, customer_address.ca_street_number ASC NULLS LAST, customer_address.ca_street_name ASC NULLS LAST, customer_address.ca_street_type ASC NULLS LAST, customer_address.ca_suite_number ASC NULLS LAST, customer_address.ca_city ASC NULLS LAST, customer_address.ca_county ASC NULLS LAST, customer_address.ca_state ASC NULLS LAST, customer_address.ca_zip ASC NULLS LAST, customer_address.ca_country ASC NULLS LAST, customer_address.ca_gmt_offset ASC NULLS LAST, customer_address.ca_location_type ASC NULLS LAST, ctr1.ctr_total_return ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t8::@c13 : VARCHAR
      duck.projection @t8::@c14 : VARCHAR
      duck.projection @t8::@c15 : VARCHAR
      duck.projection @t8::@c16 : VARCHAR
      duck.projection @t8::@c2 : VARCHAR
      duck.projection @t8::@c3 : VARCHAR
      duck.projection @t8::@c4 : VARCHAR
      duck.projection @t8::@c5 : VARCHAR
      duck.projection @t8::@c6 : VARCHAR
      duck.projection @t8::@c7 : VARCHAR
      duck.projection @t8::@c8 : VARCHAR
      duck.projection @t8::@c9 : VARCHAR
      duck.projection @t8::@c10 : VARCHAR
      duck.projection @t8::@c11 : DECIMAL
      duck.projection @t8::@c12 : VARCHAR
      duck.projection @t8::@c1 : DECIMAL
      duck.join inner Inner Join: ctr1.ctr_state = __scalar_sq_1.ctr_state Filter: CAST(ctr1.ctr_total_return AS Decimal128(30, 15)) > __scalar_sq_1.avg(ctr2.ctr_total_return) * Float64(1.2) : VARCHAR
      tuples.return
    }
    dbq.result %17 [@out::@c_customer_id,@out::@c_salutation,@out::@c_first_name,@out::@c_last_name,@out::@ca_street_number,@out::@ca_street_name,@out::@ca_street_type,@out::@ca_suite_number,@out::@ca_city,@out::@ca_county,@out::@ca_state,@out::@ca_zip,@out::@ca_country,@out::@ca_gmt_offset,@out::@ca_location_type,@out::@ctr_total_return] => ["c_customer_id", "c_salutation", "c_first_name", "c_last_name", "ca_street_number", "ca_street_name", "ca_street_type", "ca_suite_number", "ca_city", "ca_county", "ca_state", "ca_zip", "ca_country", "ca_gmt_offset", "ca_location_type", "ctr_total_return"] {result_id = 0 : i32, workers = 8}
    return
  }
}
