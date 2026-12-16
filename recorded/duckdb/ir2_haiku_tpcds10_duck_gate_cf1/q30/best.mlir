module {
  dbq.table @customer {columns = {c_birth_country = VARCHAR, c_birth_day = INTEGER, c_birth_month = INTEGER, c_birth_year = INTEGER, c_current_addr_sk = INTEGER, c_customer_id = VARCHAR, c_customer_sk = INTEGER, c_email_address = VARCHAR, c_first_name = VARCHAR, c_last_name = VARCHAR, c_last_review_date_sk = INTEGER, c_login = VARCHAR, c_preferred_cust_flag = VARCHAR, c_salutation = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @web_returns {columns = {wr_return_amt = DECIMAL(7,2), wr_returned_date_sk = INTEGER, wr_returning_addr_sk = INTEGER, wr_returning_customer_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL(7,2)}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = INTEGER}), wr_returning_addr_sk => @web_returns::@wr_returning_addr_sk({type = INTEGER}), wr_returning_customer_sk => @web_returns::@wr_returning_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %3 = dbq.scan  {rows = 4546.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_state => @customer_address_2::@ca_state({type = VARCHAR})}
    %4 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_birth_country => @customer::@c_birth_country({type = VARCHAR}), c_birth_day => @customer::@c_birth_day({type = INTEGER}), c_birth_month => @customer::@c_birth_month({type = INTEGER}), c_birth_year => @customer::@c_birth_year({type = INTEGER}), c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_id => @customer::@c_customer_id({type = VARCHAR}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_email_address => @customer::@c_email_address({type = VARCHAR}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR}), c_last_review_date_sk => @customer::@c_last_review_date_sk({type = INTEGER}), c_login => @customer::@c_login({type = VARCHAR}), c_preferred_cust_flag => @customer::@c_preferred_cust_flag({type = VARCHAR}), c_salutation => @customer::@c_salutation({type = VARCHAR})}
    %5 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %6 = dbq.fence %5, %2 computes : [@t4::@c0({type = INTEGER}),@t4::@c1({type = VARCHAR}),@t4::@c2({type = DECIMAL(38,2)}),@t5::@c0({type = INTEGER}),@t5::@c1({type = VARCHAR}),@t6::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ctr_customer_sk : INTEGER
      duck.projection ctr_state : VARCHAR
      duck.projection ctr_total_return : DECIMAL(38,2)
      duck.aggregate @web_returns::@wr_returning_customer_sk : INTEGER
      duck.aggregate @customer_address::@ca_state : VARCHAR
      duck.aggregate sum(@web_returns::@wr_return_amt) : DECIMAL(38,2)
      duck.filter (@web_returns::@wr_returned_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(2001 AS INTEGER)) : BOOLEAN
      duck.filter (@web_returns::@wr_returning_addr_sk = @customer_address::@ca_address_sk) : BOOLEAN
      tuples.return
    }
    %7 = dbq.fence %3, %4 computes : [@t13::@c0({type = VARCHAR}),@t13::@c1({type = VARCHAR}),@t13::@c2({type = VARCHAR}),@t13::@c3({type = VARCHAR}),@t13::@c4({type = VARCHAR}),@t13::@c5({type = INTEGER}),@t13::@c6({type = INTEGER}),@t13::@c7({type = INTEGER}),@t13::@c8({type = VARCHAR}),@t13::@c9({type = VARCHAR}),@t13::@c10({type = VARCHAR}),@t13::@c11({type = INTEGER}),@t13::@c12({type = DECIMAL(38,2)}),@t29::@c0({type = INTEGER}),@t29::@c1({type = VARCHAR}),@t29::@c2({type = DECIMAL(38,2)}),@t29::@c3({type = INTEGER}),@t29::@c4({type = VARCHAR}),@t29::@c5({type = INTEGER}),@t29::@c6({type = INTEGER}),@t29::@c7({type = VARCHAR}),@t29::@c8({type = VARCHAR}),@t29::@c9({type = VARCHAR}),@t29::@c10({type = VARCHAR}),@t29::@c11({type = VARCHAR}),@t29::@c12({type = INTEGER}),@t29::@c13({type = INTEGER}),@t29::@c14({type = INTEGER}),@t29::@c15({type = VARCHAR}),@t29::@c16({type = VARCHAR}),@t29::@c17({type = VARCHAR}),@t29::@c18({type = INTEGER}),@t10::@c0({type = INTEGER}),@t10::@c1({type = VARCHAR}),@t10::@c2({type = DECIMAL(38,2)}),@t36::@c0({type = INTEGER}),@t36::@c1({type = VARCHAR}),@t36::@c2({type = DECIMAL(38,2)}),@t36::@c3({type = INTEGER}),@t36::@c4({type = VARCHAR}),@t36::@c5({type = INTEGER}),@t36::@c6({type = INTEGER}),@t36::@c7({type = VARCHAR}),@t36::@c8({type = VARCHAR}),@t36::@c9({type = VARCHAR}),@t36::@c10({type = VARCHAR}),@t36::@c11({type = VARCHAR}),@t36::@c12({type = INTEGER}),@t36::@c13({type = INTEGER}),@t36::@c14({type = INTEGER}),@t36::@c15({type = VARCHAR}),@t36::@c16({type = VARCHAR}),@t36::@c17({type = VARCHAR}),@t36::@c18({type = INTEGER}),@t36::@c19({type = DOUBLE}),@t32::@c0({type = VARCHAR}),@t34::@c0({type = INTEGER}),@t34::@c1({type = VARCHAR}),@t34::@c2({type = DECIMAL(38,2)}),@t34::@c3({type = INTEGER}),@t34::@c4({type = VARCHAR}),@t34::@c5({type = INTEGER}),@t34::@c6({type = INTEGER}),@t34::@c7({type = VARCHAR}),@t34::@c8({type = VARCHAR}),@t34::@c9({type = VARCHAR}),@t34::@c10({type = VARCHAR}),@t34::@c11({type = VARCHAR}),@t34::@c12({type = INTEGER}),@t34::@c13({type = INTEGER}),@t34::@c14({type = INTEGER}),@t34::@c15({type = VARCHAR}),@t34::@c16({type = VARCHAR}),@t34::@c17({type = VARCHAR}),@t34::@c18({type = INTEGER}),@t35::@c0({type = INTEGER}),@t35::@c1({type = VARCHAR}),@t35::@c2({type = DECIMAL(38,2)}),@t35::@c3({type = INTEGER}),@t35::@c4({type = VARCHAR}),@t35::@c5({type = INTEGER}),@t35::@c6({type = INTEGER}),@t35::@c7({type = VARCHAR}),@t35::@c8({type = VARCHAR}),@t35::@c9({type = VARCHAR}),@t35::@c10({type = VARCHAR}),@t35::@c11({type = VARCHAR}),@t35::@c12({type = INTEGER}),@t35::@c13({type = INTEGER}),@t35::@c14({type = INTEGER}),@t35::@c15({type = VARCHAR}),@t35::@c16({type = VARCHAR}),@t35::@c17({type = VARCHAR}),@t35::@c18({type = INTEGER}),@t35::@c19({type = DOUBLE}),@t31::@c0({type = INTEGER}),@t31::@c1({type = VARCHAR}),@t31::@c2({type = DECIMAL(38,2)}),@t31::@c3({type = INTEGER}),@t31::@c4({type = VARCHAR}),@t31::@c5({type = INTEGER}),@t31::@c6({type = INTEGER}),@t31::@c7({type = VARCHAR}),@t31::@c8({type = VARCHAR}),@t31::@c9({type = VARCHAR}),@t31::@c10({type = VARCHAR}),@t31::@c11({type = VARCHAR}),@t31::@c12({type = INTEGER}),@t31::@c13({type = INTEGER}),@t31::@c14({type = INTEGER}),@t31::@c15({type = VARCHAR}),@t31::@c16({type = VARCHAR}),@t31::@c17({type = VARCHAR}),@t31::@c18({type = INTEGER}),@t20::@c0({type = DOUBLE}),@t20::@c1({type = VARCHAR}),@t21::@c0({type = VARCHAR}),@t22::@c0({type = DOUBLE}),@t19::@c0({type = INTEGER}),@t19::@c1({type = VARCHAR}),@t19::@c2({type = DECIMAL(38,2)}),@t26::@c0({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_customer_id : VARCHAR
      duck.projection c_salutation : VARCHAR
      duck.projection c_first_name : VARCHAR
      duck.projection c_last_name : VARCHAR
      duck.projection c_preferred_cust_flag : VARCHAR
      duck.projection c_birth_day : INTEGER
      duck.projection c_birth_month : INTEGER
      duck.projection c_birth_year : INTEGER
      duck.projection c_birth_country : VARCHAR
      duck.projection c_login : VARCHAR
      duck.projection c_email_address : VARCHAR
      duck.projection c_last_review_date_sk : INTEGER
      duck.projection ctr_total_return : DECIMAL(38,2)
      duck.filter (CAST(ctr_total_return AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.projection #[10.0] : INTEGER
      duck.projection #[10.1] : VARCHAR
      duck.projection #[10.2] : DECIMAL(38,2)
      duck.projection @customer_address_2::@ca_address_sk : INTEGER
      duck.projection @customer_address_2::@ca_state : VARCHAR
      duck.projection @customer::@c_current_addr_sk : INTEGER
      duck.projection @customer::@c_customer_sk : INTEGER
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
      duck.filter (@customer_address_2::@ca_address_sk = @customer::@c_current_addr_sk) : BOOLEAN
      duck.filter (@customer_address_2::@ca_state = CAST('GA' AS VARCHAR)) : BOOLEAN
      duck.filter (ctr_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.projection #[35.0] : INTEGER
      duck.projection #[35.1] : VARCHAR
      duck.projection #[35.2] : DECIMAL(38,2)
      duck.projection #[35.3] : INTEGER
      duck.projection #[35.4] : VARCHAR
      duck.projection #[35.5] : INTEGER
      duck.projection #[35.6] : INTEGER
      duck.projection #[35.7] : VARCHAR
      duck.projection #[35.8] : VARCHAR
      duck.projection #[35.9] : VARCHAR
      duck.projection #[35.10] : VARCHAR
      duck.projection #[35.11] : VARCHAR
      duck.projection #[35.12] : INTEGER
      duck.projection #[35.13] : INTEGER
      duck.projection #[35.14] : INTEGER
      duck.projection #[35.15] : VARCHAR
      duck.projection #[35.16] : VARCHAR
      duck.projection #[35.17] : VARCHAR
      duck.projection #[35.18] : INTEGER
      duck.projection #[35.19] : DOUBLE
      duck.aggregate #[10.1] : VARCHAR
      duck.projection #[31.0] : INTEGER
      duck.projection #[31.1] : VARCHAR
      duck.projection #[31.2] : DECIMAL(38,2)
      duck.projection #[31.3] : INTEGER
      duck.projection #[31.4] : VARCHAR
      duck.projection #[31.5] : INTEGER
      duck.projection #[31.6] : INTEGER
      duck.projection #[31.7] : VARCHAR
      duck.projection #[31.8] : VARCHAR
      duck.projection #[31.9] : VARCHAR
      duck.projection #[31.10] : VARCHAR
      duck.projection #[31.11] : VARCHAR
      duck.projection #[31.12] : INTEGER
      duck.projection #[31.13] : INTEGER
      duck.projection #[31.14] : INTEGER
      duck.projection #[31.15] : VARCHAR
      duck.projection #[31.16] : VARCHAR
      duck.projection #[31.17] : VARCHAR
      duck.projection #[31.18] : INTEGER
      duck.projection #[20.0] : DOUBLE
      duck.comparison_join inner (ctr_state IS NOT DISTINCT FROM ctr_state) : BOOLEAN
      duck.projection (avg(ctr_total_return) * CAST(1.2 AS DOUBLE)) : DOUBLE
      duck.projection ctr_state : VARCHAR
      duck.aggregate ctr_state : VARCHAR
      duck.aggregate avg(ctr_total_return) : DOUBLE
      duck.comparison_join semi (ctr_state = ctr_state) : BOOLEAN
      tuples.return
    }
    %8 = dbq.fence %6, %7 computes : [@out::@ctr_customer_sk({type = INTEGER}),@out::@ctr_state({type = VARCHAR}),@out::@ctr_total_return({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %8 [@out::@ctr_customer_sk,@out::@ctr_state,@out::@ctr_total_return] => ["ctr_customer_sk", "ctr_state", "ctr_total_return"] {result_id = 0 : i32, workers = 8}
    return
  }
}
