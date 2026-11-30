extends TestCase
## Sea-zone assignment of every coastal province on the extended map, with sanity checks for famous ports.
## The full table is written to user://sea_zones_report.tsv (province id, name, zone) for review.

const PORTS := {
	"ita_veneto": "Adriatic Sea", "ita_friuli": "Adriatic Sea", "ita_apulia": "Adriatic Sea", "ita_eastern_sicily": "Ionian Sea",
	"ita_sicily": "Tyrrhenian Sea", "ita_campania": "Tyrrhenian Sea", "ita_liguria": "Ligurian Sea", "fra_provence": "Mediterranean Sea",
	"esp_catalonia": "Mediterranean Sea", "esp_valencia": "Mediterranean Sea", "tun_tunisia": "Mediterranean Sea", "egy_delta": "Mediterranean Sea",
	"tur_constantinople": "Sea of Marmara", "grc_attica": "Aegean Sea", "rus_crimea_ru": "Black Sea", "gbr_kent_sussex": "English Channel",
	"nld_holland": "North Sea", "gbr_merseyside": "Irish Sea", "prt_algarve": "Atlantic Ocean", "irl_munster": "Atlantic Ocean",
	"sau_tabuk": "Red Sea", "nor_west_norway": "Norwegian Sea",
}

func test_every_coastal_province_has_a_named_zone_and_ports_are_sane() -> void:
	Defs.use_map_set("extended")
	SeaZones.reset()
	var rows := ""
	var coastal := 0
	for pid in Defs.province_ids:
		if not bool(Defs.provinces[pid]["coastal"]):
			eq(SeaZones.zone_of(pid), "", "inland province %s has no sea zone" % pid)
			continue
		coastal += 1
		var z := SeaZones.zone_of(pid)
		ok(z != "" and SeaZones.zone_name(z) != "", "coastal %s has a zone" % pid)
		ok(pid in SeaZones.members(z), "%s is listed among the members of %s" % [pid, z])
		rows += "%s\t%s\t%s\n" % [pid, Defs.province_name(pid), SeaZones.zone_name(z)]
	ok(coastal > 300, "extended map has %d coastal provinces" % coastal)
	var f := FileAccess.open("user://sea_zones_report.tsv", FileAccess.WRITE)
	if f != null:
		f.store_string(rows)
		f.close()
	for pid in PORTS:
		if Defs.provinces.has(pid):
			eq(SeaZones.zone_name(SeaZones.zone_of(pid)), PORTS[pid], "famous port %s sits on the right sea" % pid)
		else:
			fail("port province %s missing from the extended map" % pid)
	Defs.use_map_set(Defs.default_map_set)
	SeaZones.reset()
