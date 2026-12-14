# Executed by tools/gen_modern_content.py (workstream M). Writes data/buildings_modern.json and tools/strings/ext/ws_m_modern.py.
# Eighteen industrial / modern-era buildings. All numbers are GAMEPLAY ESTIMATES (approximate): they are balanced against the 31 base
# buildings in data/buildings.json, not measured. Effects use keys read by the simulation:
#   province-local (Mods.province): tax_mult prod_mult trade_power infra move_bonus admin_cap research_pts literacy disease_resist pop_growth pop_cap
#     stability_local happiness_local artisan_share merchant_share manpower_mult recruit_speed + the two keys added here:
#     coal_use  (EconomyDepth.adjust: coal burned per level each turn; negative = displaces coal burned in the same province)
#     mat_coal  (EconomySystem._province_calc: refined fuel booked as coal, there is no separate oil stock)
#   national (Mods.NATIONAL, diminishing returns): the existing keys plus cav_atk move art_atk naval_atk fort_def siege_def.
# Oil is mapped to the existing 'coal' material (Const.MATERIALS has no oil) so that fuel scarcity works end to end.
import json as _json


def _mb(bid, cat, en, tr, den, dtr, cost, time, up, maxlv, eff, req, jobs):
    return bid, dict(id=bid, category=cat, name={'en': en, 'tr': tr}, cost=cost, time=time, upkeep=up, max_level=maxlv, effects=eff,
                     requires=req, slots=1, jobs=jobs, modern=True, approximate=True), (den, dtr)


_B = [
    _mb('power_plant', 'economic', 'Power Plant', 'Termik Santral',
        'Central steam turbines power the industrial districts. Burns coal every turn and fouls the air.',
        'Merkezi buhar türbinleri sanayi bölgelerine enerji sağlar. Her tur kömür yakar ve havayı kirletir.',
        dict(gold=210, iron=8, stone=10), 6, 3.0, 2, {'prod_mult': 0.25, 'tax_mult': 0.05, 'coal_use': 1.2, 'stability_local': -1},
        {'tech': ['industry', 4], 'year': 1885, 'building': ['workshop', 2], 'min_dev': 4}, 4),
    _mb('oil_refinery', 'economic', 'Oil Refinery', 'Petrol Rafinerisi',
        'Refined fuel is booked as coal stock. Smoke and spills hold back population growth.',
        'Rafine yakıt kömür stokuna yazılır. Duman ve sızıntılar nüfus artışını yavaşlatır.',
        dict(gold=240, iron=10, stone=8), 6, 2.6, 2, {'mat_coal': 2.0, 'prod_mult': 0.10, 'stability_local': -1, 'pop_growth': -0.004},
        {'tech': ['resource_extraction', 4], 'year': 1900, 'building': ['workshop', 2], 'min_dev': 4}, 5),
    _mb('highway', 'infrastructure', 'Motorway', 'Otoyol',
        'Paved arterial roads cut transport times and lift trade and taxes.',
        'Asfalt ana yollar taşıma sürelerini kısaltır; ticareti ve vergiyi artırır.',
        dict(gold=220, stone=14, iron=6, coal=4), 5, 1.8, 2, {'infra': 2, 'trade_power': 1.5, 'move_bonus': 0.6, 'tax_mult': 0.04},
        {'tech': ['infrastructure', 4], 'year': 1935, 'building': ['road', 3], 'min_dev': 4}, 3),
    _mb('airport', 'infrastructure', 'Airport', 'Havalimanı',
        'Air links for goods and officials. Gives national prestige and a small air-support edge to artillery-class units.',
        'Mal ve görevliler için hava bağlantısı. Ulusal itibar ve topçu sınıfı birimlere küçük bir hava desteği üstünlüğü sağlar.',
        dict(gold=260, iron=8, stone=10, coal=3), 6, 2.5, 2, {'trade_power': 2.0, 'move_bonus': 0.3, 'art_atk': 0.02, 'prestige': 0.1},
        {'tech': ['engineering', 4], 'year': 1925, 'building': ['road', 2], 'min_dev': 4.5}, 3),
    _mb('container_port', 'economic', 'Container Port', 'Konteyner Limanı',
        'Cranes and rail sidings move standard containers. Huge trade, but costly to run.',
        'Vinçler ve demiryolu hatları standart konteynerleri taşır. Çok büyük ticaret hacmi, ancak işletmesi pahalıdır.',
        dict(gold=320, iron=12, stone=12, coal=4), 7, 3.2, 2, {'trade_power': 4.0, 'tax_mult': 0.10, 'naval_transport': 0.04, 'naval_slots': 1.0},
        {'tech': ['trade', 5], 'year': 1965, 'coastal': True, 'building': ['port', 2], 'min_dev': 4}, 4),
    _mb('telecom_hub', 'administrative', 'Telecom Hub', 'Telekom Merkezi',
        'Switching centres and cable links speed up administration, research and signals intelligence.',
        'Santral merkezleri ve kablo bağlantıları idareyi, araştırmayı ve sinyal istihbaratını hızlandırır.',
        dict(gold=280, iron=6, stone=6, lux=1), 6, 2.4, 2, {'admin_cap': 1.5, 'trade_power': 1.0, 'research_pts': 0.5, 'spy_net': 0.05},
        {'tech': ['printing', 5], 'year': 1995, 'building': ['post_office', 1], 'min_dev': 4}, 2),
    _mb('internet_exchange', 'administrative', 'Internet Exchange', 'İnternet Değişim Noktası',
        'Backbone traffic and data centres feed research and commerce, and sharpen both spying and counter-espionage.',
        'Omurga trafiği ve veri merkezleri araştırmayı ve ticareti besler; casusluğu ve karşı casusluğu keskinleştirir.',
        dict(gold=380, iron=8, stone=6, lux=2), 7, 3.4, 1, {'research_pts': 1.0, 'trade_power': 1.5, 'tax_mult': 0.08, 'spy_net': 0.08, 'counter_intel': 0.08, 'literacy': 0.01},
        {'tech': ['science', 5], 'year': 2000, 'building': ['telecom_hub', 1], 'min_dev': 5}, 2),
    _mb('financial_district', 'economic', 'Financial District', 'Finans Merkezi',
        'Banks, funds and an exchange floor in one quarter: large revenue and cheap credit, but inequality breeds resentment.',
        'Bankalar, fonlar ve borsa tek bir mahallede: yüksek gelir ve ucuz kredi; ancak eşitsizlik hoşnutsuzluk doğurur.',
        dict(gold=600, stone=12, lux=2), 8, 5.5, 1, {'trade_power': 3.0, 'tax_mult': 0.15, 'credit': 0.20, 'interest': -0.06, 'merchant_share': 0.02, 'happiness_local': -1},
        {'tech': ['banking', 5], 'year': 2000, 'building': ['stock_exchange', 1], 'min_dev': 6}, 4),
    _mb('research_lab', 'social', 'Research Laboratory', 'Araştırma Laboratuvarı',
        'Organised scientific research on top of a university.',
        'Üniversitenin üzerine kurulmuş örgütlü bilimsel araştırma.',
        dict(gold=220, iron=4, stone=8), 6, 2.6, 3, {'research_pts': 2.0, 'literacy': 0.01, 'prod_mult': 0.03},
        {'tech': ['science', 4], 'year': 1900, 'building': ['university', 1], 'min_dev': 4.5}, 2),
    _mb('tech_park', 'economic', 'Technology Park', 'Teknoloji Parkı',
        'Start-ups and laboratories side by side: research, output and taxes all grow.',
        'Girişimler ve laboratuvarlar yan yana: araştırma, üretim ve vergi birlikte artar.',
        dict(gold=420, iron=8, lux=1), 7, 4.0, 2, {'research_pts': 1.5, 'prod_mult': 0.20, 'tax_mult': 0.08},
        {'tech': ['science', 5], 'year': 1995, 'building': ['research_lab', 2], 'min_dev': 5.5}, 6),
    _mb('mechanised_base', 'military', 'Mechanised Base', 'Mekanize Üs',
        'Motor pools and workshops for armoured and motorised units: faster cavalry-class units and quicker recruiting.',
        'Zırhlı ve motorlu birimler için garaj ve atölyeler: süvari sınıfı birimler daha hızlı, devşirme daha çabuk.',
        dict(gold=240, iron=12, coal=6, stone=8), 6, 3.0, 3, {'cav_atk': 0.04, 'move': 0.02, 'manpower_mult': 0.15, 'recruit_speed': 0.1},
        {'tech': ['cavalry_doctrine', 4], 'year': 1930, 'building': ['barracks', 2], 'min_dev': 3}, 2),
    _mb('air_base', 'military', 'Air Base', 'Hava Üssü',
        'Runways, hangars and fuel stores: air-support bonus for artillery-class units and naval strike.',
        'Pistler, hangarlar ve yakıt depoları: topçu sınıfı birimlere hava desteği, donanmaya deniz taarruzu primi.',
        dict(gold=340, iron=12, coal=8), 7, 3.8, 3, {'art_atk': 0.04, 'naval_atk': 0.02},
        {'tech': ['artillery', 4], 'year': 1930, 'building': ['airport', 1], 'min_dev': 4}, 2),
    _mb('missile_defense', 'military', 'Missile Defence Site', 'Füze Savunma Tesisi',
        'Radars and interceptors strengthen defence everywhere and blunt sieges. Very costly to maintain.',
        'Radarlar ve önleyiciler her yerde savunmayı güçlendirir ve kuşatmaları zayıflatır. Bakımı çok pahalıdır.',
        dict(gold=480, iron=14, stone=10, lux=1), 8, 5.0, 2, {'fort_def': 0.03, 'siege_def': 0.04, 'stability_local': 1},
        {'tech': ['fortification', 5], 'year': 1985, 'building': ['fort', 1], 'min_dev': 5}, 2),
    _mb('nuclear_plant', 'economic', 'Nuclear Power Plant', 'Nükleer Santral',
        'Enormous output without burning coal (displaces coal use in the province) and attracts engineers; public fear lowers local order.',
        'Kömür yakmadan çok büyük üretim sağlar (eyalette kömür kullanımını azaltır) ve mühendisleri çeker; halkın korkusu yerel düzeni bozar.',
        dict(gold=650, iron=16, stone=20, lux=1), 10, 6.0, 1, {'prod_mult': 0.45, 'research_pts': 0.5, 'tax_mult': 0.06, 'coal_use': -1.0, 'stability_local': -2, 'pop_growth': -0.003},
        {'tech': ['science', 4], 'year': 1955, 'building': ['power_plant', 1], 'min_dev': 6}, 5),
    _mb('modern_hospital', 'social', 'Modern Hospital', 'Modern Hastane',
        'Clinics, laboratories and vaccination programmes: lasting health and population gains.',
        'Klinikler, laboratuvarlar ve aşı programları: kalıcı sağlık ve nüfus kazanımları.',
        dict(gold=260, stone=8, iron=4), 6, 2.8, 2, {'disease_resist': 0.25, 'pop_growth': 0.015, 'pop_cap': 0.05, 'happiness_local': 1},
        {'tech': ['medicine', 5], 'year': 1950, 'building': ['hospital', 2], 'min_dev': 4}, 3),
    _mb('university_campus', 'social', 'University Campus', 'Üniversite Kampüsü',
        'Mass higher education: research, literacy and national prestige.',
        'Kitlesel yükseköğretim: araştırma, okuryazarlık ve ulusal itibar.',
        dict(gold=360, stone=12, iron=4), 7, 3.4, 2, {'research_pts': 2.0, 'literacy': 0.03, 'prestige': 0.1, 'happiness_local': 1},
        {'tech': ['education', 5], 'year': 1980, 'building': ['university', 2], 'min_dev': 5}, 2),
    _mb('industrial_park', 'economic', 'Industrial Park', 'Sanayi Bölgesi',
        'Automated, planned production zones: the largest output boost, with heavy coal demand and pollution.',
        'Otomatikleştirilmiş, planlı üretim bölgeleri: en büyük üretim artışı; yoğun kömür talebi ve kirlilik getirir.',
        dict(gold=380, iron=12, stone=10, coal=4), 7, 4.2, 2, {'prod_mult': 0.50, 'artisan_share': 0.03, 'tax_mult': 0.08, 'coal_use': 1.5, 'stability_local': -1},
        {'tech': ['industry', 5], 'year': 1975, 'building': ['factory', 2], 'min_dev': 5}, 12),
    _mb('renewable_park', 'economic', 'Solar and Wind Park', 'Güneş ve Rüzgâr Parkı',
        'Clean generation that displaces coal burned in the province and improves local order.',
        'Eyalette yakılan kömürün yerini alan temiz enerji üretimi; yerel düzeni iyileştirir.',
        dict(gold=300, iron=6, stone=6), 6, 1.6, 3, {'prod_mult': 0.12, 'coal_use': -1.0, 'stability_local': 1, 'happiness_local': 1},
        {'tech': ['resource_extraction', 5], 'year': 1990, 'min_dev': 3}, 2),
]

# Money buildings: flat gold per level and turn (at province size factor 1, see scripts/systems/building_economy.gd) chosen so that the gold
# cost is paid back in about the given number of turns after the building's own upkeep; prod_mult / tax_mult / research come on top.
_PAYBACK = {'power_plant': 36, 'oil_refinery': 40, 'container_port': 40, 'financial_district': 40, 'tech_park': 40, 'nuclear_plant': 45,
            'industrial_park': 36, 'renewable_park': 50}
for _bid, _b, _ in _B:
    if _bid in _PAYBACK:
        _b['effects'] = dict(flat_gold=round(_b['upkeep'] + _b['cost']['gold'] / _PAYBACK[_bid], 1), **_b['effects'])

_bm = {bid: b for bid, b, _ in _B}
_json.dump(_bm, open(ROOT + '/data/buildings_modern.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

_ent = [('MOD_COAL_USE', 'Coal burned per turn', 'Tur başına yakılan kömür'),
        ('MOD_MAT_COAL', 'Fuel output (as coal)', 'Yakıt üretimi (kömür olarak)')]
for bid, _b, (den, dtr) in _B:
    _ent.append(('BDESC_' + bid.upper(), den, dtr))
with open(ROOT + '/tools/strings/ext/ws_m_modern.py', 'w', encoding='utf-8') as _f:
    _f.write('# Generated by tools/gen_modern_content.py (tools/gen_modern_buildings.py): modern building descriptions and new effect labels.\nENTRIES = [\n')
    for _k, _e, _t in _ent:
        _f.write('    (%r, %r, %r),\n' % (_k, _e, _t))
    _f.write(']\n')
print(len(_bm), 'modern buildings')
