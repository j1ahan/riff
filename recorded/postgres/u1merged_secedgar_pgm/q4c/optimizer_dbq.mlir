module {
  dbq.table @num {columns = {adsh = VARCHAR, tag = VARCHAR, uom = VARCHAR, value = DECIMAL, version = VARCHAR}}
  dbq.table @pre {columns = {adsh = VARCHAR, stmt = VARCHAR, tag = VARCHAR, version = VARCHAR}}
  dbq.table @sub {columns = {adsh = VARCHAR, cik = INTEGER, sic = INTEGER}}
  dbq.table @tag {columns = {abstract = INTEGER, tag = VARCHAR, tlabel = VARCHAR, version = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom = 'shares'"], rows = 3060248.0 : f64, table_identifier = "num", total_rows = 39402336.0 : f64, pg_access = "seq"} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL}), version => @n::@version({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["stmt = 'EQ'"], rows = 1229045.0 : f64, table_identifier = "pre", total_rows = 9601917.0 : f64, pg_access = "index", pg_index = "pre_pkey", pg_indexes = "pre_pkey on (adsh report line)"} strategy = full columns: {adsh => @p::@adsh({type = VARCHAR}), stmt => @p::@stmt({type = VARCHAR}), tag => @p::@tag({type = VARCHAR}), version => @p::@version({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(sic >= 6000) AND (sic <= 6999)"], rows = 21162.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64, pg_access = "seq", pg_indexes = "sub_pkey on (adsh)"} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), cik => @s::@cik({type = INTEGER}), sic => @s::@sic({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["abstract = 0"], rows = 1070837.0 : f64, table_identifier = "tag", total_rows = 1070837.0 : f64, pg_access = "seq", pg_indexes = "tag_pkey on (tag version)"} strategy = full columns: {abstract => @t::@abstract({type = INTEGER}), tag => @t::@tag({type = VARCHAR}), tlabel => @t::@tlabel({type = VARCHAR}), version => @t::@version({type = VARCHAR})}
    %4 = dbq.join inner %2, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 751854.0 : f64, pg_method = "hash"}
    %5 = dbq.join inner %3, %4  on [@t::@tag,@t::@version] = [@n::@tag,@n::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 35831.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %1, %5  on [@p::@adsh,@p::@tag,@p::@version] = [@n::@adsh,@n::@tag,@n::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 540.0 : f64, pg_method = "nested_loop"}
    %7 = dbq.aggregate %6 [] computes : [@out::@sic({type = INTEGER}),@out::@tlabel({type = VARCHAR}),@out::@stmt({type = VARCHAR}),@out::@num_companies({type = BIGINT}),@out::@total_value({type = DECIMAL}),@out::@avg_value({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @s::@sic : INTEGER
      duck.aggregate @t::@tlabel : VARCHAR
      duck.aggregate @p::@stmt : VARCHAR
      duck.aggregate count(DISTINCT @s::@cik) : BIGINT
      duck.aggregate sum@n::@value : DECIMAL
      duck.aggregate avg@n::@value : DECIMAL
      duck.having count(DISTINCT @s::@cik) >= 2 : BOOLEAN
      tuples.return
    }
    dbq.result %7 [@out::@sic,@out::@tlabel,@out::@stmt,@out::@num_companies,@out::@total_value,@out::@avg_value] => ["sic", "tlabel", "stmt", "num_companies", "total_value", "avg_value"] {result_id = 0 : i32, workers = 2}
    return
  }
}
