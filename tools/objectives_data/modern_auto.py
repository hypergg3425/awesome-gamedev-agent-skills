"""Rule-based modern_world goals for the polities without a hand-written list. Targets are calibrated on the start state
(tools/objectives_data/modern_calibration.json); the flavour text comes from region and country tables. Deterministic."""
import hashlib, json, os
from lib import *

CAL = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'modern_calibration.json')))

def h(tag, salt=''):
    return int(hashlib.md5((tag + salt).encode()).hexdigest(), 16)

# subregion -> (why for the economy goal EN, TR)
REGION_WHY = {
    'Western Europe': ('Keep pace with the wealthiest European economies.', 'Avrupa’nın en zengin ekonomileriyle aynı hızda ilerleyin.'),
    'Northern Europe': ('Keep pace with the Nordic and Baltic economies.', 'İskandinav ve Baltık ekonomileriyle aynı hızda ilerleyin.'),
    'Southern Europe': ('Narrow the gap with the richest economies of the continent.', 'Kıtanın en zengin ekonomileriyle aradaki farkı kapatın.'),
    'Eastern Europe': ('Build on integration with European markets.', 'Avrupa pazarlarıyla bütünleşmeden yararlanın.'),
    'Mediterranean': ('Use a position at the crossroads of the Mediterranean.', 'Akdeniz’in kavşağındaki konumdan yararlanın.'),
    'Arctic': ('Develop the economy in a harsh and remote setting.', 'Sert ve uzak bir coğrafyada ekonomiyi geliştirin.'),
    'Western Asia': ('Grow the economy and diversify trade routes.', 'Ekonomiyi büyütün ve ticaret yollarını çeşitlendirin.'),
    'Central Asia': ('Use the Silk Road location to build trade and transit income.', 'İpek Yolu konumunu ticaret ve transit geliri için kullanın.'),
    'Southern Asia': ('Join the growth of the Indian Ocean economies.', 'Hint Okyanusu ekonomilerinin büyümesine katılın.'),
    'South-Eastern Asia': ('Join the growth of Southeast Asia’s fast economies.', 'Güneydoğu Asya’nın hızlı ekonomilerinin büyümesine katılın.'),
    'Eastern Asia': ('Keep up with the dynamic economies of East Asia.', 'Doğu Asya’nın dinamik ekonomileriyle aynı hızda ilerleyin.'),
    'Northern Africa': ('Build on Mediterranean and Saharan trade links.', 'Akdeniz ve Sahra ticaret bağlantılarından yararlanın.'),
    'Western Africa': ('Build on West African regional integration.', 'Batı Afrika bölgesel bütünleşmesinden yararlanın.'),
    'Middle Africa': ('Turn natural wealth into lasting development.', 'Doğal zenginliği kalıcı kalkınmaya dönüştürün.'),
    'Eastern Africa': ('Join the growth of the East African economies.', 'Doğu Afrika ekonomilerinin büyümesine katılın.'),
    'Southern Africa': ('Build on Southern African regional trade.', 'Güney Afrika bölgesel ticaretinden yararlanın.'),
    'Indian Ocean': ('Use a place on the Indian Ocean sea lanes.', 'Hint Okyanusu deniz yollarındaki yerden yararlanın.'),
    'Atlantic': ('Use a position in the Atlantic sea lanes.', 'Atlantik deniz yollarındaki konumdan yararlanın.'),
    'Caribbean': ('Grow services, trade and tourism in the Caribbean.', 'Karayipler’de hizmetleri, ticareti ve turizmi büyütün.'),
    'Central America': ('Grow on trade with both North and South America.', 'Kuzey ve Güney Amerika ile ticaretten yararlanarak büyüyün.'),
    'South America': ('Grow on South American regional trade.', 'Güney Amerika bölgesel ticaretinden yararlanarak büyüyün.'),
    'Northern America': ('Grow with the American markets.', 'Amerikan pazarlarıyla birlikte büyüyün.'),
    'Melanesia': ('Develop islands that are far from big markets.', 'Büyük pazarlardan uzak adaları geliştirin.'),
    'Micronesia': ('Develop small and scattered islands.', 'Küçük ve dağınık adaları geliştirin.'),
    'Polynesia': ('Develop small and scattered islands.', 'Küçük ve dağınık adaları geliştirin.'),
    'Australia and New Zealand': ('Grow with the Pacific economies.', 'Pasifik ekonomileriyle birlikte büyüyün.'),
}

# special first goals by tag: (spec, name, why, by)
def special():
    S = {}
    S['LUX'] = (build(3, building='bank'), ('Financial Duchy', 'Finans Dükalığı'), ('Keep a small state at the centre of European finance.', 'Küçük bir devleti Avrupa finansının merkezinde tutun.'), 90)
    S['MLT'] = (build(2, building='port'), ('Island Crossroads', 'Ada Kavşağı'), ('Use the harbour at the centre of the Mediterranean.', 'Akdeniz’in ortasındaki limandan yararlanın.'), 90)
    S['CYP'] = (trade(4), ('Eastern Mediterranean Hub', 'Doğu Akdeniz Merkezi'), ('Build a services and shipping hub.', 'Hizmet ve denizcilik merkezi kurun.'), 100)
    S['ALB'] = (tech(3.6), ('European Path', 'Avrupa Yolu'), ('Modernise on the way to closer European integration.', 'Avrupa’yla daha yakın bütünleşme yolunda modernleşin.'), 110)
    S['MKD'] = (allies(2), ('Euro-Atlantic Partnerships', 'Avrupa-Atlantik Ortaklıkları'), ('Build alliances with neighbours and Western partners.', 'Komşular ve Batılı ortaklarla ittifaklar kurun.'), 90)
    S['KOS'] = (stability(65, 12), ('A Stable State', 'İstikrarlı Bir Devlet'), ('Consolidate institutions and international ties.', 'Kurumları ve uluslararası bağları pekiştirin.'), 100)
    S['MNE'] = (build(2, building='port'), ('Adriatic Tourism', 'Adriyatik Turizmi'), ('Grow coastal tourism and ports.', 'Kıyı turizmini ve limanları geliştirin.'), 100)
    S['BIH'] = (stability(65, 12), ('Shared State', 'Ortak Devlet'), ('Hold the state together through steady institutions.', 'Devleti istikrarlı kurumlarla bir arada tutun.'), 100)
    S['HRV'] = (build(4, building='port'), ('Adriatic Coast', 'Adriyatik Kıyısı'), ('Develop ports and coastal trade.', 'Limanları ve kıyı ticaretini geliştirin.'), 100)
    S['SVN'] = (trade(5), ('Alpine-Adriatic Gateway', 'Alp-Adriyatik Kapısı'), ('Use a position between the Alps and the sea.', 'Alpler ile deniz arasındaki konumdan yararlanın.'), 100)
    S['SVK'] = (build(4, building='factory'), ('Car-making Country', 'Otomobil Üreten Ülke'), ('Expand manufacturing.', 'İmalatı genişletin.'), 100)
    S['LTU'] = (army(6), ('Baltic Security', 'Baltık Güvenliği'), ('Raise defence readiness with allies.', 'Müttefiklerle savunma hazırlığını artırın.'), 100)
    S['LVA'] = (army(5), ('Baltic Security', 'Baltık Güvenliği'), ('Raise defence readiness with allies.', 'Müttefiklerle savunma hazırlığını artırın.'), 100)
    S['EST'] = (tech(4.7), ('Digital Republic', 'Dijital Cumhuriyet'), ('Lead in digital government and start-ups.', 'Dijital devlet ve girişimlerde öncü olun.'), 100)
    S['ISL'] = (build(3, building='farm'), ('Fish, Heat and Power', 'Balık, Isı ve Enerji'), ('Develop geothermal and fishing industries.', 'Jeotermal ve balıkçılık sanayilerini geliştirin.'), 100)
    S['GRL'] = (dev_gain(10), ('Arctic Development', 'Kuzey Kutbu Kalkınması'), ('Develop a vast, thinly settled land.', 'Geniş ve seyrek yerleşimli bir ülkeyi geliştirin.'), 140)
    S['BLR'] = (trade(4), ('Trade and Transit', 'Ticaret ve Transit'), ('Keep trade open in several directions.', 'Ticareti birçok yöne açık tutun.'), 100)
    S['MDA'] = (tech(3.6), ('Between East and West', 'Doğu ile Batı Arasında'), ('Modernise and diversify partners.', 'Modernleşin ve ortakları çeşitlendirin.'), 110)
    S['BGR'] = (build(4, category='infrastructure'), ('Black Sea and Balkans', 'Karadeniz ve Balkanlar'), ('Develop transport links.', 'Ulaşım bağlantılarını geliştirin.'), 100)
    S['GEO'] = (trade(5), ('Caucasus Corridor', 'Kafkas Koridoru'), ('Use the transit position between the Black and Caspian Seas.', 'Karadeniz ile Hazar arasındaki geçiş konumundan yararlanın.'), 100)
    S['ARM'] = (tech(3.7), ('Mountain Technology', 'Dağların Teknolojisi'), ('Develop a skills-based economy.', 'Yetenek temelli bir ekonomi geliştirin.'), 110)
    S['AZE'] = (build(4, building='port'), ('Caspian Gateway', 'Hazar Kapısı'), ('Develop energy exports and transit.', 'Enerji ihracatını ve transit ticareti geliştirin.'), 100)
    S['TKM'] = (treasury(500), ('Gas Reserves', 'Doğalgaz Rezervleri'), ('Turn gas revenue into savings.', 'Doğalgaz gelirini birikime dönüştürün.'), 110)
    S['AFG'] = (stability(60, 12), ('A Calmer Country', 'Daha Sakin Bir Ülke'), ('Rebuild institutions and stability after long conflict.', 'Uzun çatışmanın ardından kurumları ve istikrarı yeniden kurun.'), 120)
    S['NPL'] = (build(3, building='bridge'), ('Himalayan Connections', 'Himalaya Bağlantıları'), ('Link mountain valleys by roads and bridges.', 'Dağ vadilerini yollar ve köprülerle birbirine bağlayın.'), 120)
    S['BTN'] = (stability(75, 16), ('Gross National Happiness', 'Gayrisafi Milli Mutluluk'), ('Keep stability and social wellbeing high.', 'İstikrarı ve toplumsal esenliği yüksek tutun.'), 110)
    S['LKA'] = (build(3, building='port'), ('Pearl of the Indian Ocean', 'Hint Okyanusu’nun İncisi'), ('Use a position on the main east-west sea lane.', 'Doğu-batı ana deniz yolundaki konumdan yararlanın.'), 100)
    S['MDV'] = (trade(3), ('Island Tourism', 'Ada Turizmi'), ('Grow tourism and sea trade.', 'Turizmi ve deniz ticaretini geliştirin.'), 100)
    S['MNG'] = (build(3, building='mine'), ('Steppe Resources', 'Bozkır Kaynakları'), ('Open mines and the rail links to carry their output.', 'Madenleri ve ürünü taşıyacak demiryolu bağlantılarını açın.'), 110)
    S['PRK'] = (stability(65, 12), ('Self-Reliance', 'Kendi Kendine Yeterlilik'), ('Keep order and raise output at home.', 'Düzeni koruyun ve yurt içi üretimi artırın.'), 110)
    S['LAO'] = (build(3, building='bridge'), ('Land-Linked', 'Karayla Bağlantılı'), ('Turn a landlocked country into a land-linked hub.', 'Denize kıyısı olmayan bir ülkeyi kara bağlantılı bir merkeze dönüştürün.'), 120)
    S['KHM'] = (build(3, building='factory'), ('Garments and Growth', 'Hazır Giyim ve Büyüme'), ('Expand manufacturing.', 'İmalatı genişletin.'), 110)
    S['MMR'] = (stability(60, 12), ('Peace and Reconstruction', 'Barış ve Yeniden Yapılanma'), ('Build stability across the regions.', 'Bölgeler genelinde istikrar kurun.'), 120)
    S['BRN'] = (treasury(300), ('Sovereign Savings', 'Egemen Birikim'), ('Diversify away from oil income.', 'Petrol gelirinden çeşitlenin.'), 110)
    S['TLS'] = (dev_gain(6), ('Youngest Nation', 'En Genç Ulus'), ('Build roads, schools and ports.', 'Yollar, okullar ve limanlar inşa edin.'), 130)
    S['PNG'] = (build(3, building='port'), ('Island Connections', 'Ada Bağlantıları'), ('Link coasts and highlands.', 'Kıyıları ve yaylaları birbirine bağlayın.'), 120)
    S['FJI'] = (trade(3), ('Heart of the Pacific', 'Pasifik’in Kalbi'), ('Be a regional transport and tourism centre.', 'Bölgesel ulaşım ve turizm merkezi olun.'), 100)
    S['NCL'] = (build(2, building='mine'), ('Nickel Island', 'Nikel Adası'), ('Grow mining and keep a stable society.', 'Madenciliği büyütün ve istikrarlı bir toplum sürdürün.'), 100)
    S['SYR'] = (stability(60, 12), ('Rebuilding the Country', 'Ülkeyi Yeniden Kurmak'), ('Rebuild institutions after years of conflict.', 'Yıllarca süren çatışmanın ardından kurumları yeniden kurun.'), 120)
    S['LBN'] = (stability(60, 12), ('Recovery of Lebanon', 'Lübnan’ın Toparlanması'), ('Restore the economy and institutions.', 'Ekonomiyi ve kurumları yeniden ayağa kaldırın.'), 120)
    S['JOR'] = (trade(4), ('Stable Crossroads', 'İstikrarlı Kavşak'), ('Keep a stable state between larger neighbours.', 'Daha büyük komşular arasında istikrarlı bir devlet sürdürün.'), 100)
    S['YEM'] = (stability(55, 12), ('Peace First', 'Önce Barış'), ('Rebuild order and basic services.', 'Düzeni ve temel hizmetleri yeniden kurun.'), 130)
    S['OMN'] = (build(3, building='port'), ('Sultanate of the Sea Lanes', 'Deniz Yollarının Sultanlığı'), ('Develop ports and a balanced foreign policy.', 'Limanları ve dengeli bir dış politikayı geliştirin.'), 100)
    S['KWT'] = (treasury(1500), ('Future Generations', 'Gelecek Kuşaklar'), ('Save oil revenue for the future.', 'Petrol gelirini gelecek için biriktirin.'), 110)
    S['LBY'] = (stability(60, 12), ('Order and Recovery', 'Düzen ve Toparlanma'), ('Rebuild institutions and oil exports.', 'Kurumları ve petrol ihracatını yeniden kurun.'), 120)
    S['HOR'] = (stability(60, 12), ('Order and Recovery', 'Düzen ve Toparlanma'), ('Keep order and revive oil exports.', 'Düzeni koruyun ve petrol ihracatını canlandırın.'), 120)
    S['TUN'] = (tech(3.4), ('Educated Workforce', 'Eğitimli İş Gücü'), ('Raise skills and attract industry.', 'Becerileri yükseltin ve sanayiyi çekin.'), 110)
    S['SDN'] = (stability(55, 12), ('Peace and Development', 'Barış ve Kalkınma'), ('Rebuild order and development.', 'Düzeni ve kalkınmayı yeniden kurun.'), 130)
    S['SDS'] = (stability(55, 12), ('Building a State', 'Devlet Kurmak'), ('Build institutions and basic services.', 'Kurumlar ve temel hizmetler oluşturun.'), 130)
    S['DJI'] = (build(2, building='port'), ('Port on the Horn', 'Afrika Boynuzu’nda Liman'), ('Use the strait position for trade.', 'Boğaz konumunu ticaret için kullanın.'), 100)
    S['SOM'] = (stability(55, 12), ('Rebuilding Institutions', 'Kurumları Yeniden Kurmak'), ('Build basic order and services.', 'Temel düzeni ve hizmetleri kurun.'), 130)
    S['RWA'] = (tech(2.8), ('Knowledge Economy', 'Bilgi Ekonomisi'), ('Invest in skills and services.', 'Becerilere ve hizmetlere yatırım yapın.'), 110)
    S['COD'] = (dev_gain(15), ('Great Lakes and Great River', 'Büyük Göller ve Büyük Nehir'), ('Build roads and power to unlock mineral wealth.', 'Maden zenginliğini harekete geçirmek için yol ve enerji kurun.'), 130)
    S['GAB'] = (build(2, building='sawmill'), ('Forest Economy', 'Orman Ekonomisi'), ('Manage forests for lasting income.', 'Ormanları kalıcı gelir için yönetin.'), 100)
    S['GNQ'] = (treasury(120), ('Beyond Oil', 'Petrolün Ötesi'), ('Diversify the economy.', 'Ekonomiyi çeşitlendirin.'), 110)
    S['GHA'] = (stability(65, 12), ('Beacon of Stability', 'İstikrar Fenerı'), ('Keep stable government and grow trade.', 'İstikrarlı yönetimi sürdürün ve ticareti büyütün.'), 100)
    S['SEN'] = (build(2, building='port'), ('Atlantic Gateway of West Africa', 'Batı Afrika’nın Atlantik Kapısı'), ('Expand the port and rail corridor.', 'Liman ve demiryolu koridorunu genişletin.'), 100)
    S['MLI'] = (stability(55, 12), ('Order in the Sahel', 'Sahel’de Düzen'), ('Keep order and food security.', 'Düzeni ve gıda güvenliğini koruyun.'), 120)
    S['AGO'] = (build(3, building='port'), ('Beyond Oil', 'Petrolün Ötesi'), ('Diversify into farming and industry.', 'Tarıma ve sanayiye çeşitlenin.'), 110)
    S['ZWE'] = (build(3, building='farm'), ('Breadbasket Again', 'Yeniden Ekmek Sepeti'), ('Revive farming and exports.', 'Tarımı ve ihracatı canlandırın.'), 110)
    S['BWA'] = (treasury(200), ('Diamonds into Development', 'Elmasları Kalkınmaya Dönüştürmek'), ('Save and invest mineral income.', 'Maden gelirini biriktirin ve yatırıma çevirin.'), 100)
    S['NAM'] = (build(2, building='port'), ('Desert and Coast', 'Çöl ve Kıyı'), ('Develop ports, mining and tourism.', 'Limanları, madenciliği ve turizmi geliştirin.'), 110)
    S['MDG'] = (build(3, building='farm'), ('Island Continent', 'Ada Kıta'), ('Raise food output and roads.', 'Gıda üretimini ve yolları artırın.'), 120)
    S['PRI'] = (build(3, building='port'), ('Caribbean Gateway', 'Karayip Kapısı'), ('Grow ports and services.', 'Limanları ve hizmetleri büyütün.'), 100)
    S['CUB'] = (trade(3), ('Opening Trade Routes', 'Ticaret Yollarını Açmak'), ('Widen trade partnerships.', 'Ticaret ortaklıklarını genişletin.'), 110)
    S['HTI'] = (stability(55, 12), ('Order and Rebuilding', 'Düzen ve Yeniden İnşa'), ('Build basic order and services.', 'Temel düzeni ve hizmetleri kurun.'), 130)
    S['PAN'] = (build(3, building='canal'), ('Crossroads of the World', 'Dünyanın Kavşağı'), ('Expand canal and port trade.', 'Kanal ve liman ticaretini genişletin.'), 90)
    S['CRI'] = (stability(75, 16), ('Pura Vida', 'Huzurlu Yaşam'), ('Keep stability high without a standing army.', 'Daimi ordu olmadan istikrarı yüksek tutun.'), 100)
    S['VEN'] = (income_rank(60), ('Economic Recovery', 'Ekonomik Toparlanma'), ('Rebuild output and exports.', 'Üretimi ve ihracatı yeniden kurun.'), 120)
    S['GUY'] = (build(2, building='port'), ('Oil and Opportunity', 'Petrol ve Fırsat'), ('Turn new energy income into development.', 'Yeni enerji gelirini kalkınmaya dönüştürün.'), 110)
    S['BOL'] = (build(3, building='mine'), ('Highland Resources', 'Yayla Kaynakları'), ('Develop mining and transport.', 'Madenciliği ve ulaşımı geliştirin.'), 120)
    S['URY'] = (stability(75, 16), ('Southern Cone Stability', 'Güney Koni İstikrarı'), ('Keep stable institutions and open trade.', 'İstikrarlı kurumları ve açık ticareti sürdürün.'), 100)
    S['ECU'] = (build(3, building='port'), ('Pacific Exports', 'Pasifik İhracatı'), ('Expand ports and exports.', 'Limanları ve ihracatı genişletin.'), 110)
    S['FLK'] = (stability(75, 16), ('Remote Islands', 'Uzak Adalar'), ('Keep a stable, self-sufficient community.', 'İstikrarlı ve kendine yeterli bir toplum sürdürün.'), 100)
    S['TTO'] = (build(2, building='port'), ('Energy Island', 'Enerji Adası'), ('Grow energy and port industries.', 'Enerji ve liman sanayilerini geliştirin.'), 100)
    S['JAM'] = (trade(3), ('Island Trade', 'Ada Ticareti'), ('Grow tourism and shipping.', 'Turizmi ve denizciliği büyütün.'), 100)
    S['BHS'] = (trade(3), ('Island Services', 'Ada Hizmetleri'), ('Grow tourism and financial services.', 'Turizmi ve finansal hizmetleri büyütün.'), 100)
    return S

# generic name / why variants per goal kind
GEN = {
    'tech': [(('Learning and Technology', 'Öğrenme ve Teknoloji'), ('Invest in schools and research.', 'Okullara ve araştırmaya yatırım yapın.')),
             (('Closing the Technology Gap', 'Teknoloji Açığını Kapatmak'), ('Adopt modern methods in industry and administration.', 'Sanayide ve idarede modern yöntemleri benimseyin.'))],
    'dev': [(('Building the Provinces', 'Eyaletleri Geliştirmek'), ('Spread roads, markets and services.', 'Yolları, pazarları ve hizmetleri yaygınlaştırın.')),
            (('Balanced Development', 'Dengeli Kalkınma'), ('Raise living standards across the whole country.', 'Yaşam standardını ülkenin tamamında yükseltin.'))],
    'pop': [(('A Healthy Growing Population', 'Sağlıklı, Büyüyen Nüfus'), ('Support families with food, health care and safe towns.', 'Ailelere gıda, sağlık hizmeti ve güvenli kasabalar sağlayın.'))],
    'stab': [(('Steady Government', 'İstikrarlı Yönetim'), ('Keep order and public trust for three years.', 'Üç yıl boyunca düzeni ve kamu güvenini koruyun.'))],
    'peace': [(('Peace and Good Neighbourliness', 'Barış ve İyi Komşuluk'), ('Keep out of wars and settle disputes by diplomacy.', 'Savaşlardan uzak durun ve anlaşmazlıkları diplomasiyle çözün.'))],
    'trade': [(('Open for Business', 'Ticarete Açık'), ('Sign trade agreements with more partners.', 'Daha fazla ortakla ticaret anlaşmaları imzalayın.')),
              (('Wider Markets', 'Daha Geniş Pazarlar'), ('Find new customers for exports.', 'İhracat için yeni müşteriler bulun.'))],
    'treasury': [(('A Rainy-Day Fund', 'Kriz Fonu'), ('Build reserves to ride out bad years.', 'Kötü yıllara dayanmak için rezerv biriktirin.'))],
    'army': [(('Credible Defence', 'İnandırıcı Savunma'), ('Keep a defensive force that deters trouble.', 'Sorunları caydıran savunma gücü bulundurun.'))],
    'culture': [(('National Unity', 'Ulusal Birlik'), ('Keep provinces united by shared language and culture.', 'Eyaletleri ortak dil ve kültürle birleştirin.'))],
    'build': {
        'port': (('Doors to the Sea', 'Denize Açılan Kapılar'), ('Expand harbours for trade and fishing.', 'Ticaret ve balıkçılık için limanları genişletin.')),
        'farm': (('Food Security', 'Gıda Güvenliği'), ('Expand farms to feed a growing population.', 'Büyüyen nüfusu doyurmak için çiftlikleri artırın.')),
        'market': (('Markets for the Towns', 'Kasabalar İçin Pazarlar'), ('Build markets to connect producers and buyers.', 'Üretici ve alıcıyı buluşturan pazarlar kurun.')),
        'road': (('Roads to Everywhere', 'Her Yere Yol'), ('Link remote areas to the capital.', 'Uzak bölgeleri başkente bağlayın.')),
        'university': (('A Place to Learn', 'Öğrenme Yuvası'), ('Open universities for a skilled workforce.', 'Nitelikli iş gücü için üniversiteler açın.')),
        'hospital': (('Healthier Nation', 'Daha Sağlıklı Ulus'), ('Build hospitals and clinics.', 'Hastaneler ve klinikler inşa edin.')),
        'workshop': (('Workshops of the Nation', 'Ulusun Atölyeleri'), ('Add small industry and crafts.', 'Küçük sanayi ve zanaat ekleyin.')),
        'bank': (('Banking and Credit', 'Bankacılık ve Kredi'), ('Open banks to fund local business.', 'Yerel işletmeleri finanse etmek için bankalar açın.')),
        'tax_office': (('Capable Administration', 'Yetkin İdare'), ('Build tax offices and public administration.', 'Vergi daireleri ve kamu idaresi kurun.')),
        'barracks': (('Ready to Defend', 'Savunmaya Hazır'), ('Build barracks and training grounds.', 'Kışlalar ve eğitim sahaları kurun.')),
    },
}

def pick(lst, tag, salt):
    return lst[h(tag, salt) % len(lst)]

def auto_goals(tag, C):
    """C: context dict {rank, n_major, sub, nbrs (tags by income desc), anchors, allied, names}. Returns list of entries."""
    cal = CAL[tag]
    n = int(cal['n'])
    rk = C['rank']
    out = []
    sp = special().get(tag)
    # 1 economy
    goal = max(2, int(round(rk * 0.8)))
    if rk <= 10: goal = max(1, rk - 2)
    elif rk > 100: goal = rk - 20
    why = REGION_WHY.get(C['sub'], REGION_WHY['Southern Europe'])
    econ_names = [('Climbing the Ranks', 'Sıralamada Yükseliş'), ('Growing Economy', 'Büyüyen Ekonomi'), ('Economic Ambition', 'Ekonomik Hedef')]
    out.append(('econ', income_rank(goal), pick(econ_names, tag, 'e'), why, 120))
    # special flavour goal
    if sp:
        out.append(('special',) + sp)
    # pool of further goals, ordered by hash
    pool = []
    t0 = cal['tech']
    tl = round(min(4.7, t0 + (0.7 if t0 < 4 else 0.7)) * 10) / 10
    if t0 >= 4: tl = 4.7
    pool.append(('tech', tech(tl), 'tech', 120))
    pool.append(('dev', dev_gain(max(5, int(round(n * 1.6)))), 'dev', 120))
    pool.append(('pop', pop_at(int(round(cal['pop'] * 1.12 / 10.0) * 10)), 'pop', 120))
    pool.append(('stab', stability(65 + 5 * (h(tag, 's') % 3), 12), 'stab', 100))
    pool.append(('peace', peace(40 + 10 * (h(tag, 'p') % 5)), 'peace', 100))
    pool.append(('trade', trade(2 + (h(tag, 't') % 3) + (1 if rk < 80 else 0)), 'trade', 100))
    pool.append(('treasury', treasury(int(max(cal['gold'] * 2.2, cal['inc'] * 24) // 10 * 10 + 10)), 'treasury', 110))
    pool.append(('army', army(int(cal['army'] * 1.4) + 2 + h(tag, 'a') % 3), 'army', 100))
    if C.get('culture_share', 1.0) < 0.9:
        pool.append(('culture', culture(round(min(0.95, C['culture_share'] + 0.12), 2)), 'culture', 130))
    bk = ['port', 'farm', 'market', 'road', 'university', 'hospital', 'workshop', 'bank', 'tax_office', 'barracks']
    if not C['coastal']: bk.remove('port')
    b1 = bk[h(tag, 'b') % len(bk)]
    pool.append(('build', build(max(2, min(10, int(round(n * 0.9)) + 1)), building=b1), ('build', b1), 110))
    pool.sort(key=lambda x: h(tag, x[0]))
    # alliance with a neighbour / regional anchor
    tgt = None
    for cand in C['nbrs'] + C['anchors']:
        if cand != tag and cand not in C['allied'] and cand in C['names']:
            tgt = cand
            break
    if tgt:
        nm = C['names'][tgt]
        out.append(('ally', ally(tgt), ('Friends Close By', 'Yakın Dostluk'),
                    ('Closer ties with %s would improve regional security.' % nm[0], '%s ile yakın bağlar bölgesel güvenliği artırır.' % nm[1]), 90))
    for p in pool:
        if len(out) >= 4 + (1 if n >= 8 else 0):
            break
        kind = p[0]
        if kind == 'build':
            nm, wy = GEN['build'][p[2][1]]
        else:
            nm, wy = pick(GEN[kind], tag, kind)
        out.append((kind, p[1], nm, wy, p[3]))
    return out[:5]
