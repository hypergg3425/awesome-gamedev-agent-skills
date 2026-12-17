#!/usr/bin/env python3
"""Generates data/technologies_modern.json and data/units_modern.json (workstream I, modern era).
Era-5 technologies (one per line, level 5, introduced 1950-2005), eight modern units and (via tools/gen_modern_buildings.py) the modern buildings + their strings. All numbers are GAMEPLAY ESTIMATES
(level-4 effects scaled by ~1.25); unit statistics are an abstraction, not real-world data. Run: python3 tools/gen_modern_content.py"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tech_descs import DESC
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T4 = json.load(open(ROOT + '/data/technologies.json'))['techs']

# line: (EN, TR, era_year, effects, cross-line prerequisite at level 4 or None)
L5 = {
 'infantry_tactics': ('Combined-Arms Infantry', 'Birleşik Silah Piyadesi', 1980, {'inf_atk': 0.115, 'inf_def': 0.086}, None),
 'cavalry_doctrine': ('Armoured Manoeuvre Warfare', 'Zırhlı Manevra Harbi', 1980, {'cav_atk': 0.144, 'move': 0.058}, 'infantry_tactics'),
 'artillery': ('Precision Fires', 'Hassas Ateş Desteği', 2000, {'art_atk': 0.144, 'siege': 0.144}, 'fortification'),
 'logistics': ('Containerised Logistics', 'Konteyner Lojistiği', 1970, {'supply': 0.215, 'attrition': -0.144}, 'infrastructure'),
 'fortification': ('Integrated Air Defence', 'Entegre Hava Savunması', 1990, {'fort_def': 0.215, 'siege_def': 0.144}, None),
 'naval_warfare': ('Missile Fleets', 'Füze Donanmaları', 1970, {'naval_atk': 0.173, 'naval_transport': 0.144}, 'logistics'),
 'agriculture': ('Green Revolution', 'Yeşil Devrim', 1960, {'food': 0.173, 'pop_growth': 0.043}, None),
 'trade': ('Containerised Global Trade', 'Konteynerli Küresel Ticaret', 1970, {'trade': 0.173, 'tariff': 0.029}, 'banking'),
 'banking': ('Digital Finance', 'Dijital Finans', 2000, {'interest': -0.173, 'credit': 0.215}, 'trade'),
 'industry': ('Automated Production', 'Otomatik Üretim', 1980, {'prod': 0.144, 'build_cost': -0.058}, 'resource_extraction'),
 'infrastructure': ('Motorways and High-Speed Rail', 'Otoyollar ve Hızlı Tren', 1970, {'infra': 0.215, 'build_speed': 0.072}, None),
 'resource_extraction': ('Deep-Water and Shale Extraction', 'Derin Deniz ve Kaya Gazı Çıkarımı', 2000, {'mine': 0.215}, None),
 'bureaucracy': ('E-Government', 'E-Devlet', 2005, {'admin_cap': 0.215, 'corruption': -0.115}, None),
 'taxation': ('Digital Revenue Service', 'Dijital Gelir İdaresi', 2000, {'tax': 0.144}, 'bureaucracy'),
 'public_admin': ('Welfare-State Administration', 'Sosyal Devlet İdaresi', 1960, {'stability': 1.44, 'unrest': -0.115}, 'bureaucracy'),
 'centralization': ('Whole-of-Government Coordination', 'Bütüncül Devlet Koordinasyonu', 1990, {'legit': 0.58, 'reform_cost': -0.115}, 'bureaucracy'),
 'legal_reform': ('International Legal Order', 'Uluslararası Hukuk Düzeni', 1950, {'stability': 1.44, 'diplo': 0.115}, 'public_admin'),
 'education': ('Universal Higher Education', 'Evrensel Yükseköğretim', 1980, {'research': 0.173, 'literacy': 0.043}, None),
 'medicine': ('Vaccines and Antibiotics', 'Aşılar ve Antibiyotikler', 1950, {'disease': -0.215, 'pop_growth': 0.029}, 'education'),
 'printing': ('Internet and Mass Media', 'İnternet ve Kitle İletişimi', 1995, {'literacy': 0.058, 'prestige': 0.072}, 'education'),
 'engineering': ('Computer-Aided Engineering', 'Bilgisayar Destekli Mühendislik', 1990, {'build_cost': -0.086, 'build_speed': 0.086}, 'education'),
 'science': ('Information-Age Research', 'Bilgi Çağı Araştırması', 1995, {'research': 0.215}, 'printing'),
 'culture': ('Global Media and Soft Power', 'Küresel Medya ve Yumuşak Güç', 1990, {'prestige': 0.115, 'happiness': 2.9}, 'education'),
}
techs = {}
for ln, (en, tr, yr, eff, cross) in L5.items():
    t4 = T4[ln + '_4']
    pre = [ln + '_4'] + ([cross + '_4'] if cross else [])
    techs[ln + '_5'] = {'id': ln + '_5', 'line': ln, 'branch': t4['branch'], 'level': 5, 'name': {'en': en, 'tr': tr}, 'line_name': t4['line_name'],
                        'cost_rp': 2700, 'cost_gold': 675, 'prereq': pre, 'effects': eff, 'era': 5, 'era_year': yr, 'approximate': True,
                        'desc': {'en': DESC[ln][4][0], 'tr': DESC[ln][4][1]}}
json.dump({'techs': techs}, open(ROOT + '/data/technologies_modern.json', 'w'), ensure_ascii=False, indent=1)

def U(**k):
    base = {'cultures': [], 'countries': [], 'transport': 0, 'naval': False, 'approximate': True}
    base.update(k)
    return base['id'], base
units = dict([
 U(id='mechanized_infantry', cls='infantry', name={'en': 'Mechanised Infantry', 'tr': 'Mekanize Piyade'}, fire=19, shock=7, defense=11, morale=9, move=4,
   cost={'gold': 26, 'manpower': 1.0, 'iron': 0.8, 'coal': 0.4}, upkeep=3.6, supply=1.3, siege=0, tech=['infantry_tactics', 4], tech_also=['industry', 4], year_min=1950, tags=['firearm']),
 U(id='main_battle_tank', cls='heavy_cavalry', name={'en': 'Main Battle Tanks', 'tr': 'Ana Muharebe Tankları'}, fire=16, shock=22, defense=14, morale=9, move=4,
   cost={'gold': 44, 'manpower': 1.0, 'iron': 2.2, 'coal': 0.8}, upkeep=6.0, supply=1.8, siege=1, tech=['cavalry_doctrine', 4], tech_also=['industry', 4], year_min=1950),
 U(id='fighter_squadron', cls='artillery', name={'en': 'Fighter Squadron (abstraction)', 'tr': 'Av Uçağı Filosu (soyutlama)'}, fire=28, shock=0, defense=3, morale=8, move=5,
   cost={'gold': 60, 'manpower': 1.0, 'iron': 1.6, 'coal': 1.0}, upkeep=8.0, supply=1.5, siege=6, tech=['artillery', 4], tech_also=['science', 3], year_min=1950, tags=['air']),
 U(id='destroyer', cls='naval', name={'en': 'Destroyers', 'tr': 'Muhripler'}, fire=30, shock=6, defense=10, morale=9, move=6,
   cost={'gold': 54, 'manpower': 0, 'iron': 2.2, 'coal': 1.2}, upkeep=6.5, supply=0.8, siege=0, tech=['naval_warfare', 4], tech_also=['industry', 4], year_min=1905,
   naval=True, transport=2, role='cruiser', raid=2.6, escort=2.2, blockade=1.6, endurance=8, rough=0.7),
 # workstream M: further modern units (all statistics are gameplay abstractions, marked approximate)
 U(id='attack_helicopter', cls='cavalry', name={'en': 'Attack Helicopters (abstraction)', 'tr': 'Taarruz Helikopterleri (soyutlama)'}, fire=20, shock=12, defense=5, morale=8, move=6,
   cost={'gold': 50, 'manpower': 1.0, 'iron': 1.4, 'coal': 0.9}, upkeep=6.5, supply=1.6, siege=1, tech=['cavalry_doctrine', 4], tech_also=['industry', 4], year_min=1960, tags=['air']),
 U(id='missile_battery', cls='artillery', name={'en': 'Missile Batteries', 'tr': 'Füze Bataryaları'}, fire=32, shock=0, defense=3, morale=7, move=3,
   cost={'gold': 48, 'manpower': 1.0, 'iron': 1.8, 'coal': 0.8}, upkeep=7.0, supply=1.4, siege=8, tech=['artillery', 4], tech_also=['science', 3], year_min=1960, tags=['firearm']),
 U(id='submarine', cls='naval', name={'en': 'Submarines', 'tr': 'Denizaltılar'}, fire=22, shock=3, defense=4, morale=8, move=5,
   cost={'gold': 48, 'manpower': 0, 'iron': 2.0, 'coal': 1.0}, upkeep=5.8, supply=0.8, siege=0, tech=['naval_warfare', 4], tech_also=['industry', 4], year_min=1915,
   naval=True, transport=0, role='raider', raid=3.2, escort=0.2, blockade=2.2, endurance=9, rough=0.5),
 U(id='aircraft_carrier', cls='naval', name={'en': 'Aircraft Carriers (abstraction)', 'tr': 'Uçak Gemileri (soyutlama)'}, fire=24, shock=6, defense=14, morale=10, move=5,
   cost={'gold': 130, 'manpower': 0, 'iron': 4.5, 'coal': 2.6}, upkeep=12.0, supply=1.0, siege=0, tech=['naval_warfare', 4], tech_also=['engineering', 4], year_min=1925,
   naval=True, transport=8, role='line', raid=1.0, escort=1.6, blockade=2.0, endurance=8, rough=0.8),
])
json.dump(units, open(ROOT + '/data/units_modern.json', 'w'), ensure_ascii=False, indent=1)
print(len(techs), 'techs', len(units), 'units')
exec(open(ROOT + '/tools/gen_modern_buildings.py', encoding='utf-8').read())
