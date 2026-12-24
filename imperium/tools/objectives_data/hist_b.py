"""Historical goals, part B: fall_of_constantinople, early_modern, westphalia."""
from lib import *

def fall_of_constantinople():
    D = {}
    D['OTT'] = [
        ('city', capital_of('tur_constantinople'), ('The Conquest of Constantinople', 'İstanbul’un Fethi'), ('Mehmed II laid siege to the city in April 1453 and took it on 29 May.', 'II. Mehmed Nisan 1453’te şehri kuşattı ve 29 Mayıs’ta aldı.'), 4, 'historical'),
        ('balkans', own(['srb_serbia', 'bih_bosnia_and_herz', 'grc_morea', 'alb_albania'], 2), ('Into the Balkans', 'Balkanlar’a Doğru'), ('Mehmed II conquered Serbia (1459), the Morea (1460) and Bosnia (1463).', 'II. Mehmed Sırbistan’ı (1459), Mora’yı (1460) ve Bosna’yı (1463) fethetti.'), 60, 'historical'),
        ('trebizond', own(['tur_pontus'], 1), ('End of Trebizond', 'Trabzon’un Sonu'), ('Trebizond fell to the Ottomans in 1461.', 'Trabzon 1461’de Osmanlılara geçti.'), 36, 'historical'),
        ('karaman', own(['tur_central_anatolia', 'tur_cilicia'], 2), ('Unify Anatolia', 'Anadolu’yu Birleştirmek'), ('Subdue the Karamanid emirate.', 'Karamanoğulları beyliğini boyunduruk altına alın.'), 60, 'historical'),
        ('navy', navy(5), ('Ottoman Fleet', 'Osmanlı Donanması'), ('Build a fleet to take the sea.', 'Denizlere hâkim olmak için donanma kurun.'), 40, 'challenge')]
    D['BYZ'] = [
        ('survive', survive(8), ('Withstand the Siege', 'Kuşatmaya Dayanmak'), ('Hold out through the siege of 1453.', '1453 kuşatmasına dayanın.'), 8, 'historical'),
        ('capital', capital_of('tur_constantinople'), ('The City Stands', 'Şehir Ayakta'), ('Keep Constantinople under Emperor Constantine XI.', 'XI. Konstantinos yönetiminde Konstantinopolis’i koruyun.'), 12, 'historical'),
        ('west', allies(2), ('Appeal to the West', 'Batı’ya Çağrı'), ('Seek help from Venice, Genoa, the Pope and Hungary.', 'Venedik, Cenova, Papa ve Macaristan’dan yardım isteyin.'), 4, 'historical'),
        ('morea', own(['grc_morea'], 1), ('Despotate of the Morea', 'Mora Despotluğu'), ('The emperor’s brothers held the Morea.', 'İmparatorun kardeşleri Mora’yı elinde tutuyordu.'), 24, 'historical')]
    D['VEN'] = [
        ('aid', ally('BYZ'), ('Aid to Byzantium', 'Bizans’a Yardım'), ('Venice debated sending a fleet to relieve the city.', 'Venedik şehri kurtarmak için donanma göndermeyi tartıştı.'), 4, 'historical'),
        ('trade', trade(6), ('Levant Trade', 'Levant Ticareti'), ('Keep trade routes open despite Ottoman power.', 'Osmanlı gücüne rağmen ticaret yollarını açık tutun.'), 80, 'challenge'),
        ('income', income_rank(6), ('Queen of the Seas', 'Denizlerin Kraliçesi'), ('Remain a leading commercial power.', 'Önde gelen bir ticaret gücü olarak kalın.'), 100, 'challenge')]
    D['GEN'] = [
        ('galata', trade(4), ('Galata and Chios', 'Galata ve Sakız'), ('Genoese colonies carried Black Sea trade.', 'Cenova kolonileri Karadeniz ticaretini taşıyordu.'), 60, 'historical'),
        ('income', income_rank(8), ('Bank of Saint George', 'Aziz Georgios Bankası'), ('Keep Genoese finance strong.', 'Cenova finansını güçlü tutun.'), 100, 'challenge'),
        ('peace', peace(30), ('Neutral Diplomacy', 'Tarafsız Diplomasi'), ('Stay out of costly wars.', 'Maliyetli savaşlardan uzak durun.'), 80, 'challenge')]
    D['HUN'] = [
        ('hunyadi', wars(1), ('Hunyadi’s Defence', 'Hunyadi’nin Savunması'), ('John Hunyadi held the Danube frontier; Belgrade 1456.', 'János Hunyadi Tuna sınırını savundu; Belgrad 1456.'), 20, 'historical'),
        ('mathias', income_rank(6), ('Mathias Corvinus', 'Mátyás Corvinus'), ('Mathias built a strong state and army from 1458.', 'Mátyás 1458’den itibaren güçlü bir devlet ve ordu kurdu.'), 80, 'historical'),
        ('army', army_rank(4), ('The Black Army', 'Kara Ordu'), ('Maintain a standing army.', 'Daimi bir ordu bulundurun.'), 80, 'historical')]
    D['MAM'] = [
        ('egypt', own_all(['egy_cairo', 'egy_delta', 'egy_upper_egypt']), ('Sultanate of Cairo', 'Kahire Sultanlığı'), ('Keep Egypt.', 'Mısır’ı elinizde tutun.'), 40, 'historical'),
        ('syria', own(['syr_damascus', 'syr_aleppo'], 2), ('Protector of the Holy Cities', 'Kutsal Şehirlerin Hamisi'), ('Hold Syria and the pilgrimage routes.', 'Suriye’yi ve hac yollarını elinizde tutun.'), 80, 'historical'),
        ('qaitbay', stability(60, 12), ('Reign of Qaitbay', 'Kayıtbay Dönemi'), ('Keep the sultanate stable.', 'Sultanlığı istikrarlı tutun.'), 100, 'historical')]
    D['FRA'] = [
        ('guyenne', own(['fra_aquitaine'], 1), ('End of the Hundred Years War', 'Yüzyıl Savaşı’nın Sonu'), ('Charles VII took Guyenne after Castillon (July 1453).', 'VII. Charles Castillon’dan (Temmuz 1453) sonra Guyenne’i aldı.'), 6, 'historical'),
        ('domain', provs(12), ('The Royal Army', 'Kraliyet Ordusu'), ('Rebuild royal power after the war.', 'Savaştan sonra kraliyet gücünü yeniden kurun.'), 80, 'historical'),
        ('burgundy', stability(60, 12), ('Curb Burgundy', 'Burgonya’yı Sınırlamak'), ('Keep the great vassals in check.', 'Büyük vasalları denetim altında tutun.'), 100, 'challenge')]
    D['ENG'] = [
        ('calais', wars(1), ('Last Foothold in France', 'Fransa’daki Son Dayanak'), ('After Castillon only Calais remained English.', 'Castillon’dan sonra yalnızca Calais İngiliz kaldı.'), 8, 'historical'),
        ('roses', stability(55, 12), ('Wars of the Roses', 'Güller Savaşı'), ('Avoid the civil war that began in 1455.', '1455’te başlayan iç savaştan kaçının.'), 60, 'historical'),
        ('income', income_rank(10), ('Wool Trade', 'Yün Ticareti'), ('Rebuild finances.', 'Maliyeyi yeniden kurun.'), 100, 'challenge')]
    D['HRE'] = [
        ('stab', stability(60, 12), ('Order in the Empire', 'İmparatorlukta Düzen'), ('Frederick III kept the dynasty on the throne for decades.', 'III. Friedrich hanedanı onlarca yıl tahtta tuttu.'), 80, 'historical'),
        ('hab', allies(2), ('Habsburg Marriages', 'Habsburg Evlilikleri'), ('Bind powers to the Habsburgs.', 'Güçleri Habsburglara bağlayın.'), 100, 'historical'),
        ('income', income_rank(4), ('Imperial Cities', 'İmparatorluk Şehirleri'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge')]
    D['MOS'] = [
        ('gather', provs(8), ('Gathering the Russian Lands', 'Rus Topraklarını Toplamak'), ('Ivan III expanded Muscovy.', 'III. İvan Moskova’yı genişletti.'), 120, 'historical'),
        ('nov', own(['rus_novgorod'], 1), ('Annex Novgorod', 'Novgorod’u Katmak'), ('Novgorod was absorbed in 1478.', 'Novgorod 1478’de ilhak edildi.'), 100, 'historical'),
        ('horde', wars(1), ('Standing on the Ugra', 'Ugra Nehri’nde Duruş'), ('End the Tatar yoke.', 'Tatar boyunduruğuna son verin.'), 120, 'historical')]
    D['POL'] = [
        ('prus', own(['pol_pomerania'], 1), ('Thirteen Years’ War', 'On Üç Yıl Savaşı'), ('Poland fought the Teutonic Order from 1454 and won Royal Prussia.', 'Polonya 1454’ten itibaren Töton Şövalyeleriyle savaştı ve Kraliyet Prusyası’nı kazandı.'), 60, 'historical'),
        ('lit', ally('LIT'), ('Union with Lithuania', 'Litvanya ile Birlik'), ('Keep the Jagiellonian union.', 'Jagiellon birliğini sürdürün.'), 40, 'historical'),
        ('income', income_rank(10), ('Grain and the Vistula', 'Tahıl ve Vistül'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['ARA'] = [
        ('naples', own(['ita_campania', 'ita_apulia', 'ita_sicily'], 2), ('Alfonso’s Mediterranean', 'Alfonso’nun Akdenizi'), ('Alfonso V took Naples in 1442.', 'V. Alfonso 1442’de Napoli’yi aldı.'), 40, 'historical'),
        ('navy', navy(4), ('Fleet of Aragon', 'Aragon Donanması'), ('Keep sea power.', 'Deniz gücünü koruyun.'), 60, 'challenge'),
        ('income', income_rank(10), ('Merchants of Barcelona', 'Barselona Tüccarları'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['CAS'] = [
        ('granada', own(['esp_andalusia'], 1), ('Reconquista', 'Reconquista'), ('Press on against Granada (conquered 1492).', 'Gırnata’ya karşı sürdürün (1492’de fethedildi).'), 160, 'historical'),
        ('unity', ally('ARA'), ('Union with Aragon', 'Aragon ile Birlik'), ('Isabella and Ferdinand married in 1469.', 'Isabella ve Ferdinand 1469’da evlendi.'), 60, 'historical'),
        ('stab', stability(55, 12), ('Order under the Crown', 'Taç Altında Düzen'), ('Master the nobility.', 'Soyluları kontrol altına alın.'), 80, 'challenge')]
    D['MNG'] = [
        ('stab', stability(65, 12), ('Order of the Mandate', 'Cennetin Mandası Düzeni'), ('Keep the empire stable on the northern frontier.', 'Kuzey sınırında imparatorluğu istikrarlı tutun.'), 100, 'historical'),
        ('oirat', army_rank(3), ('Tumu Crisis', 'Tumu Bunalımı'), ('The Zhengtong Emperor was captured by the Oirats in 1449; keep a strong army.', 'Zhengtong İmparatoru 1449’da Oiratlarca esir alındı; güçlü bir ordu tutun.'), 40, 'historical'),
        ('income', income_rank(1), ('Largest Economy', 'En Büyük Ekonomi'), ('Remain the richest state.', 'En zengin devlet olarak kalın.'), 120, 'challenge')]
    D['TIM'] = [
        ('khorasan', provs(7), ('Timurid Heartland', 'Timur’un Anayurdu'), ('Abu Sa’id restored much of the empire after 1451.', 'Ebu Said 1451’den sonra imparatorluğun büyük bölümünü yeniden kurdu.'), 80, 'historical'),
        ('art', build(4, category='social'), ('Herat Renaissance', 'Herat Rönesansı'), ('Patronise learning and the arts.', 'Bilimi ve sanatları koruyun.'), 100, 'historical'),
        ('aq', wars(1), ('Rival Turkmen', 'Rakip Türkmenler'), ('Contest the Turkmen confederations.', 'Türkmen konfederasyonlarıyla mücadele edin.'), 100, 'challenge')]
    D['AQQ'] = [
        ('uzun', own(['irn_azerbaijan_persia'], 1), ('Uzun Hasan’s Rise', 'Uzun Hasan’ın Yükselişi'), ('Uzun Hasan beat the Kara Koyunlu in 1467 and built a large state.', 'Uzun Hasan 1467’de Karakoyunluları yenip büyük bir devlet kurdu.'), 80, 'historical'),
        ('ott', ally('GEO'), ('Alliance Against the Ottomans', 'Osmanlı’ya Karşı İttifak'), ('Uzun Hasan sought allies in Europe.', 'Uzun Hasan Avrupa’da müttefik aradı.'), 60, 'historical'),
        ('income', income_rank(12), ('Tabriz Trade', 'Tebriz Ticareti'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    return D

def early_modern():
    D = {}
    D['SPA'] = [
        ('empire', provs(25), ('The Empire on which the Sun Never Sets', 'Güneş Batmayan İmparatorluk'), ('Charles V united Castile, Aragon and Burgundy, and the New World.', 'V. Karl Kastilya, Aragon, Burgundy ve Yeni Dünya’yı birleştirdi.'), 100, 'historical'),
        ('mexico', own(['mex_oaxaca', 'mex_jalisco', 'mex_campeche'], 2), ('Conquest of Mexico', 'Meksika’nın Fethi'), ('Cortés took Tenochtitlan in 1521.', 'Cortés 1521’de Tenochtitlan’ı aldı.'), 16, 'historical'),
        ('peru', own(['per_loreto', 'ecu_ecuador'], 1), ('Conquest of Peru', 'Peru’nun Fethi'), ('Pizarro marched on the Inca in 1532.', 'Pizarro 1532’de İnkalar üzerine yürüdü.'), 60, 'historical'),
        ('france', wars(1), ('Habsburg–Valois Wars', 'Habsburg–Valois Savaşları'), ('Defeat France in Italy.', 'Fransa’yı İtalya’da yenin.'), 60, 'historical'),
        ('treasure', income_rank(1), ('Silver of the Indies', 'Hint Gümüşü'), ('Turn colonial wealth into income.', 'Sömürge servetini gelire çevirin.'), 140, 'challenge')]
    D['FRA'] = [
        ('italy', control(['ita_lombardy', 'ita_piedmont', 'ita_liguria'], 1), ('Italian Wars', 'İtalyan Savaşları'), ('Francis I fought for Milan, winning at Marignano in 1515 and losing at Pavia in 1525.', 'I. François Milano için savaştı; 1515’te Marignano’yu kazandı, 1525’te Pavia’yı kaybetti.'), 40, 'historical'),
        ('habsburg', wars(2), ('Rivalry with the Habsburgs', 'Habsburglarla Rekabet'), ('Contain Habsburg encirclement.', 'Habsburg kuşatmasını engelleyin.'), 80, 'historical'),
        ('turk', ally('OTT'), ('The Franco-Ottoman Alliance', 'Fransız-Osmanlı İttifakı'), ('Francis I sought Ottoman help against Charles V from 1536.', 'I. François 1536’dan itibaren V. Karl’a karşı Osmanlı yardımı aradı.'), 70, 'historical'),
        ('income', income_rank(3), ('Renaissance Court', 'Rönesans Sarayı'), ('Build royal finances.', 'Kraliyet maliyesini kurun.'), 100, 'challenge')]
    D['OTT'] = [
        ('rhodes', own(['grc_aegean_isles'], 1), ('Siege of Rhodes', 'Rodos Kuşatması'), ('Suleiman took Rhodes in 1522.', 'Süleyman 1522’de Rodos’u aldı.'), 12, 'historical'),
        ('hungary', own(['hun_transdanubia', 'hun_great_plain'], 1), ('Mohács and Hungary', 'Mohaç ve Macaristan'), ('Suleiman crushed Hungary at Mohács in 1526.', 'Süleyman 1526’da Mohaç’ta Macaristan’ı ezdi.'), 30, 'historical'),
        ('egypt', own_all(['egy_cairo', 'egy_delta', 'egy_upper_egypt']), ('Conquest of Egypt', 'Mısır’ın Fethi'), ('Selim I conquered Syria and Egypt in 1516–17.', 'I. Selim 1516–17’de Suriye ve Mısır’ı fethetti.'), 12, 'historical'),
        ('iraq', own(['irq_baghdad'], 1), ('Baghdad', 'Bağdat'), ('Suleiman took Baghdad in 1534.', 'Süleyman 1534’te Bağdat’ı aldı.'), 60, 'historical'),
        ('navy', navy(10), ('Mediterranean Fleet', 'Akdeniz Donanması'), ('Barbarossa won Preveza in 1538.', 'Barbaros 1538’de Preveze’yi kazandı.'), 80, 'historical')]
    D['SAF'] = [
        ('tabriz', own(['irn_azerbaijan_persia', 'irn_fars', 'irn_isfahan'], 3), ('Shah Ismail’s Empire', 'Şah İsmail’in İmparatorluğu'), ('Ismail I united Iran in the early 1500s.', 'I. İsmail 1500’lerin başında İran’ı birleştirdi.'), 40, 'historical'),
        ('chaldiran', wars(1), ('After Chaldiran', 'Çaldıran Sonrası'), ('The 1514 defeat by the Ottomans; hold your ground.', 'Osmanlılara karşı 1514 yenilgisi; mevzinizi koruyun.'), 60, 'historical'),
        ('income', income_rank(6), ('Silk Road Wealth', 'İpek Yolu Serveti'), ('Raise income from silk trade.', 'İpek ticaretinden geliri artırın.'), 120, 'challenge')]
    D['POR'] = [
        ('india', trade(5), ('Estado da India', 'Hint Devleti'), ('Portugal built a trading empire from Goa to Malacca.', 'Portekiz Goa’dan Malakka’ya uzanan bir ticaret imparatorluğu kurdu.'), 80, 'historical'),
        ('navy', navy(8), ('Caravels and Carracks', 'Karavelalar ve Karakalar'), ('Keep the ocean fleet.', 'Okyanus filosunu koruyun.'), 80, 'historical'),
        ('income', income_rank(5), ('Spice Wealth', 'Baharat Serveti'), ('Turn the spice trade into income.', 'Baharat ticaretini gelire çevirin.'), 100, 'historical')]
    D['ENG'] = [
        ('church', stability(55, 12), ('The Break with Rome', 'Roma ile Kopuş'), ('Henry VIII separated the English church from Rome in the 1530s.', 'VIII. Henry 1530’larda İngiliz kilisesini Roma’dan ayırdı.'), 80, 'historical'),
        ('navy', navy(6), ('Wooden Walls', 'Tahta Duvarlar'), ('Henry VIII built a royal navy, among the first.', 'VIII. Henry en eski kraliyet donanmalarından birini kurdu.'), 80, 'historical'),
        ('france', own(['fra_picardy', 'fra_normandy'], 1), ('Boulogne', 'Boulogne'), ('Henry VIII took Boulogne in 1544.', 'VIII. Henry 1544’te Boulogne’u aldı.'), 100, 'historical'),
        ('income', income_rank(6), ('Tudor Finances', 'Tudor Maliyesi'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge')]
    D['AUS'] = [
        ('empire', ally('SPA'), ('Habsburg Marriages', 'Habsburg Evlilikleri'), ('Marriage alliances tied Austria to Spain, Hungary and Bohemia.', 'Evlilik ittifakları Avusturya’yı İspanya, Macaristan ve Bohemya’ya bağladı.'), 20, 'historical'),
        ('bohemia', own(['cze_bohemia', 'cze_moravia', 'hun_transdanubia'], 2), ('Crowns of Bohemia and Hungary', 'Bohemya ve Macaristan Tacı'), ('Ferdinand I inherited both crowns in 1526.', 'I. Ferdinand 1526’da her iki tacı da miras aldı.'), 40, 'historical'),
        ('turk', wars(1), ('Siege of Vienna', 'Viyana Kuşatması'), ('Withstand the Ottomans (1529).', 'Osmanlılara dayanın (1529).'), 40, 'historical')]
    D['MOS'] = [
        ('gather', provs(10), ('Gathering the Lands', 'Toprakları Toplamak'), ('Vasily III annexed Pskov (1510) and Smolensk (1514).', 'III. Vasili Pskov’u (1510) ve Smolensk’i (1514) ilhak etti.'), 60, 'historical'),
        ('smolensk', own(['rus_smolensk'], 1), ('Smolensk', 'Smolensk'), ('Hold Smolensk.', 'Smolensk’i elinizde tutun.'), 40, 'historical'),
        ('kazan', own(['rus_volga'], 1), ('Khanate of Kazan', 'Kazan Hanlığı'), ('Ivan IV took Kazan in 1552.', 'IV. İvan 1552’de Kazan’ı aldı.'), 130, 'historical')]
    D['POL'] = [
        ('union', stability(60, 12), ('Union of Lublin', 'Lublin Birliği'), ('Poland and Lithuania unite fully in 1569.', 'Polonya ve Litvanya 1569’da tam birleşti.'), 150, 'historical'),
        ('income', income_rank(7), ('Golden Age', 'Altın Çağ'), ('Grain exports make the Commonwealth rich.', 'Tahıl ihracatı Cumhuriyet’i zenginleştirir.'), 140, 'historical'),
        ('teu', own(['pol_pomerania'], 1), ('Prussian Homage', 'Prusya Biat’ı'), ('The Teutonic Order became a Polish fief in 1525.', 'Töton Şövalyeleri 1525’te Polonya fiefi oldu.'), 30, 'historical')]
    D['SWE'] = [
        ('independence', survive(60), ('Gustav Vasa’s Sweden', 'Gustav Vasa’nın İsveç’i'), ('Secure Swedish independence from Denmark.', 'İsveç’in Danimarka’dan bağımsızlığını güvenceye alın.'), 60, 'historical'),
        ('reform', stability(60, 12), ('Reformation', 'Reform'), ('Introduce Lutheran reform.', 'Lutherci reformu uygulayın.'), 80, 'historical'),
        ('baltic', own(['est_estonia'], 1), ('Baltic Foothold', 'Baltık’ta Dayanak'), ('Sweden took Reval/Estonia in 1561.', 'İsveç 1561’de Reval/Estonya’yı aldı.'), 140, 'historical')]
    D['NLD'] = [
        ('trade', trade(6), ('Antwerp and Amsterdam', 'Anvers ve Amsterdam'), ('The Low Countries were among the richest regions.', 'Alçak Ülkeler en zengin bölgelerden biriydi.'), 80, 'historical'),
        ('income', income_rank(6), ('Wealth of the Netherlands', 'Hollanda’nın Serveti'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge'),
        ('revolt', stability(55, 12), ('Keep the Peace', 'Barışı Korumak'), ('Avoid the revolt that began in 1566.', '1566’da başlayan isyandan kaçının.'), 100, 'historical')]
    D['VEN'] = [
        ('trade', trade(6), ('Levant Trade', 'Levant Ticareti'), ('Hold Venetian trade with the East.', 'Doğu ile Venedik ticaretini koruyun.'), 80, 'historical'),
        ('cambrai', survive(40), ('League of Cambrai', 'Cambrai Birliği'), ('Survive the great coalition of 1508–10.', '1508–10 büyük koalisyonuna dayanın.'), 40, 'historical'),
        ('income', income_rank(8), ('Serenissima', 'Serenissima'), ('Keep Venice rich.', 'Venedik’i zengin tutun.'), 120, 'challenge')]
    D['CHN'] = [
        ('stab', stability(65, 12), ('Mandate of Heaven', 'Cennetin Mandası'), ('The Ming court faced pirates and steppe raiders.', 'Ming sarayı korsanlar ve bozkır akıncılarıyla karşılaştı.'), 120, 'historical'),
        ('income', income_rank(1), ('Largest Economy', 'En Büyük Ekonomi'), ('Silver and trade fill the treasury.', 'Gümüş ve ticaret hazineyi doldurur.'), 140, 'challenge'),
        ('wall', build(6, category='military'), ('The Great Wall', 'Çin Seddi'), ('Strengthen the northern defences.', 'Kuzey savunmalarını güçlendirin.'), 100, 'historical')]
    D['ASH'] = [
        ('unify', provs(3), ('Warring States Era', 'Sengoku Dönemi'), ('Japan was split among warring lords.', 'Japonya savaşan beyler arasında bölünmüştü.'), 100, 'historical'),
        ('income', income_rank(10), ('Rich Rice Lands', 'Zengin Pirinç Toprakları'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge'),
        ('guns', tech(2.5), ('Matchlock Revolution', 'Fitilli Tüfek Devrimi'), ('Adopt firearms (introduced 1543).', 'Ateşli silahları benimseyin (1543’te tanıtıldı).'), 100, 'historical')]
    D['INC'] = [
        ('survive', survive(40), ('Empire of the Four Quarters', 'Dört Yönün İmparatorluğu'), ('Survive until 1530, before Pizarro.', 'Pizarro’dan önce 1530’a dek ayakta kalın.'), 40, 'historical'),
        ('roads', build(5, category='infrastructure'), ('Royal Roads', 'Kraliyet Yolları'), ('Maintain the road network.', 'Yol ağını sürdürün.'), 60, 'historical'),
        ('stab', stability(65, 12), ('Avoid the Civil War', 'İç Savaştan Kaçınmak'), ('The Inca civil war began about 1529.', 'İnka iç savaşı yaklaşık 1529’da başladı.'), 40, 'historical')]
    return D

def westphalia():
    D = {}
    D['SWE'] = [
        ('baltic', own(['est_estonia', 'lva_latvia', 'fin_south_finland'], 3), ('Dominium Maris Baltici', 'Baltık Hâkimiyeti'), ('Sweden aimed to dominate the Baltic after the Thirty Years War.', 'İsveç Otuz Yıl Savaşları sonrası Baltık’a hâkim olmayı hedefledi.'), 40, 'historical'),
        ('peace', stability(60, 12), ('Peace of Westphalia', 'Vestfalya Barışı'), ('Hold the gains of 1648.', '1648 kazanımlarını koruyun.'), 40, 'historical'),
        ('denmark', wars(1), ('Charles X’s Wars', 'X. Karl’ın Savaşları'), ('Swedish armies crossed the frozen belts in 1658.', 'İsveç orduları 1658’de donmuş Beltleri geçti.'), 60, 'historical'),
        ('income', income_rank(8), ('Iron and Copper', 'Demir ve Bakır'), ('Raise income from mines.', 'Madenlerden geliri artırın.'), 100, 'challenge')]
    D['FRA'] = [
        ('fronde', stability(60, 12), ('Survive the Fronde', 'Fronde İsyanı’nı Atlatmak'), ('The Fronde (1648–53) challenged royal power.', 'Fronde (1648–53) kraliyet gücüne meydan okudu.'), 24, 'historical'),
        ('spain', wars(1), ('War with Spain', 'İspanya ile Savaş'), ('Win the war ended by the Peace of the Pyrenees (1659).', '1659 Pireneler Barışı ile biten savaşı kazanın.'), 40, 'historical'),
        ('alsace', own(['fra_alsace', 'fra_lorraine'], 1), ('Alsace and Lorraine', 'Alsas ve Loren'), ('France held Alsace after 1648.', 'Fransa 1648’den sonra Alsas’a sahipti.'), 40, 'historical'),
        ('income', income_rank(2), ('Rise of Louis XIV', 'XIV. Louis’nin Yükselişi'), ('Build France into the leading power.', 'Fransa’yı önde gelen güç yapın.'), 120, 'historical')]
    D['SPA'] = [
        ('portugal', own(['prt_north_portugal', 'prt_south_portugal'], 2), ('Recover Portugal', 'Portekiz’i Geri Almak'), ('Portugal revolted in 1640; Spain tried to regain it.', 'Portekiz 1640’ta isyan etti; İspanya onu geri almaya çalıştı.'), 100, 'historical'),
        ('catalonia', own(['esp_catalonia'], 1), ('Catalan Revolt', 'Katalan İsyanı'), ('Hold Catalonia, in revolt 1640–52.', '1640–52’de isyanda olan Katalonya’yı elinizde tutun.'), 40, 'historical'),
        ('netherlands', stability(55, 12), ('Peace with the Dutch', 'Hollanda ile Barış'), ('The Peace of Münster (1648) recognised the Dutch Republic.', 'Münster Barışı (1648) Hollanda Cumhuriyeti’ni tanıdı.'), 12, 'historical'),
        ('income', income_rank(3), ('Silver Fleets', 'Gümüş Filoları'), ('Keep the treasure fleets sailing.', 'Hazine filolarını yola devam ettirin.'), 120, 'challenge')]
    D['NLD'] = [
        ('indep', survive(30), ('Peace of Münster', 'Münster Barışı'), ('The Dutch Republic gained recognition in 1648.', 'Hollanda Cumhuriyeti 1648’de tanındı.'), 30, 'historical'),
        ('trade', trade(8), ('Golden Age', 'Altın Çağ'), ('Dutch trade spans the world.', 'Hollanda ticareti dünyayı kaplar.'), 80, 'historical'),
        ('navy', navy(10), ('Anglo-Dutch Wars', 'İngiliz-Hollanda Savaşları'), ('Hold the seas against England.', 'İngiltere’ye karşı denizleri koruyun.'), 20, 'historical'),
        ('income', income_rank(3), ('Amsterdam Exchange', 'Amsterdam Borsası'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['ENG'] = [
        ('commonwealth', stability(55, 12), ('The Commonwealth', 'Cumhuriyet Dönemi'), ('England is a republic after Charles I’s execution in 1649.', 'İngiltere I. Charles’ın 1649’daki idamından sonra cumhuriyettir.'), 40, 'historical'),
        ('navy', navy(8), ('Navigation Acts', 'Seyrüsefer Yasaları'), ('Build the navy to contest Dutch trade.', 'Hollanda ticaretine karşı donanma kurun.'), 40, 'historical'),
        ('ireland', own(['irl_leinster', 'irl_munster', 'irl_connacht'], 2), ('Cromwell in Ireland', 'Cromwell İrlanda’da'), ('Cromwell conquered Ireland in 1649–53.', 'Cromwell 1649–53’te İrlanda’yı fethetti.'), 16, 'historical'),
        ('income', income_rank(6), ('Merchant Wealth', 'Tüccar Serveti'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['HAB'] = [
        ('empire', stability(60, 12), ('The Emperor and the Estates', 'İmparator ve Meclisler'), ('Westphalia limited imperial power; restore Habsburg strength at home.', 'Vestfalya imparatorluk gücünü sınırladı; Habsburg gücünü ülke içinde yeniden kurun.'), 60, 'historical'),
        ('turk', wars(1), ('Against the Turks', 'Türklere Karşı'), ('Win the war ended by the 1664 Vasvár truce.', '1664 Vasvar ateşkesiyle biten savaşı kazanın.'), 60, 'historical'),
        ('hungary', own(['hun_transdanubia'], 1), ('Royal Hungary', 'Kraliyet Macaristanı'), ('Hold the Habsburg part of Hungary.', 'Macaristan’ın Habsburg bölümünü elinizde tutun.'), 100, 'historical')]
    D['OTT'] = [
        ('crete', own(['grc_crete'], 1), ('War for Crete', 'Girit Savaşı'), ('The Ottomans fought for Crete from 1645; Candia fell in 1669.', 'Osmanlılar 1645’ten itibaren Girit için savaştı; Kandiye 1669’da düştü.'), 90, 'historical'),
        ('koprulu', stability(60, 12), ('Köprülü Revival', 'Köprülü Canlanması'), ('The Köprülü viziers restored order after 1656.', 'Köprülü vezirler 1656’dan sonra düzeni yeniden kurdu.'), 40, 'historical'),
        ('hungary', own(['hun_great_plain'], 1), ('Eyalet of Hungary', 'Macaristan Eyaleti'), ('Expand in Hungary.', 'Macaristan’da genişleyin.'), 100, 'historical')]
    D['POL'] = [
        ('deluge', survive(40), ('Cossack Uprising and the Deluge', 'Kazak İsyanı ve Tufan'), ('Poland-Lithuania faced the 1648 uprising and 1655 Swedish invasion.', 'Polonya-Litvanya 1648 ayaklanması ve 1655 İsveç istilasıyla karşılaştı.'), 40, 'historical'),
        ('hetman', own(['ukr_kyiv', 'ukr_podolia'], 1), ('Hold Ukraine', 'Ukrayna’yı Elde Tutmak'), ('Keep the eastern provinces.', 'Doğu eyaletlerini elinizde tutun.'), 60, 'historical'),
        ('income', income_rank(8), ('Grain Exports', 'Tahıl İhracatı'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['RUS'] = [
        ('ukraine', own(['ukr_sloboda', 'ukr_kyiv'], 1), ('Pereyaslav', 'Pereyaslav'), ('The 1654 agreement tied the Cossack Hetmanate to the tsar.', '1654 anlaşması Kazak Hetmanlığı’nı çara bağladı.'), 20, 'historical'),
        ('smolensk', own(['rus_smolensk'], 1), ('Recover Smolensk', 'Smolensk’i Geri Almak'), ('Russia regained Smolensk in 1654.', 'Rusya 1654’te Smolensk’i geri aldı.'), 20, 'historical'),
        ('siberia', provs(14), ('Siberian Frontier', 'Sibirya Sınırı'), ('Cossacks pushed to the Pacific.', 'Kazaklar Pasifik’e ilerledi.'), 100, 'historical')]
    D['QNG'] = [
        ('conquest', own(['chn_sichuan', 'chn_hunan', 'chn_yunnan'], 2), ('Conquest of China', 'Çin’in Fethi'), ('The Qing took Beijing in 1644 and conquered the south by the 1660s.', 'Qing 1644’te Pekin’i aldı ve 1660’lara kadar güneyi fethetti.'), 60, 'historical'),
        ('ming', destroy('SMG'), ('End of the Southern Ming', 'Güney Ming’in Sonu'), ('Eliminate the last Ming claimants.', 'Son Ming hak iddiacılarını ortadan kaldırın.'), 60, 'historical'),
        ('stab', stability(60, 12), ('Order under the Queue', 'Düzen'), ('Settle the conquered provinces.', 'Fethedilen eyaletleri yatıştırın.'), 80, 'challenge')]
    D['MUG'] = [
        ('shah', income_rank(2), ('Shah Jahan’s Empire', 'Şah Cihan’ın İmparatorluğu'), ('Mughal India was among the world’s richest states.', 'Babür Hindistanı dünyanın en zengin devletlerinden biriydi.'), 80, 'historical'),
        ('deccan', own(['ind_maharashtra', 'ind_karnataka'], 1), ('Deccan Campaigns', 'Dekkan Seferleri'), ('Press south against Bijapur and Golconda.', 'Bicapur ve Golkonda’ya karşı güneye ilerleyin.'), 100, 'historical'),
        ('build', build(5, category='social'), ('Monuments', 'Anıtlar'), ('Patronise great works.', 'Büyük yapıları himaye edin.'), 80, 'historical')]
    D['SAF'] = [
        ('abbas', stability(65, 12), ('Abbas II', 'II. Abbas'), ('Keep the Safavid state stable.', 'Safevi devletini istikrarlı tutun.'), 80, 'historical'),
        ('kandahar', wars(1), ('Recover Kandahar', 'Kandahar’ı Geri Almak'), ('Shah Abbas II retook Kandahar in 1649.', 'Şah II. Abbas 1649’da Kandahar’ı geri aldı.'), 16, 'historical'),
        ('trade', trade(5), ('Silk Exports', 'İpek İhracatı'), ('Trade with the Dutch and English.', 'Hollandalılar ve İngilizlerle ticaret yapın.'), 80, 'challenge')]
    D['DEN'] = [
        ('sound', own(['dnk_zealand'], 1), ('Hold the Sound', 'Boğaz’ı Elde Tutmak'), ('Denmark’s toll on the Sound funded the state.', 'Danimarka’nın Boğaz geçiş vergisi devleti finanse etti.'), 60, 'historical'),
        ('swede', wars(1), ('Rivalry with Sweden', 'İsveç ile Rekabet'), ('Deal with Swedish power; Denmark lost provinces in 1645 and 1658.', 'İsveç gücüyle başa çıkın; Danimarka 1645 ve 1658’de eyalet kaybetti.'), 60, 'historical'),
        ('income', income_rank(10), ('Toll Revenue', 'Geçiş Geliri'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    return D
