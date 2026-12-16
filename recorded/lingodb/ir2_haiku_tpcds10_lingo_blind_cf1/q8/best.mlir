module {
  dbq.table @customer {columns = {c_current_addr_sk = i32}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_zip = !db.nullable<!db.char<10>>}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @store {columns = {s_store_name = !db.nullable<!db.string>, s_store_sk = i32, s_zip = !db.nullable<!db.char<10>>}}
  dbq.table @store_sales {columns = {ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_store_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null"], rows = 27254062.772460938 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_qoy not null", "d_qoy == 2", "d_qoy not null", "d_year not null", "d_year == 1998", "d_year not null", "d_qoy not null", "d_year not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200000200030001000000000000000300040002000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32}), s_zip => @store::@s_zip({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26615.295676231384 : f64}
    %4 = dbq.scan  {rows = 2.500000e+05 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_zip => @customer_address::@ca_zip({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %20 = db.constant("15475") : !db.string
      %21 = db.constant("75660") : !db.string
      %22 = db.constant("18569") : !db.string
      %23 = db.constant("97462") : !db.string
      %24 = db.constant("21343") : !db.string
      %25 = db.constant("16791") : !db.string
      %26 = db.constant("18884") : !db.string
      %27 = db.constant("58032") : !db.string
      %28 = db.constant("28239") : !db.string
      %29 = db.constant("27116") : !db.string
      %30 = db.constant("88217") : !db.string
      %31 = db.constant("32919") : !db.string
      %32 = db.constant("95694") : !db.string
      %33 = db.constant("48017") : !db.string
      %34 = db.constant("68730") : !db.string
      %35 = db.constant("56600") : !db.string
      %36 = db.constant("22815") : !db.string
      %37 = db.constant("99132") : !db.string
      %38 = db.constant("61997") : !db.string
      %39 = db.constant("84919") : !db.string
      %40 = db.constant("32961") : !db.string
      %41 = db.constant("23065") : !db.string
      %42 = db.constant("48333") : !db.string
      %43 = db.constant("96435") : !db.string
      %44 = db.constant("61860") : !db.string
      %45 = db.constant("27385") : !db.string
      %46 = db.constant("83833") : !db.string
      %47 = db.constant("33562") : !db.string
      %48 = db.constant("69952") : !db.string
      %49 = db.constant("58117") : !db.string
      %50 = db.constant("29450") : !db.string
      %51 = db.constant("59004") : !db.string
      %52 = db.constant("30415") : !db.string
      %53 = db.constant("71997") : !db.string
      %54 = db.constant("61794") : !db.string
      %55 = db.constant("61527") : !db.string
      %56 = db.constant("11340") : !db.string
      %57 = db.constant("40146") : !db.string
      %58 = db.constant("81335") : !db.string
      %59 = db.constant("52868") : !db.string
      %60 = db.constant("26689") : !db.string
      %61 = db.constant("68908") : !db.string
      %62 = db.constant("39500") : !db.string
      %63 = db.constant("16364") : !db.string
      %64 = db.constant("35390") : !db.string
      %65 = db.constant("41162") : !db.string
      %66 = db.constant("70041") : !db.string
      %67 = db.constant("90229") : !db.string
      %68 = db.constant("21204") : !db.string
      %69 = db.constant("45484") : !db.string
      %70 = db.constant("60083") : !db.string
      %71 = db.constant("85761") : !db.string
      %72 = db.constant("18218") : !db.string
      %73 = db.constant("58062") : !db.string
      %74 = db.constant("31830") : !db.string
      %75 = db.constant("50788") : !db.string
      %76 = db.constant("62361") : !db.string
      %77 = db.constant("86057") : !db.string
      %78 = db.constant("55349") : !db.string
      %79 = db.constant("43639") : !db.string
      %80 = db.constant("75752") : !db.string
      %81 = db.constant("55233") : !db.string
      %82 = db.constant("39459") : !db.string
      %83 = db.constant("56224") : !db.string
      %84 = db.constant("63180") : !db.string
      %85 = db.constant("28810") : !db.string
      %86 = db.constant("17819") : !db.string
      %87 = db.constant("60624") : !db.string
      %88 = db.constant("91894") : !db.string
      %89 = db.constant("49230") : !db.string
      %90 = db.constant("81084") : !db.string
      %91 = db.constant("15751") : !db.string
      %92 = db.constant("34473") : !db.string
      %93 = db.constant("83086") : !db.string
      %94 = db.constant("74686") : !db.string
      %95 = db.constant("37914") : !db.string
      %96 = db.constant("29752") : !db.string
      %97 = db.constant("15782") : !db.string
      %98 = db.constant("59494") : !db.string
      %99 = db.constant("73021") : !db.string
      %100 = db.constant("14242") : !db.string
      %101 = db.constant("35076") : !db.string
      %102 = db.constant("70070") : !db.string
      %103 = db.constant("49101") : !db.string
      %104 = db.constant("69998") : !db.string
      %105 = db.constant("14155") : !db.string
      %106 = db.constant("66943") : !db.string
      %107 = db.constant("41331") : !db.string
      %108 = db.constant("39214") : !db.string
      %109 = db.constant("51933") : !db.string
      %110 = db.constant("13123") : !db.string
      %111 = db.constant("32669") : !db.string
      %112 = db.constant("27156") : !db.string
      %113 = db.constant("86709") : !db.string
      %114 = db.constant("25115") : !db.string
      %115 = db.constant("22911") : !db.string
      %116 = db.constant("19753") : !db.string
      %117 = db.constant("58218") : !db.string
      %118 = db.constant("11489") : !db.string
      %119 = db.constant("83583") : !db.string
      %120 = db.constant("45533") : !db.string
      %121 = db.constant("13443") : !db.string
      %122 = db.constant("60560") : !db.string
      %123 = db.constant("13261") : !db.string
      %124 = db.constant("31013") : !db.string
      %125 = db.constant("68843") : !db.string
      %126 = db.constant("13086") : !db.string
      %127 = db.constant("52389") : !db.string
      %128 = db.constant("98533") : !db.string
      %129 = db.constant("46081") : !db.string
      %130 = db.constant("59852") : !db.string
      %131 = db.constant("17193") : !db.string
      %132 = db.constant("12320") : !db.string
      %133 = db.constant("83986") : !db.string
      %134 = db.constant("13378") : !db.string
      %135 = db.constant("13376") : !db.string
      %136 = db.constant("58454") : !db.string
      %137 = db.constant("46131") : !db.string
      %138 = db.constant("14530") : !db.string
      %139 = db.constant("93498") : !db.string
      %140 = db.constant("65148") : !db.string
      %141 = db.constant("23952") : !db.string
      %142 = db.constant("73146") : !db.string
      %143 = db.constant("13844") : !db.string
      %144 = db.constant("53163") : !db.string
      %145 = db.constant("32958") : !db.string
      %146 = db.constant("41836") : !db.string
      %147 = db.constant("29392") : !db.string
      %148 = db.constant("49140") : !db.string
      %149 = db.constant("31016") : !db.string
      %150 = db.constant("81963") : !db.string
      %151 = db.constant("11855") : !db.string
      %152 = db.constant("59080") : !db.string
      %153 = db.constant("36479") : !db.string
      %154 = db.constant("33159") : !db.string
      %155 = db.constant("33113") : !db.string
      %156 = db.constant("49254") : !db.string
      %157 = db.constant("42361") : !db.string
      %158 = db.constant("63193") : !db.string
      %159 = db.constant("18767") : !db.string
      %160 = db.constant("54010") : !db.string
      %161 = db.constant("36335") : !db.string
      %162 = db.constant("64592") : !db.string
      %163 = db.constant("33467") : !db.string
      %164 = db.constant("17672") : !db.string
      %165 = db.constant("65177") : !db.string
      %166 = db.constant("27642") : !db.string
      %167 = db.constant("59386") : !db.string
      %168 = db.constant("11912") : !db.string
      %169 = db.constant("69280") : !db.string
      %170 = db.constant("33122") : !db.string
      %171 = db.constant("15543") : !db.string
      %172 = db.constant("95042") : !db.string
      %173 = db.constant("72991") : !db.string
      %174 = db.constant("58058") : !db.string
      %175 = db.constant("24660") : !db.string
      %176 = db.constant("71286") : !db.string
      %177 = db.constant("25717") : !db.string
      %178 = db.constant("50636") : !db.string
      %179 = db.constant("68101") : !db.string
      %180 = db.constant("43933") : !db.string
      %181 = db.constant("14851") : !db.string
      %182 = db.constant("72592") : !db.string
      %183 = db.constant("59130") : !db.string
      %184 = db.constant("79658") : !db.string
      %185 = db.constant("67998") : !db.string
      %186 = db.constant("12197") : !db.string
      %187 = db.constant("41967") : !db.string
      %188 = db.constant("17879") : !db.string
      %189 = db.constant("53535") : !db.string
      %190 = db.constant("75675") : !db.string
      %191 = db.constant("10425") : !db.string
      %192 = db.constant("33773") : !db.string
      %193 = db.constant("97173") : !db.string
      %194 = db.constant("62585") : !db.string
      %195 = db.constant("15734") : !db.string
      %196 = db.constant("95430") : !db.string
      %197 = db.constant("41352") : !db.string
      %198 = db.constant("25494") : !db.string
      %199 = db.constant("67975") : !db.string
      %200 = db.constant("11618") : !db.string
      %201 = db.constant("18421") : !db.string
      %202 = db.constant("18367") : !db.string
      %203 = db.constant("19988") : !db.string
      %204 = db.constant("51634") : !db.string
      %205 = db.constant("68770") : !db.string
      %206 = db.constant("95464") : !db.string
      %207 = db.constant("80846") : !db.string
      %208 = db.constant("52301") : !db.string
      %209 = db.constant("19489") : !db.string
      %210 = db.constant("17895") : !db.string
      %211 = db.constant("60298") : !db.string
      %212 = db.constant("58581") : !db.string
      %213 = db.constant("59226") : !db.string
      %214 = db.constant("38919") : !db.string
      %215 = db.constant("25264") : !db.string
      %216 = db.constant("98338") : !db.string
      %217 = db.constant("90669") : !db.string
      %218 = db.constant("70450") : !db.string
      %219 = db.constant("92696") : !db.string
      %220 = db.constant("45676") : !db.string
      %221 = db.constant("51195") : !db.string
      %222 = db.constant("51184") : !db.string
      %223 = db.constant("66057") : !db.string
      %224 = db.constant("73873") : !db.string
      %225 = db.constant("81003") : !db.string
      %226 = db.constant("63073") : !db.string
      %227 = db.constant("41255") : !db.string
      %228 = db.constant("73134") : !db.string
      %229 = db.constant("21060") : !db.string
      %230 = db.constant("12318") : !db.string
      %231 = db.constant("15794") : !db.string
      %232 = db.constant("81755") : !db.string
      %233 = db.constant("20534") : !db.string
      %234 = db.constant("56877") : !db.string
      %235 = db.constant("47369") : !db.string
      %236 = db.constant("88137") : !db.string
      %237 = db.constant("14312") : !db.string
      %238 = db.constant("49211") : !db.string
      %239 = db.constant("43432") : !db.string
      %240 = db.constant("49472") : !db.string
      %241 = db.constant("99060") : !db.string
      %242 = db.constant("32489") : !db.string
      %243 = db.constant("24594") : !db.string
      %244 = db.constant("14196") : !db.string
      %245 = db.constant("24227") : !db.string
      %246 = db.constant("35926") : !db.string
      %247 = db.constant("51793") : !db.string
      %248 = db.constant("63294") : !db.string
      %249 = db.constant("47529") : !db.string
      %250 = db.constant("26217") : !db.string
      %251 = db.constant("98862") : !db.string
      %252 = db.constant("11686") : !db.string
      %253 = db.constant("47289") : !db.string
      %254 = db.constant("85066") : !db.string
      %255 = db.constant("98069") : !db.string
      %256 = db.constant("70073") : !db.string
      %257 = db.constant("82602") : !db.string
      %258 = db.constant("34594") : !db.string
      %259 = db.constant("13338") : !db.string
      %260 = db.constant("68852") : !db.string
      %261 = db.constant("92292") : !db.string
      %262 = db.constant("84247") : !db.string
      %263 = db.constant("92380") : !db.string
      %264 = db.constant("15371") : !db.string
      %265 = db.constant("30106") : !db.string
      %266 = db.constant("48530") : !db.string
      %267 = db.constant("34972") : !db.string
      %268 = db.constant("34306") : !db.string
      %269 = db.constant("84680") : !db.string
      %270 = db.constant("45266") : !db.string
      %271 = db.constant("50679") : !db.string
      %272 = db.constant("56355") : !db.string
      %273 = db.constant("57839") : !db.string
      %274 = db.constant("96560") : !db.string
      %275 = db.constant("28571") : !db.string
      %276 = db.constant("54364") : !db.string
      %277 = db.constant("38353") : !db.string
      %278 = db.constant("71256") : !db.string
      %279 = db.constant("90209") : !db.string
      %280 = db.constant("18700") : !db.string
      %281 = db.constant("53565") : !db.string
      %282 = db.constant("71144") : !db.string
      %283 = db.constant("43830") : !db.string
      %284 = db.constant("57553") : !db.string
      %285 = db.constant("78093") : !db.string
      %286 = db.constant("11652") : !db.string
      %287 = db.constant("98072") : !db.string
      %288 = db.constant("98584") : !db.string
      %289 = db.constant("92645") : !db.string
      %290 = db.constant("29086") : !db.string
      %291 = db.constant("35834") : !db.string
      %292 = db.constant("22728") : !db.string
      %293 = db.constant("33869") : !db.string
      %294 = db.constant("82080") : !db.string
      %295 = db.constant("20601") : !db.string
      %296 = db.constant("57025") : !db.string
      %297 = db.constant("36430") : !db.string
      %298 = db.constant("94898") : !db.string
      %299 = db.constant("68605") : !db.string
      %300 = db.constant("63792") : !db.string
      %301 = db.constant("29818") : !db.string
      %302 = db.constant("51782") : !db.string
      %303 = db.constant("31655") : !db.string
      %304 = db.constant("20244") : !db.string
      %305 = db.constant("63991") : !db.string
      %306 = db.constant("88086") : !db.string
      %307 = db.constant("50632") : !db.string
      %308 = db.constant("81070") : !db.string
      %309 = db.constant("71836") : !db.string
      %310 = db.constant("21727") : !db.string
      %311 = db.constant("46507") : !db.string
      %312 = db.constant("41807") : !db.string
      %313 = db.constant("37788") : !db.string
      %314 = db.constant("20712") : !db.string
      %315 = db.constant("57631") : !db.string
      %316 = db.constant("94791") : !db.string
      %317 = db.constant("45645") : !db.string
      %318 = db.constant("13869") : !db.string
      %319 = db.constant("19444") : !db.string
      %320 = db.constant("51766") : !db.string
      %321 = db.constant("27052") : !db.string
      %322 = db.constant("32754") : !db.string
      %323 = db.constant("83647") : !db.string
      %324 = db.constant("10298") : !db.string
      %325 = db.constant("54558") : !db.string
      %326 = db.constant("56455") : !db.string
      %327 = db.constant("68293") : !db.string
      %328 = db.constant("91110") : !db.string
      %329 = db.constant("56436") : !db.string
      %330 = db.constant("16005") : !db.string
      %331 = db.constant("21094") : !db.string
      %332 = db.constant("24255") : !db.string
      %333 = db.constant("27287") : !db.string
      %334 = db.constant("16515") : !db.string
      %335 = db.constant("98569") : !db.string
      %336 = db.constant("44529") : !db.string
      %337 = db.constant("27413") : !db.string
      %338 = db.constant("86379") : !db.string
      %339 = db.constant("12350") : !db.string
      %340 = db.constant("24987") : !db.string
      %341 = db.constant("18434") : !db.string
      %342 = db.constant("57649") : !db.string
      %343 = db.constant("39503") : !db.string
      %344 = db.constant("71954") : !db.string
      %345 = db.constant("84844") : !db.string
      %346 = db.constant("94835") : !db.string
      %347 = db.constant("81504") : !db.string
      %348 = db.constant("50412") : !db.string
      %349 = db.constant("40979") : !db.string
      %350 = db.constant("27700") : !db.string
      %351 = db.constant("24286") : !db.string
      %352 = db.constant("19833") : !db.string
      %353 = db.constant("49130") : !db.string
      %354 = db.constant("62878") : !db.string
      %355 = db.constant("16891") : !db.string
      %356 = db.constant("14073") : !db.string
      %357 = db.constant("68341") : !db.string
      %358 = db.constant("37119") : !db.string
      %359 = db.constant("71948") : !db.string
      %360 = db.constant("83041") : !db.string
      %361 = db.constant("48567") : !db.string
      %362 = db.constant("41232") : !db.string
      %363 = db.constant("27369") : !db.string
      %364 = db.constant("89193") : !db.string
      %365 = db.constant("30621") : !db.string
      %366 = db.constant("77454") : !db.string
      %367 = db.constant("75742") : !db.string
      %368 = db.constant("25178") : !db.string
      %369 = db.constant("79077") : !db.string
      %370 = db.constant("21814") : !db.string
      %371 = db.constant("40936") : !db.string
      %372 = db.constant("54207") : !db.string
      %373 = db.constant("25214") : !db.string
      %374 = db.constant("19326") : !db.string
      %375 = db.constant("52094") : !db.string
      %376 = db.constant("41351") : !db.string
      %377 = db.constant("82620") : !db.string
      %378 = db.constant("60736") : !db.string
      %379 = db.constant("18829") : !db.string
      %380 = db.constant("10374") : !db.string
      %381 = db.constant("17291") : !db.string
      %382 = db.constant("25333") : !db.string
      %383 = db.constant("73219") : !db.string
      %384 = db.constant("25973") : !db.string
      %385 = db.constant("34948") : !db.string
      %386 = db.constant("65501") : !db.string
      %387 = db.constant("45859") : !db.string
      %388 = db.constant("89338") : !db.string
      %389 = db.constant("21800") : !db.string
      %390 = db.constant("14440") : !db.string
      %391 = db.constant("73108") : !db.string
      %392 = db.constant("51717") : !db.string
      %393 = db.constant("18360") : !db.string
      %394 = db.constant("47770") : !db.string
      %395 = db.constant("78366") : !db.string
      %396 = db.constant("67881") : !db.string
      %397 = db.constant("54585") : !db.string
      %398 = db.constant("17167") : !db.string
      %399 = db.constant("20317") : !db.string
      %400 = db.constant("51089") : !db.string
      %401 = db.constant("13918") : !db.string
      %402 = db.constant("59345") : !db.string
      %403 = db.constant("21231") : !db.string
      %404 = db.constant("18410") : !db.string
      %405 = db.constant("16226") : !db.string
      %406 = db.constant("24891") : !db.string
      %407 = db.constant("77817") : !db.string
      %408 = db.constant("38607") : !db.string
      %409 = db.constant("80332") : !db.string
      %410 = db.constant("41419") : !db.string
      %411 = db.constant("28055") : !db.string
      %412 = db.constant("48162") : !db.string
      %413 = db.constant("58412") : !db.string
      %414 = db.constant("36201") : !db.string
      %415 = db.constant("83910") : !db.string
      %416 = db.constant("28577") : !db.string
      %417 = db.constant("35863") : !db.string
      %418 = db.constant("16704") : !db.string
      %419 = db.constant("47602") : !db.string
      %420 = db.constant(5 : i32) : i32
      %421 = db.constant(1 : i32) : i32
      %422 = tuples.getcol %arg0 @customer_address::@ca_zip : !db.nullable<!db.char<10>>
      %423 = db.runtime_call "Substring"(%422, %421, %420) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      %424 = db.cast %423 : !db.nullable<!db.char<10>> -> !db.nullable<!db.string>
      %425 = db.oneof %424 : !db.nullable<!db.string> ? %419, %418, %417, %416, %415, %414, %413, %412, %411, %410, %409, %408, %407, %406, %405, %404, %403, %402, %401, %400, %399, %398, %397, %396, %395, %394, %393, %392, %391, %390, %389, %388, %387, %386, %385, %384, %383, %382, %381, %380, %379, %378, %377, %376, %375, %374, %373, %372, %371, %370, %369, %368, %367, %366, %365, %364, %363, %362, %361, %360, %359, %358, %357, %356, %355, %354, %353, %352, %351, %350, %349, %348, %347, %346, %345, %344, %343, %342, %341, %340, %339, %338, %337, %336, %335, %334, %333, %332, %331, %330, %329, %328, %327, %326, %325, %324, %323, %322, %321, %320, %319, %318, %317, %316, %315, %314, %313, %312, %311, %310, %309, %308, %307, %306, %305, %304, %303, %302, %301, %300, %299, %298, %297, %296, %295, %294, %293, %292, %291, %290, %289, %288, %287, %286, %285, %284, %283, %282, %281, %280, %279, %278, %277, %276, %275, %274, %273, %272, %271, %270, %269, %268, %267, %266, %265, %264, %263, %262, %261, %260, %259, %258, %257, %256, %255, %254, %253, %252, %251, %250, %249, %248, %247, %246, %245, %244, %243, %242, %241, %240, %239, %238, %237, %236, %235, %234, %233, %232, %231, %230, %229, %228, %227, %226, %225, %224, %223, %222, %221, %220, %219, %218, %217, %216, %215, %214, %213, %212, %211, %210, %209, %208, %207, %206, %205, %204, %203, %202, %201, %200, %199, %198, %197, %196, %195, %194, %193, %192, %191, %190, %189, %188, %187, %186, %185, %184, %183, %182, %181, %180, %179, %178, %177, %176, %175, %174, %173, %172, %171, %170, %169, %168, %167, %166, %165, %164, %163, %162, %161, %160, %159, %158, %157, %156, %155, %154, %153, %152, %151, %150, %149, %148, %147, %146, %145, %144, %143, %142, %141, %140, %139, %138, %137, %136, %135, %134, %133, %132, %131, %130, %129, %128, %127, %126, %125, %124, %123, %122, %121, %120, %119, %118, %117, %116, %115, %114, %113, %112, %111, %110, %109, %108, %107, %106, %105, %104, %103, %102, %101, %100, %99, %98, %97, %96, %95, %94, %93, %92, %91, %90, %89, %88, %87, %86, %85, %84, %83, %82, %81, %80, %79, %78, %77, %76, %75, %74, %73, %72, %71, %70, %69, %68, %67, %66, %65, %64, %63, %62, %61, %60, %59, %58, %57, %56, %55, %54, %53, %52, %51, %50, %49, %48, %47, %46, %45, %44, %43, %42, %41, %40, %39, %38, %37, %36, %35, %34, %33, %32, %31, %30, %29, %28, %27, %26, %25, %24, %23, %22, %21, %20 : !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string
      tuples.return %425 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2.500000e+05 : f64}
    %6 = dbq.map %5 computes : [@tmp_attr_u_1::@ca_zip({type = !db.nullable<!db.char<10>>})] (%arg0: !tuples.tuple){
      %20 = db.constant(5 : i32) : i32
      %21 = db.constant(1 : i32) : i32
      %22 = tuples.getcol %arg0 @customer_address::@ca_zip : !db.nullable<!db.char<10>>
      %23 = db.runtime_call "Substring"(%22, %21, %20) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      tuples.return %23 : !db.nullable<!db.char<10>>
    } attributes {rows = 2.500000e+05 : f64}
    %7 = dbq.scan  {rows = 2.500000e+05 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address_u_1::@ca_address_sk({type = i32}), ca_zip => @customer_address_u_1::@ca_zip({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %8 = dbq.scan  {pushdown = ["c_current_addr_sk not null", "c_preferred_cust_flag not null", "c_preferred_cust_flag == 'Y'", "c_preferred_cust_flag not null", "c_current_addr_sk not null", "c_preferred_cust_flag not null"], rows = 229492.1875 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001500000000000000635F7072656665727265645F637573745F666C616700000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001500000000000000635F7072656665727265645F637573745F666C61670000010000000000000000000100020000020003000000000000000000030004000100000000000000590400050000000000000000000500060000000000000000000600FFFFFEFF00001500000000000000635F7072656665727265645F637573745F666C616700000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001500000000000000635F7072656665727265645F637573745F666C616700000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %9 = dbq.join inner %8, %7  on [@customer::@c_current_addr_sk__notnull] = [@customer_address_u_1::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 229492.1875 : f64}
    %10 = dbq.map %9 computes : [@tmp_attr_u_2::@ca_zip({type = !db.nullable<!db.char<10>>})] (%arg0: !tuples.tuple){
      %20 = db.constant(5 : i32) : i32
      %21 = db.constant(1 : i32) : i32
      %22 = tuples.getcol %arg0 @customer_address_u_1::@ca_zip : !db.nullable<!db.char<10>>
      %23 = db.runtime_call "Substring"(%22, %21, %20) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      tuples.return %23 : !db.nullable<!db.char<10>>
    } attributes {rows = 229492.1875 : f64}
    %11 = dbq.aggregate %10 [@tmp_attr_u_2::@ca_zip] computes : [@tmp_attr_u_3::@count_3({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.count %arg0
      tuples.return %20 : i64
    } strategy = hash attributes {rows = 229492.1875 : f64}
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %20 = db.constant(10 : i32) : i64
      %21 = tuples.getcol %arg0 @tmp_attr_u_3::@count_3 : i64
      %22 = db.compare gt %21 : i64, %20 : i64
      tuples.return %22 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 57373.046875 : f64}
    %13 = dbq.fence %6, %12 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %20 = relalg.intersect distinct %arg0, %arg1  mapping: {@setop::@ca_zip({type = !db.nullable<!db.char<10>>})=[@tmp_attr_u_1::@ca_zip,@tmp_attr_u_2::@ca_zip]}
      tuples.return %20 : !tuples.tuplestream
    }
    %14 = dbq.map %13 computes : [@join::@key0({type = !db.nullable<!db.char<10>>})] (%arg0: !tuples.tuple){
      %20 = db.constant(2 : i32) : i32
      %21 = db.constant(1 : i32) : i32
      %22 = tuples.getcol %arg0 @setop::@ca_zip : !db.nullable<!db.char<10>>
      %23 = db.runtime_call "Substring"(%22, %21, %20) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      tuples.return %23 : !db.nullable<!db.char<10>>
    }
    %15 = dbq.map %2 computes : [@join_u_1::@key0({type = !db.nullable<!db.char<10>>})] (%arg0: !tuples.tuple){
      %20 = db.constant(2 : i32) : i32
      %21 = db.constant(1 : i32) : i32
      %22 = tuples.getcol %arg0 @store::@s_zip : !db.nullable<!db.char<10>>
      %23 = db.runtime_call "Substring"(%22, %21, %20) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      tuples.return %23 : !db.nullable<!db.char<10>>
    }
    %16 = dbq.join inner %14, %15  on [@join::@key0] = [@join_u_1::@key0] (%arg0: !tuples.tuple){
      %20 = db.constant(1 : i32) : i32
      %21 = db.constant(2 : i32) : i32
      %22 = tuples.getcol %arg0 @store::@s_zip : !db.nullable<!db.char<10>>
      %23 = db.runtime_call "Substring"(%22, %20, %21) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      %24 = tuples.getcol %arg0 @setop::@ca_zip : !db.nullable<!db.char<10>>
      %25 = db.runtime_call "Substring"(%24, %20, %21) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 10.200000000000001 : f64}
    %17 = dbq.join inner %16, %3  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2661.529567623139 : f64}
    %18 = dbq.aggregate %17 [@store::@s_store_name] computes : [@tmp_attr_u_6::@sum_8({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.aggrfn sum @store_sales::@ss_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %20 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 2661.529567623139 : f64}
    %19 = dbq.topk 100 %18 [(@store::@s_store_name,asc)] strategy = heap
    dbq.result %19 [@store::@s_store_name,@tmp_attr_u_6::@sum_8] => ["s_store_name", "sum"] : !subop.local_table<[s_store_name$0 : !db.nullable<!db.string>, sum_8$0 : !db.nullable<!db.decimal<7, 2>>], ["s_store_name", "sum"]> {result_id = 0 : i32}
    return
  }
}

