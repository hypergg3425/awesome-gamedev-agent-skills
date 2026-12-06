"""Helpers for tools/gen_objectives.py: objective constructors with automatic fact text (EN+TR)."""
import json, os
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BLD = json.load(open(ROOT + '/data/buildings.json'))
PROV = {p['id']: p for p in json.load(open(ROOT + '/data/map/provinces.json'))}
CATS = {'economic': ('economic', 'ekonomik'), 'military': ('military', 'askeri'), 'administrative': ('administrative', 'idari'),
        'infrastructure': ('infrastructure', 'altyapı'), 'social': ('social', 'sosyal')}

def fnum(x, tr):
    s = ('%g' % x)
    return s.replace('.', ',') if tr else s

def G(t, fact_en, fact_tr, **p):
    d = {'type': t}
    d.update(p)
    return d, fact_en, fact_tr

def income_rank(r): return G('income_rank', f'Target: a top-{r} economy by income.', f'Hedef: gelire göre ilk {r} ekonomi arasına girmek.', rank=r)
def tech_rank(r): return G('tech_rank', f'Target: top {r} in technology.', f'Hedef: teknolojide ilk {r} arasına girmek.', rank=r)
def army_rank(r): return G('army_rank', f'Target: top {r} in army strength.', f'Hedef: ordu gücünde ilk {r} arasına girmek.', rank=r)
def pop_rank(r): return G('population_rank', f'Target: top {r} in population.', f'Hedef: nüfusta ilk {r} arasına girmek.', rank=r)
def tech(l): return G('tech_avg', f'Target: average technology level {fnum(l, False)}.', f'Hedef: ortalama teknoloji seviyesi {fnum(l, True)}.', level=l)
def income(a): return G('income', f'Target: monthly income {a}.', f'Hedef: aylık gelir {a}.', amount=a)
def treasury(a): return G('treasury', f'Target: {a} gold in the treasury.', f'Hedef: hazinede {a} altın.', amount=a)
def avg_dev(l): return G('province_development', f'Target: average province development {fnum(l, False)}.', f'Hedef: eyalet başına ortalama gelişmişlik {fnum(l, True)}.', level=l)
def dev_gain(a): return G('development_gain', f'Target: raise total development by {a}.', f'Hedef: toplam gelişmişliği {a} puan artırmak.', amount=a)
def stability(a, hold=0):
    en = f'Target: stability of {a} or more' + (f', held for {hold} turns.' if hold else '.')
    tr = f'Hedef: istikrarı {a} ve üzerine çıkarmak' + (f' ve {hold} tur korumak.' if hold else '.')
    p = {'amount': a}
    if hold: p['hold'] = hold
    return G('stability_at_least', en, tr, **p)
def peace(n): return G('no_war_for_turns', f'Target: {n} consecutive turns without being at war.', f'Hedef: art arda {n} tur savaşsız kalmak.', turns=n)
def trade(n): return G('trade_deals_count', f'Target: {n} trade agreements.', f'Hedef: {n} ticaret anlaşması.', count=n)
def allies(n): return G('alliances_count', f'Target: {n} alliances.', f'Hedef: {n} ittifak.', count=n)
def vassals(n): return G('vassals_count', f'Target: {n} vassal states.', f'Hedef: {n} vasal devlet.', count=n)
def pop_at(a): return G('population_at_least', f'Target: total population of {a}.', f'Hedef: toplam nüfusu {a} seviyesine çıkarmak.', amount=a)
def bloc(sh): return G('join_alliance_bloc', f'Target: your alliance bloc holds {round(sh*100)}% of world power.', f'Hedef: ittifak bloğunuzun dünya gücünün %{round(sh*100)} kadarını elinde tutması.', share=sh)
def culture(sh): return G('culture_unity', f'Target: {round(sh*100)}% of provinces share the national culture.', f'Hedef: eyaletlerin %{round(sh*100)} kadarının ulusal kültürü paylaşması.', share=sh)
def army(n): return G('army_size', f'Target: {n} regiments.', f'Hedef: {n} alay.', count=n)
def navy(n): return G('navy_size', f'Target: {n} naval regiments.', f'Hedef: {n} deniz alayı.', count=n)
def provs(n): return G('provinces_count', f'Target: rule {n} provinces.', f'Hedef: {n} eyalete hükmetmek.', count=n)
def prestige(a): return G('prestige_at_least', f'Target: prestige of {a}.', f'Hedef: {a} prestij.', amount=a)
def wars(n): return G('wars_won', f'Target: win {n} war(s).', f'Hedef: {n} savaş kazanmak.', count=n)
def survive(t): return G('survive_until', f'Target: still stand at turn {t}.', f'Hedef: {t}. tura dek ayakta kalmak.', turn=t)
def debt(a): return G('reduce_debt', f'Target: public debt of {a} or less.', f'Hedef: kamu borcunu {a} ve altına indirmek.', amount=a)

def build(count, building=None, category=None):
    if building:
        n = BLD[building]['name']
        en, tr = f'new {n["en"]} buildings', f'yeni {n["tr"]} binası'
        return G('build_building_count', f'Target: build {count} {en}.', f'Hedef: {count} {tr} inşa etmek.', count=count, building=building)
    c = CATS[category]
    return G('build_building_count', f'Target: build {count} new {c[0]} buildings.', f'Hedef: {count} yeni {c[1]} bina inşa etmek.', count=count, category=category)

def pname(pid, tr):
    p = PROV[pid]
    return p.get('name_tr', p['name']) if tr else p['name']

NAMES = {}   # tag -> (en, tr), set by the generator per scenario

def ally(tag, en_name=None, tr_name=None):
    en_name = en_name or NAMES[tag][0]
    tr_name = tr_name or NAMES[tag][1]
    return G('alliance_with', f'Target: an alliance with {en_name}.', f'Hedef: {tr_name} ile ittifak kurmak.', target=tag)
def own(pids, count, en_list=None):
    names_en = ', '.join(pname(p, False) for p in pids)
    names_tr = ', '.join(pname(p, True) for p in pids)
    if len(pids) == 1:
        return G('own_provinces', f'Target: hold {names_en}.', f'Hedef: {names_tr} eyaletini elinde tutmak.', provinces=pids, count=1)
    return G('own_provinces', f'Target: hold {count} of: {names_en}.', f'Hedef: şunlardan {count} tanesini elinde tutmak: {names_tr}.', provinces=pids, count=count)
def control(pids, count):
    names_en = ', '.join(pname(p, False) for p in pids)
    names_tr = ', '.join(pname(p, True) for p in pids)
    return G('control_provinces', f'Target: control {count} of: {names_en}.', f'Hedef: şunlardan {count} tanesini denetlemek: {names_tr}.', provinces=pids, count=count)
def own_all(pids):
    names_en = ', '.join(pname(p, False) for p in pids)
    names_tr = ', '.join(pname(p, True) for p in pids)
    return G('own_all', f'Target: hold all of: {names_en}.', f'Hedef: tümünü elinde tutmak: {names_tr}.', provinces=pids)
def capital_of(pid): return G('capital_of', f'Target: hold {pname(pid, False)}.', f'Hedef: {pname(pid, True)} eyaletini elinde tutmak.', province=pid)
def own_pat(pats, count, region_en, region_tr):
    return G('own_provinces', f'Target: hold {count} provinces of {region_en}.', f'Hedef: {region_tr} bölgesinden {count} eyalet elde tutmak.', provinces=pats, count=count)

def auto_reward(t, score):
    pr = round(score / 10)
    r = {'prestige': pr}
    if t in ('tech_avg', 'tech_rank'): r['temp_mod'] = {'mods': {'research': 0.10}, 'turns': 12}
    elif t in ('income', 'income_rank', 'treasury', 'reduce_debt', 'population_at_least', 'population_rank'): r['gold'] = 120 + score
    elif t == 'trade_deals_count': r['temp_mod'] = {'mods': {'trade': 0.10}, 'turns': 12}
    elif t == 'build_building_count': r['temp_mod'] = {'mods': {'build_cost': -0.10}, 'turns': 12}
    elif t in ('stability_at_least', 'no_war_for_turns', 'culture_unity', 'survive_until'): r['legitimacy'] = 5
    elif t in ('army_rank', 'army_size', 'navy_size', 'wars_won'): r['temp_mod'] = {'mods': {'recruit_cost': -0.10}, 'turns': 12}
    elif t in ('alliance_with', 'alliances_count', 'join_alliance_bloc', 'vassals_count'): r['temp_mod'] = {'mods': {'diplo': 0.10}, 'turns': 12}
    elif t in ('province_development', 'development_gain'): r['temp_mod'] = {'mods': {'tax': 0.05}, 'turns': 12}
    return r

def mk(oid, spec, name, why, by=None, score=None, kind='challenge', reward=None, victory=False):
    """spec = (dict, fact_en, fact_tr); name/why = (en, tr)."""
    d, fe, ft = spec
    o = {'id': oid, 'kind': kind}
    o.update(d)
    o['name'] = {'en': name[0], 'tr': name[1]}
    o['desc'] = {'en': (why[0] + ' ' + fe).strip(), 'tr': (why[1] + ' ' + ft).strip()}
    if by is not None: o['by_turn'] = by
    o['score'] = score if score is not None else (150 if by is None else max(100, min(350, 100 + by * 2)))
    o['reward'] = reward if reward else auto_reward(d['type'], o['score'])
    if victory: o['victory'] = True
    return o

def vassalize(tag):
    return G('vassalize', f'Target: make {NAMES[tag][0]} your vassal.', f'Hedef: {NAMES[tag][1]} devletini vasal yapmak.', target=tag)
def destroy(tag):
    return G('destroy', f'Target: {NAMES[tag][0]} ceases to exist as a state.', f'Hedef: {NAMES[tag][1]} devletinin ortadan kalkması.', target=tag)
