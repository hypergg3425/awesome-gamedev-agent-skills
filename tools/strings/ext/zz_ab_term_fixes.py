# -*- coding: utf-8 -*-
"""Workstream AB: glossary normalisation of existing keys (see docs/GLOSSARY.md). Loaded last by build_strings.py,
so these texts win over every earlier workstream file. Each tuple: KEY -> (en or None to keep, tr or None to keep)."""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from s3_misc import S

FIX = {
    # vassal / overlord / tributary
    "ACHD_GREAT_DIPLOMAT": (None, "Üç ittifak kurun veya iki vasala sahip olun."),
    "ACTD_ANNEX_VASSAL": (None, "Vasalı tamamen bünyenize katın (idari puan harcar)."),
    "ACTD_VASSALIZE": (None, "Vasalınız olur: sizi savaşa izler ve haraç öder."),
    "ACT_ANNEX_VASSAL": (None, "Vasalı ilhak et"),
    "ACT_RELEASE_VASSAL": (None, "Vasalı serbest bırak"),
    "ACT_VASSALIZE": (None, "Vasallık öner"),
    "BUD_TRIBUTE": (None, "Vasal haracı"),
    "BUD_SUBSIDY": (None, "Egemene haraç"),
    "DIPLO_OVERLORD": (None, "Egemen"),
    "ED_VASSAL": (None, "A, B'nin egemeni"),
    "WAR_ERR_VASSAL": (None, "Egemeninize saldıramazsınız."),
    "HIST_VASSAL_REVOLT": (None, "Egemen {other:dat} karşı isyan."),
    "LEG_DIP_VASSAL": (None, "Egemen / vasal"),
    "DIPLO_ERR_NOT_VASSAL": (None, "Bu devlet vasalınız değil."),
    "DIPLO_ERR_TOO_EARLY": (None, "Bu vasalı ilhak etmek için erken."),
    "DIPLO_ERR_VASSAL": (None, "Vasallar bağımsız diplomasi yürütemez."),
    "END_REASON_DIPLOMATIC": (None, "Müttefik ve vasal bloğunuz dünyayı yönetiyor."),
    "ESP_ERR_VASSAL": ("A vassal needs no spies.", "Bir vasala casus gerekmez."),
    "EVFX_create_vassal": (None, "Bir eyalet vasal devlet olur"),
    "EVFX_vassalize": (None, "Karşı taraf vasalınız olur"),
    "FAC_MOVE_INTRO": (None, "Kültür ve din azınlıkları, fethedilen topraklar ve öfkeli vasaller bağımsızlık peşinde. 100'e ulaşan eyalet ayrılır."),
    "FAC_VASSALS": (None, "Vasallarınız"),
    "FAC_VASSAL_NOTE": (None, "Egemeniniz {other} sizi {op} olarak görüyor. Küçümsenen bir vasal isyan edebilir."),
    "FEAT_VASSALS": (None, "Güçlü vasal beyler."),
    "HIST_VASSAL": (None, "{other} vasal oldu."),
    "NOTE_VASSAL_REVOLT": (None, "Vasalımız {other} bize karşı ayaklandı!"),
    "PEACE_HINT_WIN": (None, "Kazanıyorsunuz: savaş skorunuz kadar eyalet, altın veya vasallık isteyebilirsiniz."),
    "PEACE_VASSALIZE": (None, "Vasalınız yap"),
    "VICD_DIPLOMATIC": (None, "Dünyaya hâkim bir müttefik ve vasal bloğuna önderlik edin."),
    # war exhaustion
    "ADV_WAR": ("War exhaustion is spreading: seek peace soon.", "Savaş yorgunluğu yayılıyor: yakında barış arayın."),
    # fort
    "BR_FORT": ("fort level {n}", "kale seviyesi {n}"),
    "FACTOR_FORT": ("Fort level", "Kale seviyesi"),
    "MOD_FORT_LEVEL": ("Fort level", "Kale seviyesi"),
    "P_FORT": ("Fort level", "Kale seviyesi"),
    # upkeep
    "BUD_ARMY": (None, "Ordu bakım gideri"),
    "BUD_BUILDINGS": (None, "Bina bakım gideri"),
    "BUD_NAVY": (None, "Donanma bakım gideri"),
    "MIL_UPKEEP": (None, "Tur başına bakım gideri"),
    "MOD_ARMY_UPKEEP": (None, "Ordu bakım gideri"),
    "MOD_NAVY_UPKEEP": (None, "Donanma bakım gideri"),
    "UNIT_LINE": (None, "Bakım {up} · Hareket {mv} · Moral {mo}"),
    "UNIT_STATS": (None, "Ateş {f} · Şok {s} · Savunma {d} · Moral {m} · Hareket {mv} · Bakım {up}"),
    # spies (never "agents / ajan")
    "ESP_AGENTS_CAUGHT": ("Spies caught", "Yakalanan casus"),
    "ESP_ERR_COOLDOWN": ("The spies must lie low for {n} more turns.", "Casuslar {n} tur daha saklanmalı."),
    "ESP_INTEL_INTRO": ("What your spies report. The better the network, the narrower the range; with no network you only have rumours.", "Casuslarınızın bildirdikleri. Ağ ne kadar iyiyse aralık o kadar dar olur; ağ yoksa yalnızca söylenti vardır."),
    "ESP_RESULT_CAUGHT": ("Our spies were caught: the network is weakened and relations suffer.", "Casuslarımız yakalandı: ağ zayıfladı ve ilişkiler zarar gördü."),
    "ESP_RESULT_QUIET": ("The operation failed, but our spies escaped unnoticed.", "Operasyon başarısız oldu ama casuslarımız fark edilmeden kaçtı."),
    "NOTE_ESP_CAUGHT": ("Our spies were caught in {other} during {op}!", "Casuslarımız {other:loc} ({op}) yakalandı!"),
    "NOTE_ESP_CAUGHT_THEM": ("We caught spies of {other} ({op}).", "{other:gen} casusları yakalandı ({op})."),
    "NOTE_ESP_CB": (None, "{other:gen} bize karşı komplo kurduğunu kanıtlayabiliriz: savaş gerekçesi."),
    "NOTE_ESP_FAIL_QUIET": (None, "{other:loc} operasyon başarısız oldu ama iz bırakmadı."),
    "NOTE_ESP_OK": (None, "{other:loc} operasyon başarılı: {op}."),
    "NOTE_ESP_UNCOVERED": (None, "Karşı istihbaratımız {other:gen} casus ağını ortaya çıkardı."),
    "NOTE_ESP_UNCOVERED_THEM": (None, "{other:loc} bulunan ağımız ortaya çıkarıldı."),
    # government / prestige / tutorial / casus belli
    "EVFX_force_government": (None, "Hükûmet değişir: {x}"),
    "EVFX_heir_skill": (None, "Varis yeteneği {v}"),
    "HUD_PRESTIGE": (None, "Prestij"),
    "BDESC_AIRPORT": (None, "Mal ve görevliler için hava bağlantısı. Ulusal prestij ve topçu sınıfı birimlere küçük bir hava desteği üstünlüğü sağlar."),
    "BDESC_UNIVERSITY_CAMPUS": (None, "Kitlesel yükseköğretim: araştırma, okuryazarlık ve ulusal prestij."),
    "TUT_S2_B": (None, "Üstteki çubuk hazinenizi (ve tur başına değişimini), insan gücünü, gıdayı, araştırmayı, idareyi, istikrarı ve prestiji gösterir. Hazineyi eksiye düşürmeyin — borç iflasa götürür."),
    "TUT_S8_B": (None, "Savaş için bir savaş gerekçesi gerekir; örneğin bir iddia. Ordular karşılaşınca çarpışır, kaleler kuşatmayla alınır. Bir muharebenin neden kazanıldığını veya kaybedildiğini muharebe raporundan görün. Savaş yorgunluğu sizi bitirmeden barış yapın."),
    "TUT_REPLAY": (None, "Öğreticiyi yeniden oyna"),
    "TUT_SKIP": (None, "Öğreticiyi geç"),
    "TUT_TITLE": (None, "Öğretici"),
    "SET_MAP_DETAIL_HINT": ("Applies to new games only; saved games keep their map. Classic turns resolve faster.", "Yalnızca yeni oyunlar için geçerlidir; kayıtlı oyunlar kendi haritasını korur. Klasik harita turları daha hızlı işler."),
    # case-suffix templates
    "HIST_COALITION_WAR": (None, "Bir koalisyon {other:dat} savaş açtı."),
    "HIST_WAR_DECLARED": (None, "{other:dat} savaş ilan edildi ({cb})."),
    "WAR_CONFIRM": (None, "{country:dat} savaş ilan edilsin mi ({cb})? Bu geri alınamaz."),
    "WAR_DECLARE_TITLE": (None, "{country:dat} savaş"),
    "NOTE_ALLY_JOINED": (None, "{other:gen} müttefiki savaşa katıldı."),
    "NOTE_CIVIL_WAR_ABROAD": (None, "{country:loc} iç savaş çıktı."),
    "NOTE_THRONE_CLAIM": (None, "Hanedanımızın {other:gen} tahtı üzerinde hakkı var."),
    "NOTE_UNION_GAINED": (None, "{other:gen} tacı bize miras kaldı: kişisel birlik."),
    "NOTE_UNION_INHERITED": (None, "Tacımız {other:gen} hanedanına geçti: kişisel birlik."),
    "HIST_COUP": (None, "Bir darbe {ruler:acc} iktidara getirdi."),
    "DYN_UNION": (None, "Bu taç {other} ile kişisel birlikle bağlı."),
}

for _k, (_en, _tr) in FIX.items():
    if _k not in S:
        raise KeyError("zz_ab_term_fixes: unknown key " + _k)
    _o = S[_k]
    S[_k] = (_en if _en is not None else _o[0], _tr if _tr is not None else _o[1])

ENTRIES = []
