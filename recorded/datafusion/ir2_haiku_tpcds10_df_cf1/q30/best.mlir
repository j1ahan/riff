module {
  dbq.table @customer {columns = {c_birth_country = VARCHAR, c_birth_day = INTEGER, c_birth_month = INTEGER, c_birth_year = INTEGER, c_current_addr_sk = INTEGER, c_customer_id = VARCHAR, c_customer_sk = INTEGER, c_email_address = VARCHAR, c_first_name = VARCHAR, c_last_name = VARCHAR, c_last_review_date_sk = INTEGER, c_login = VARCHAR, c_preferred_cust_flag = VARCHAR, c_salutation = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @web_returns {columns = {wr_return_amt = DECIMAL, wr_returned_date_sk = INTEGER, wr_returning_addr_sk = INTEGER, wr_returning_customer_sk = INTEGER}}
  func.func @main() {
    %2 = dbq.scan  {pushdown = ["ca_state = Utf8('GA')"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_state => @customer_address_2::@ca_state({type = VARCHAR})}
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_birth_country => @customer::@c_birth_country({type = VARCHAR}), c_birth_day => @customer::@c_birth_day({type = INTEGER}), c_birth_month => @customer::@c_birth_month({type = INTEGER}), c_birth_year => @customer::@c_birth_year({type = INTEGER}), c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_id => @customer::@c_customer_id({type = VARCHAR}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_email_address => @customer::@c_email_address({type = VARCHAR}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR}), c_last_review_date_sk => @customer::@c_last_review_date_sk({type = INTEGER}), c_login => @customer::@c_login({type = VARCHAR}), c_preferred_cust_flag => @customer::@c_preferred_cust_flag({type = VARCHAR}), c_salutation => @customer::@c_salutation({type = VARCHAR})}
    %18 = dbq.join inner %2, %0  on [@customer_address_2::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {pushdown = ["d_year = Int32(2001)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %6 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = INTEGER}), wr_returning_addr_sk => @web_returns::@wr_returning_addr_sk({type = INTEGER}), wr_returning_customer_sk => @web_returns::@wr_returning_customer_sk({type = INTEGER})}
    %8 = dbq.join inner %4, %6  on [@date_dim::@d_date_sk] = [@web_returns::@wr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 120642.0 : f64}
    %1 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %9 = dbq.join inner %8, %1  on [@web_returns::@wr_returning_addr_sk] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 120642.0 : f64}
    %10 = dbq.fence %9 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = VARCHAR}),@t9::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ctr1 : VARCHAR
      duck.subqueryalias SubqueryAlias: customer_total_return : VARCHAR
      duck.projection web_returns.wr_returning_customer_sk AS ctr_customer_sk : INTEGER
      duck.projection customer_address.ca_state AS ctr_state : VARCHAR
      duck.projection sum(web_returns.wr_return_amt) AS ctr_total_return : DECIMAL
      duck.aggregate @web_returns::@wr_returning_customer_sk : INTEGER
      duck.aggregate @customer_address::@ca_state : VARCHAR
      duck.aggregate sum(@web_returns::@wr_return_amt) : DECIMAL
      duck.projection @web_returns::@wr_returning_customer_sk : INTEGER
      duck.projection @web_returns::@wr_return_amt : DECIMAL
      duck.projection @customer_address::@ca_state : VARCHAR
      tuples.return
    } attributes {rows = 120642.0 : f64}
    %19 = dbq.join inner %18, %10  on [@customer::@c_customer_sk] = [@t9::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %13 = dbq.fence %19 computes : [@t8::@c0({type = VARCHAR}),@t8::@c1({type = DECIMAL}),@t8::@c2({type = VARCHAR}),@t8::@c3({type = VARCHAR}),@t8::@c4({type = VARCHAR}),@t8::@c5({type = VARCHAR}),@t8::@c6({type = VARCHAR}),@t8::@c7({type = INTEGER}),@t8::@c8({type = INTEGER}),@t8::@c9({type = INTEGER}),@t8::@c10({type = VARCHAR}),@t8::@c11({type = VARCHAR}),@t8::@c12({type = VARCHAR}),@t8::@c13({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t9::@c1 : VARCHAR
      duck.projection @t9::@c2 : DECIMAL
      duck.projection @customer::@c_customer_id : VARCHAR
      duck.projection @customer::@c_salutation : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_preferred_cust_flag : VARCHAR
      duck.projection @customer::@c_birth_day : INTEGER
      duck.projection @customer::@c_birth_month : INTEGER
      duck.projection @customer::@c_birth_year : INTEGER
      duck.projection @customer::@c_birth_country : VARCHAR
      duck.projection @customer::@c_login : VARCHAR
      duck.projection @customer::@c_email_address : VARCHAR
      duck.projection @customer::@c_last_review_date_sk : INTEGER
      tuples.return
    }
    %5 = dbq.scan  {pushdown = ["d_year = Int32(2001)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_return_amt => @web_returns_2::@wr_return_amt({type = DECIMAL}), wr_returned_date_sk => @web_returns_2::@wr_returned_date_sk({type = INTEGER}), wr_returning_addr_sk => @web_returns_2::@wr_returning_addr_sk({type = INTEGER}), wr_returning_customer_sk => @web_returns_2::@wr_returning_customer_sk({type = INTEGER})}
    %14 = dbq.join inner %5, %7  on [@date_dim_2::@d_date_sk] = [@web_returns_2::@wr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 120642.0 : f64}
    %3 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_3::@ca_address_sk({type = INTEGER}), ca_state => @customer_address_3::@ca_state({type = VARCHAR})}
    %15 = dbq.join inner %14, %3  on [@web_returns_2::@wr_returning_addr_sk] = [@customer_address_3::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 120642.0 : f64}
    %16 = dbq.fence %15 computes : [@t10::@c0({type = DECIMAL}),@t10::@c1({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection CAST(CAST(avg(ctr2.ctr_total_return) AS Float64) * Float64(1.2) AS Decimal128(30, 15)) : DECIMAL
      duck.projection ctr2.ctr_state : VARCHAR
      duck.aggregate ctr2.ctr_state : VARCHAR
      duck.aggregate avg(ctr2.ctr_total_return) : DECIMAL
      duck.subqueryalias SubqueryAlias: ctr2 : VARCHAR
      duck.subqueryalias SubqueryAlias: customer_total_return : VARCHAR
      duck.projection customer_address.ca_state AS ctr_state : VARCHAR
      duck.projection sum(web_returns.wr_return_amt) AS ctr_total_return : DECIMAL
      duck.aggregate @web_returns_2::@wr_returning_customer_sk : INTEGER
      duck.aggregate @customer_address_3::@ca_state : VARCHAR
      duck.aggregate sum(@web_returns_2::@wr_return_amt) : DECIMAL
      duck.projection @web_returns_2::@wr_returning_customer_sk : INTEGER
      duck.projection @web_returns_2::@wr_return_amt : DECIMAL
      duck.projection @customer_address_3::@ca_state : VARCHAR
      tuples.return
    }
    %17 = dbq.fence %13, %16 computes : [@out::@c_customer_id({type = VARCHAR}),@out::@c_salutation({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@c_last_name({type = VARCHAR}),@out::@c_preferred_cust_flag({type = VARCHAR}),@out::@c_birth_day({type = INTEGER}),@out::@c_birth_month({type = INTEGER}),@out::@c_birth_year({type = INTEGER}),@out::@c_birth_country({type = VARCHAR}),@out::@c_login({type = VARCHAR}),@out::@c_email_address({type = VARCHAR}),@out::@c_last_review_date_sk({type = INTEGER}),@out::@ctr_total_return({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: customer.c_customer_id ASC NULLS LAST, customer.c_salutation ASC NULLS LAST, customer.c_first_name ASC NULLS LAST, customer.c_last_name ASC NULLS LAST, customer.c_preferred_cust_flag ASC NULLS LAST, customer.c_birth_day ASC NULLS LAST, customer.c_birth_month ASC NULLS LAST, customer.c_birth_year ASC NULLS LAST, customer.c_birth_country ASC NULLS LAST, customer.c_login ASC NULLS LAST, customer.c_email_address ASC NULLS LAST, customer.c_last_review_date_sk ASC NULLS LAST, ctr1.ctr_total_return ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t8::@c2 : VARCHAR
      duck.projection @t8::@c3 : VARCHAR
      duck.projection @t8::@c4 : VARCHAR
      duck.projection @t8::@c5 : VARCHAR
      duck.projection @t8::@c6 : VARCHAR
      duck.projection @t8::@c7 : INTEGER
      duck.projection @t8::@c8 : INTEGER
      duck.projection @t8::@c9 : INTEGER
      duck.projection @t8::@c10 : VARCHAR
      duck.projection @t8::@c11 : VARCHAR
      duck.projection @t8::@c12 : VARCHAR
      duck.projection @t8::@c13 : INTEGER
      duck.projection @t8::@c1 : DECIMAL
      duck.join inner Inner Join: ctr1.ctr_state = __scalar_sq_1.ctr_state Filter: CAST(ctr1.ctr_total_return AS Decimal128(30, 15)) > __scalar_sq_1.avg(ctr2.ctr_total_return) * Float64(1.2) : VARCHAR
      tuples.return
    }
    dbq.result %17 [@out::@c_customer_id,@out::@c_salutation,@out::@c_first_name,@out::@c_last_name,@out::@c_preferred_cust_flag,@out::@c_birth_day,@out::@c_birth_month,@out::@c_birth_year,@out::@c_birth_country,@out::@c_login,@out::@c_email_address,@out::@c_last_review_date_sk,@out::@ctr_total_return] => ["c_customer_id", "c_salutation", "c_first_name", "c_last_name", "c_preferred_cust_flag", "c_birth_day", "c_birth_month", "c_birth_year", "c_birth_country", "c_login", "c_email_address", "c_last_review_date_sk", "ctr_total_return"] {result_id = 0 : i32, workers = 8}
    return
  }
}
