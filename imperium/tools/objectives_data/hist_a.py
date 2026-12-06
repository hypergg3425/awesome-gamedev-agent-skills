"""Historical goals, part A: medieval_europe, third_crusade, hundred_years_war. kind 'historical' = aim documented in the sources
of the period; 'challenge' = gameplay goal. Entry = (id, spec, (name en, tr), (why en, tr), by_turn[, kind])."""
from lib import *

def medieval_europe():
    D = {}
    D['ENG'] = [
        ('hold', own(['gbr_home_counties', 'gbr_wessex', 'gbr_east_anglia', 'gbr_midlands', 'gbr_northumbria'], 5), ('Defend the Crown', 'Tacı Savunmak'), ('Harold Godwinson must keep all of England against Norse and Norman claimants.', 'Harold Godwinson, İngiltere’nin tamamını İskandinav ve Norman hak iddiacılarına karşı elinde tutmalıdır.'), 12, 'historical'),
        ('wars', wars(2), ('Stamford Bridge and Hastings', 'Stamford Bridge ve Hastings'), ('Two invasions threatened England in 1066; win the wars.', '1066’da İngiltere iki istilayla tehdit edildi; savaşları kazanın.'), 8, 'historical'),
        ('survive', survive(120), ('A Lasting Dynasty', 'Kalıcı Bir Hanedan'), ('Still rule England thirty years on.', 'Otuz yıl sonra hâlâ İngiltere’ye hükmedin.'), 120, 'challenge'),
        ('cities', build(5, category='economic'), ('Prosperous Shires', 'Zengin Kontluklar'), ('Raise the economy of the English shires.', 'İngiliz kontluklarının ekonomisini yükseltin.'), 80, 'challenge')]
    D['NRM'] = [
        ('crown', own(['gbr_home_counties', 'gbr_wessex'], 2), ('The Conquest of England', 'İngiltere’nin Fethi'), ('William of Normandy claims the English crown: take London and Wessex.', 'Normandiyalı William İngiliz tacını talep eder: Londra ve Wessex’i alın.'), 8, 'historical'),
        ('all', own(['gbr_home_counties', 'gbr_wessex', 'gbr_east_anglia', 'gbr_midlands', 'gbr_northumbria'], 5), ('The Harrying of the North', 'Kuzey’in Yıkımı'), ('Subdue all English regions, as William did by about 1070.', 'William’ın 1070 dolaylarında yaptığı gibi tüm İngiliz bölgelerini boyunduruk altına alın.'), 40, 'historical'),
        ('domesday', income_rank(20), ('A Rich Kingdom', 'Zengin Bir Krallık'), ('The Domesday survey of 1086 recorded England’s wealth; match it with income.', '1086 Domesday sayımı İngiltere’nin servetini kaydetti; gelirle buna denk olun.'), 80, 'historical'),
        ('stab', stability(60, 12), ('Order after Conquest', 'Fetihten Sonra Düzen'), ('Keep order in a conquered land.', 'Fethedilmiş bir ülkede düzeni koruyun.'), 100, 'challenge')]
    D['NOR'] = [
        ('north', control(['gbr_northumbria'], 1), ('Hardrada’s Claim', 'Hardrada’nın İddiası'), ('Harald Hardrada invaded England in 1066 to claim the throne.', 'Harald Hardrada 1066’da tahtı talep etmek için İngiltere’yi işgal etti.'), 6, 'historical'),
        ('dens', allies(1), ('Northern Alliances', 'Kuzey İttifakları'), ('Secure an ally against Denmark.', 'Danimarka’ya karşı bir müttefik edinin.'), 20, 'challenge'),
        ('navy', navy(4), ('Longship Fleet', 'Uzun Gemi Filosu'), ('Keep a fleet to dominate the North Sea.', 'Kuzey Denizi’ne hâkim olmak için bir donanma bulundurun.'), 40, 'challenge')]
    D['HRE'] = [
        ('canossa', ally('PAP'), ('Canossa and Reconciliation', 'Canossa ve Barışma'), ('The Investiture Contest pitted Henry IV against the Pope; reach an alliance with Rome.', 'Piskopos Tayini Kavgası IV. Henry’yi Papa’ya karşı koydu; Roma ile ittifaka varın.'), 120, 'historical'),
        ('italy', control(['ita_lombardy', 'ita_emilia', 'ita_veneto', 'ita_tuscany'], 3), ('Kingdom of Italy', 'İtalya Krallığı'), ('Emperors held the Italian crown; control northern Italy.', 'İmparatorlar İtalya tacını taşırdı; kuzey İtalya’yı denetleyin.'), 100, 'historical'),
        ('stab', stability(60, 12), ('Order Against the Princes', 'Prenslere Karşı Düzen'), ('Keep the princes in line without civil war.', 'İç savaşa girmeden prensleri yola getirin.'), 80, 'challenge'),
        ('survive', survive(240), ('Concordat of Worms', 'Worms Konkordatosu'), ('Reach 1126 with the empire intact.', 'İmparatorluk bütün hâlde 1126’ya ulaşın.'), 240, 'historical')]
    D['FRA'] = [
        ('domain', own(['fra_ile_de_france', 'fra_picardy', 'fra_champagne', 'fra_loire'], 3), ('Capetian Domain', 'Kapet Toprakları'), ('The early Capetians had to secure the royal domain around Paris.', 'İlk Kapetler Paris çevresindeki kraliyet topraklarını güvenceye almak zorundaydı.'), 60, 'historical'),
        ('vassals', allies(2), ('Loyal Barons', 'Sadık Baronlar'), ('Bind powerful neighbours to the crown.', 'Güçlü komşuları tacın etrafında toplayın.'), 60, 'challenge'),
        ('crusade', prestige(200), ('Prestige of the Crown', 'Tacın Prestiji'), ('Raise the prestige of the monarchy.', 'Monarşinin prestijini yükseltin.'), 120, 'challenge')]
    D['PAP'] = [
        ('reform', prestige(250), ('Gregorian Reform', 'Gregoryen Reformu'), ('Pope Gregory VII asserted papal authority over bishops and princes.', 'VII. Gregorius papalık otoritesini piskoposlar ve prensler üzerinde ileri sürdü.'), 60, 'historical'),
        ('crusade', allies(3), ('Call to Arms', 'Silaha Çağrı'), ('Rally Christian powers; Urban II called the First Crusade in 1095.', 'Hıristiyan güçleri toplayın; II. Urbanus 1095’te Birinci Haçlı Seferi’ni çağırdı.'), 120, 'historical'),
        ('lands', own(['ita_lazio'], 1), ('Patrimony of Saint Peter', 'Aziz Petrus’un Mirası'), ('Keep Rome and the papal lands.', 'Roma’yı ve papalık topraklarını elinizde tutun.'), 240, 'historical')]
    D['BYZ'] = [
        ('survive', survive(100), ('Survive Manzikert', 'Malazgirt’ten Sağ Çıkmak'), ('After 1071 the empire lost Anatolia; keep Constantinople.', '1071’den sonra imparatorluk Anadolu’yu kaybetti; Konstantinopolis’i koruyun.'), 100, 'historical'),
        ('komnenos', own(['tur_aegean_anatolia', 'tur_bithynia', 'tur_constantinople', 'tur_eastern_thrace', 'tur_pontus'], 4), ('Komnenian Restoration', 'Komnenos Toparlanması'), ('Alexios I and his heirs recovered the coastlands of Anatolia.', 'I. Aleksios ve halefleri Anadolu kıyılarını geri aldı.'), 140, 'historical'),
        ('venice', ally('VEN'), ('The Golden Bull', 'Altın Ferman'), ('Alexios I bought Venetian naval help with trade privileges in 1082.', 'I. Aleksios 1082’de ticari imtiyazlarla Venedik donanma yardımı satın aldı.'), 50, 'historical'),
        ('army', army_rank(3), ('Tagmata Rebuilt', 'Yeniden Kurulan Tagmalar'), ('Rebuild the field army.', 'Sahra ordusunu yeniden kurun.'), 80, 'challenge')]
    D['SEL'] = [
        ('manzikert', own(['tur_central_anatolia'], 1), ('Victory at Manzikert', 'Malazgirt Zaferi'), ('Alp Arslan’s victory in 1071 opened Anatolia to Turkish settlement.', 'Alp Arslan’ın 1071 zaferi Anadolu’yu Türk yerleşimine açtı.'), 24, 'historical'),
        ('syria', own(['syr_aleppo', 'syr_damascus'], 2), ('Into Syria', 'Suriye’ye Doğru'), ('Seljuk forces took Syrian cities in the 1070s.', 'Selçuklu kuvvetleri 1070’lerde Suriye şehirlerini aldı.'), 40, 'historical'),
        ('income', income_rank(2), ('Sultanate at its Height', 'Zirvedeki Sultanlık'), ('Under Malik-Shah the sultanate was among the greatest powers.', 'Melikşah döneminde sultanlık büyük güçlerden biriydi.'), 80, 'historical')]
    D['FAT'] = [
        ('egypt', own_all(['egy_cairo', 'egy_delta', 'egy_upper_egypt']), ('Restoring Egypt', 'Mısır’ın Yeniden Düzeni'), ('Egypt suffered famine and mutiny in 1065–72; restore control of all Egypt.', 'Mısır 1065–72’de kıtlık ve isyan yaşadı; tüm Mısır’ın denetimini yeniden sağlayın.'), 30, 'historical'),
        ('syria', control(['isr_judea', 'isr_galilee', 'syr_damascus'], 2), ('Holding the Levant', 'Şam Bölgesini Elde Tutmak'), ('Keep the Fatimid coast of Syria and Palestine.', 'Suriye ve Filistin’in Fatımi kıyılarını elde tutun.'), 100, 'historical'),
        ('trade', trade(4), ('Red Sea Commerce', 'Kızıldeniz Ticareti'), ('Trade with India and the Mediterranean made Cairo rich.', 'Hindistan ve Akdeniz ile ticaret Kahire’yi zenginleştirdi.'), 80, 'historical')]
    D['CAS'] = [
        ('toledo', own(['esp_new_castile'], 1), ('The Fall of Toledo', 'Toledo’nun Düşüşü'), ('Alfonso VI conquered Toledo in 1085.', 'VI. Alfonso 1085’te Toledo’yu fethetti.'), 80, 'historical'),
        ('leon', own(['esp_old_castile', 'esp_asturias', 'esp_galicia'], 3), ('Crown of León and Castile', 'León ve Kastilya Tacı'), ('Unite the northwestern kingdoms.', 'Kuzeybatı krallıklarını birleştirin.'), 60, 'historical'),
        ('tribute', income_rank(30), ('Parias and Prosperity', 'Paria Haracı ve Refah'), ('Tribute from Muslim taifas funded Castile.', 'Müslüman taifalarının haracı Kastilya’yı finanse etti.'), 80, 'historical')]
    D['ALM'] = [
        ('zallaqa', own(['esp_andalusia'], 1), ('Sagrajas', 'Zallaka Zaferi'), ('The Almoravids crossed to Iberia and won at Sagrajas in 1086.', 'Murabıtlar İberya’ya geçti ve 1086’da Zallaka’da kazandı.'), 80, 'historical'),
        ('maghreb', own(['mar_fez', 'mar_marrakesh'], 2), ('Empire of the Maghreb', 'Mağrip İmparatorluğu'), ('Hold Morocco, the base of the movement.', 'Hareketin merkezi Fas’ı elinizde tutun.'), 40, 'historical'),
        ('stab', stability(65, 12), ('Piety and Order', 'Dindarlık ve Düzen'), ('Hold the empire together.', 'İmparatorluğu bir arada tutun.'), 100, 'challenge')]
    D['NIT'] = [
        ('sicily', own(['ita_sicily'], 1), ('Conquest of Sicily', 'Sicilya’nın Fethi'), ('Roger de Hauteville completed the conquest of Sicily by 1091.', 'Roger de Hauteville 1091’e kadar Sicilya’nın fethini tamamladı.'), 100, 'historical'),
        ('south', own(['ita_apulia', 'ita_calabria', 'ita_campania'], 3), ('Duchy of Apulia and Calabria', 'Apulia ve Kalabria Dükalığı'), ('Robert Guiscard built a state in southern Italy.', 'Robert Guiscard güney İtalya’da bir devlet kurdu.'), 60, 'historical'),
        ('ally', ally('PAP'), ('Papal Vassalage', 'Papalık Bağlılığı'), ('The Normans received their lands as papal fiefs in 1059.', 'Normanlar topraklarını 1059’da papalık fiefi olarak aldı.'), 40, 'historical')]
    D['VEN'] = [
        ('port', build(3, building='port'), ('Queen of the Adriatic', 'Adriyatik’in Kraliçesi'), ('Expand the harbours of the lagoon.', 'Lagünün limanlarını genişletin.'), 60, 'challenge'),
        ('byz', ally('BYZ'), ('Chrysobull of 1082', '1082 Altın Fermanı'), ('Win trade privileges in the Byzantine empire.', 'Bizans İmparatorluğu’nda ticari imtiyazlar kazanın.'), 50, 'historical'),
        ('income', income_rank(15), ('Merchant Republic', 'Tüccar Cumhuriyeti'), ('Rise through trade.', 'Ticaretle yükselin.'), 100, 'challenge')]
    D['DEN'] = [
        ('england', control(['gbr_east_anglia', 'gbr_northumbria'], 1), ('Echoes of Cnut', 'Knut’un Yankıları'), ('Sweyn II pressed Danish claims to England in the 1060s–70s.', 'II. Sweyn 1060–70’lerde Danimarka’nın İngiltere iddialarını ileri sürdü.'), 24, 'historical'),
        ('sea', navy(5), ('Mastery of the Baltic', 'Baltık’ta Hâkimiyet'), ('Keep a fleet to protect trade.', 'Ticareti korumak için bir donanma bulundurun.'), 60, 'challenge'),
        ('stab', stability(60, 12), ('Strong Monarchy', 'Güçlü Monarşi'), ('Secure the succession and the church.', 'Veraseti ve kiliseyi güvenceye alın.'), 100, 'challenge')]
    D['POL'] = [
        ('unite', provs(6), ('Piast Kingdom', 'Piast Krallığı'), ('Boleslaw II rebuilt Polish power in the 1070s.', 'II. Boleslav 1070’lerde Polonya gücünü yeniden kurdu.'), 80, 'historical'),
        ('hre', peace(40), ('Between Empire and Rus', 'İmparatorluk ile Rus Arasında'), ('Avoid ruinous wars with the neighbours.', 'Komşularla yıkıcı savaşlardan kaçının.'), 80, 'challenge'),
        ('church', build(3, category='social'), ('Christian Kingdom', 'Hıristiyan Krallık'), ('Found churches and schools.', 'Kiliseler ve okullar kurun.'), 100, 'challenge')]
    D['HUN'] = [
        ('croatia', own(['hrv_croatia'], 1), ('Kingdom of Croatia', 'Hırvatistan Krallığı'), ('Ladislas I and Coloman added Croatia to Hungary around 1091–1102.', 'I. László ve Kálmán 1091–1102 arasında Hırvatistan’ı Macaristan’a kattı.'), 120, 'historical'),
        ('stab', stability(60, 12), ('Christian Kingdom', 'Hıristiyan Krallık'), ('Consolidate the young kingdom.', 'Genç krallığı pekiştirin.'), 60, 'challenge'),
        ('trade', trade(3), ('Crossroads of Europe', 'Avrupa’nın Kavşağı'), ('Trade along the Danube.', 'Tuna boyunca ticaret yapın.'), 100, 'challenge')]
    return D

def third_crusade():
    D = {}
    D['AYY'] = [
        ('jerusalem', own(['isr_judea'], 1), ('Hold Jerusalem', 'Kudüs’ü Elde Tutmak'), ('Saladin took Jerusalem in October 1187; keep it through the crusade.', 'Selahaddin Kudüs’ü Ekim 1187’de aldı; haçlı seferi boyunca elde tutun.'), 20, 'historical'),
        ('coast', control(['isr_galilee', 'syr_damascus', 'egy_delta'], 3), ('Unity of Egypt and Syria', 'Mısır ve Suriye Birliği'), ('Saladin united Egypt and Syria; keep them united.', 'Selahaddin Mısır ve Suriye’yi birleştirdi; birlik halinde tutun.'), 40, 'historical'),
        ('mosul', ally('ZEN'), ('Bring in the Zengids', 'Zengilerle İttifak'), ('Saladin won over Mosul to join his cause.', 'Selahaddin Musul’u kendi davasına kazandı.'), 20, 'historical'),
        ('wars', wars(2), ('Defender of the Faith', 'İnancın Savunucusu'), ('Win the wars against the crusaders.', 'Haçlılara karşı savaşları kazanın.'), 20, 'challenge')]
    D['JER'] = [
        ('survive', survive(24), ('The Kingdom Endures', 'Krallık Ayakta Kalır'), ('After Hattin the kingdom clung to Tyre; survive until the crusade arrives.', 'Hattin’den sonra krallık Sur’a tutundu; haçlı seferi gelene dek ayakta kalın.'), 24, 'historical'),
        ('jer', own(['isr_judea'], 1), ('Recover Jerusalem', 'Kudüs’ü Geri Almak'), ('Retake the Holy City.', 'Kutsal şehri geri alın.'), 60, 'historical'),
        ('allies', allies(2), ('Aid from the West', 'Batı’dan Yardım'), ('Gain allies to rescue the crusader states.', 'Haçlı devletlerini kurtaracak müttefikler edinin.'), 20, 'challenge')]
    D['ENG'] = [
        ('crusade', own(['isr_galilee'], 1), ('Richard the Lionheart', 'Aslan Yürekli Richard'), ('Richard I joined the Third Crusade and took Acre in 1191.', 'I. Richard Üçüncü Haçlı Seferi’ne katıldı ve 1191’de Akka’yı aldı.'), 16, 'historical'),
        ('france', allies(1), ('Truce with Philip', 'Philip ile Ateşkes'), ('Richard and Philip II left together; keep France as a partner or avoid war.', 'Richard ile II. Philippe birlikte yola çıktı; Fransa ile ortak kalın ya da savaştan kaçının.'), 16, 'historical'),
        ('home', own(['gbr_home_counties', 'gbr_wessex', 'gbr_midlands'], 3), ('Keep the Realm', 'Krallığı Korumak'), ('Hold England while the king is abroad.', 'Kral yurtdışındayken İngiltere’yi elinizde tutun.'), 40, 'challenge'),
        ('treasury', treasury(2000), ('Saladin Tithe', 'Selahaddin Vergisi'), ('Raise funds for the crusade.', 'Haçlı seferi için kaynak toplayın.'), 12, 'historical')]
    D['FRA'] = [
        ('crusade', own(['isr_galilee'], 1), ('King Philip’s Crusade', 'Kral Philippe’in Seferi'), ('Philip II joined the siege of Acre in 1191.', 'II. Philippe 1191’de Akka kuşatmasına katıldı.'), 16, 'historical'),
        ('domain', own(['fra_normandy', 'fra_picardy'], 1), ('Expand the Royal Domain', 'Kraliyet Topraklarını Genişletmek'), ('Philip Augustus expanded the royal domain at Angevin expense.', 'II. Philippe Anjou hanedanı aleyhine kraliyet topraklarını genişletti.'), 80, 'historical'),
        ('income', income_rank(4), ('Wealth of the Capetians', 'Kapetlerin Serveti'), ('Raise royal income.', 'Kraliyet gelirini artırın.'), 80, 'challenge')]
    D['HRE'] = [
        ('crusade', own(['isr_galilee'], 1), ('Barbarossa’s Crusade', 'Barbarossa’nın Seferi'), ('Frederick I led a large army east in 1189 but drowned in 1190.', 'I. Friedrich 1189’da büyük bir orduyla doğuya yürüdü, 1190’da boğuldu.'), 16, 'historical'),
        ('italy', control(['ita_lombardy', 'ita_emilia', 'ita_tuscany'], 2), ('Imperial Italy', 'İmparatorluk İtalyası'), ('Keep the Italian lands against the Lombard League.', 'İtalya topraklarını Lombard Birliği’ne karşı elinizde tutun.'), 80, 'historical'),
        ('sicily', own(['ita_sicily'], 1), ('Hohenstaufen Sicily', 'Hohenstaufen Sicilyası'), ('Henry VI later claimed Sicily by marriage.', 'VI. Heinrich daha sonra evlilik yoluyla Sicilya’yı talep etti.'), 100, 'historical'),
        ('stab', stability(60, 12), ('Order in the Empire', 'İmparatorlukta Düzen'), ('Keep the princes loyal.', 'Prenslerin sadakatini koruyun.'), 60, 'challenge')]
    D['BYZ'] = [
        ('survive', survive(80), ('Survive the Angeloi', 'Angeloslar Dönemine Dayanmak'), ('Isaac II faced revolts and the crusaders passing through his lands.', 'II. Isaakios isyanlar ve topraklarından geçen haçlılarla uğraştı.'), 80, 'historical'),
        ('core', own(['tur_constantinople', 'tur_eastern_thrace', 'tur_bithynia', 'grc_macedonia'], 3), ('Hold the Core', 'Çekirdeği Korumak'), ('Keep the heart of the empire together.', 'İmparatorluğun kalbini bir arada tutun.'), 60, 'historical'),
        ('army', army_rank(3), ('Revive the Army', 'Orduyu Canlandırmak'), ('Rebuild the army after Myriokephalon (1176).', 'Myriokephalon (1176) sonrası orduyu yeniden kurun.'), 60, 'challenge')]
    D['ALM'] = [
        ('iberia', own(['esp_andalusia'], 1), ('Holding Al-Andalus', 'Endülüs’ü Elde Tutmak'), ('Keep southern Iberia against the Christian kingdoms.', 'Güney İberya’yı Hıristiyan krallıklara karşı elinizde tutun.'), 80, 'historical'),
        ('maghreb', own(['mar_fez', 'mar_marrakesh', 'tun_tunisia'], 3), ('Empire of the Maghreb', 'Mağrip İmparatorluğu'), ('The Almohads held the whole Maghreb.', 'Muvahhidler tüm Mağrip’e hükmetti.'), 60, 'historical'),
        ('army', army_rank(4), ('Army of the Unitarians', 'Muvahhid Ordusu'), ('Maintain a large army.', 'Büyük bir ordu bulundurun.'), 100, 'challenge')]
    D['HUN'] = [
        ('dalmatia', own(['hrv_dalmatia', 'hrv_croatia'], 2), ('Adriatic Ambitions', 'Adriyatik Hedefleri'), ('Béla III recovered Dalmatia from Byzantium in the 1180s.', 'III. Béla 1180’lerde Dalmaçya’yı Bizans’tan geri aldı.'), 40, 'historical'),
        ('stab', stability(60, 12), ('Kingdom at Peace', 'Barış İçinde Krallık'), ('Keep the kingdom stable.', 'Krallığı istikrarlı tutun.'), 60, 'challenge'),
        ('income', income_rank(10), ('Rich Land of the Danube', 'Tuna’nın Zengin Ülkesi'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['SIC'] = [
        ('realm', own(['ita_sicily', 'ita_apulia', 'ita_calabria'], 3), ('Kingdom of Sicily', 'Sicilya Krallığı'), ('Hold the Norman kingdom of the south.', 'Güneyin Norman krallığını elinizde tutun.'), 40, 'historical'),
        ('trade', trade(3), ('Crossroads of the Mediterranean', 'Akdeniz’in Kavşağı'), ('Trade across the central Mediterranean.', 'Orta Akdeniz’de ticaret yapın.'), 80, 'challenge'),
        ('survive', survive(60), ('Tancred’s Crown', 'Tankred’in Tacı'), ('After William II died in 1189, secure the throne.', 'II. Wilhelmus 1189’da ölünce tahtı güvenceye alın.'), 60, 'historical')]
    D['GEO'] = [
        ('tamar', own(['geo_georgia'], 1), ('Golden Age of Queen Tamar', 'Kraliçe Tamar’ın Altın Çağı'), ('Georgia reached its height under Tamar from 1184.', 'Gürcistan 1184’ten itibaren Tamar döneminde zirveye ulaştı.'), 60, 'historical'),
        ('armenia', control(['arm_armenia', 'aze_azerbaijan'], 1), ('Caucasian Reach', 'Kafkas Etkisi'), ('Extend influence over the Armenian highlands.', 'Ermeni yaylaları üzerinde etkinizi genişletin.'), 100, 'historical'),
        ('stab', stability(65, 12), ('Strong Queen', 'Güçlü Kraliçe'), ('Master the nobility.', 'Soyluları kontrol altına alın.'), 80, 'challenge')]
    D['KHW'] = [
        ('rise', provs(5), ('Rise of Khwarazm', 'Harezm’in Yükselişi'), ('Khwarazm grew at the expense of the Ghurids and Qara Khitai.', 'Harezm Gurlular ve Kara Hıtaylar aleyhine büyüdü.'), 100, 'historical'),
        ('army', army_rank(5), ('Shah’s Army', 'Şahın Ordusu'), ('Build a strong army.', 'Güçlü bir ordu kurun.'), 80, 'challenge'),
        ('income', income_rank(8), ('Wealthy Oasis Cities', 'Zengin Vaha Şehirleri'), ('Develop the cities.', 'Şehirleri geliştirin.'), 100, 'challenge')]
    D['ROM'] = [
        ('anatolia', own(['tur_central_anatolia'], 1), ('Sultanate of Rum', 'Rum Sultanlığı'), ('Kilij Arslan II ruled central Anatolia.', 'II. Kılıç Arslan İç Anadolu’ya hükmetti.'), 60, 'historical'),
        ('konya', survive(80), ('Survive Barbarossa', 'Barbarossa’ya Dayanmak'), ('The German crusade sacked Konya in 1190.', 'Alman haçlı ordusu 1190’da Konya’yı yağmaladı.'), 20, 'historical'),
        ('income', income_rank(10), ('Seljuk Prosperity', 'Selçuklu Refahı'), ('Develop the trade routes.', 'Ticaret yollarını geliştirin.'), 100, 'challenge')]
    return D

def hundred_years_war():
    D = {}
    D['ENG'] = [
        ('crown', own(['fra_ile_de_france', 'fra_normandy', 'fra_aquitaine'], 2), ('Claim to the French Crown', 'Fransız Tacı İddiası'), ('Edward III claimed the French throne in 1337–40.', 'III. Edward 1337–40’ta Fransız tahtını talep etti.'), 80, 'historical'),
        ('crecy', wars(1), ('Crécy and Poitiers', 'Crécy ve Poitiers'), ('Win the first great war against France.', 'Fransa’ya karşı ilk büyük savaşı kazanın.'), 60, 'historical'),
        ('aquitaine', own(['fra_aquitaine', 'fra_poitou'], 2), ('Lands of Aquitaine', 'Akitanya Toprakları'), ('Treaty of Brétigny (1360) gave England a large Aquitaine.', 'Brétigny Antlaşması (1360) İngiltere’ye geniş bir Akitanya verdi.'), 90, 'historical'),
        ('wool', income_rank(12), ('Wool and Taxes', 'Yün ve Vergiler'), ('Raise revenue to pay for the war.', 'Savaşı finanse etmek için geliri artırın.'), 80, 'challenge')]
    D['FRA'] = [
        ('survive', own(['fra_ile_de_france', 'fra_champagne', 'fra_loire'], 3), ('Defend the Kingdom', 'Krallığı Savunmak'), ('Philip VI faced an English invasion; keep the heartland.', 'VI. Philippe bir İngiliz istilasıyla karşılaştı; çekirdek toprakları koruyun.'), 80, 'historical'),
        ('guyenne', own(['fra_aquitaine', 'fra_poitou'], 2), ('Reconquest of Guyenne', 'Guyenne’in Geri Alınması'), ('Charles V and later kings retook the lost lands.', 'V. Charles ve sonraki krallar kaybedilen toprakları geri aldı.'), 150, 'historical'),
        ('burgundy', ally('BUR'), ('Alliance with Burgundy', 'Burgundy ile İttifak'), ('Keep the great duchy on the king’s side.', 'Büyük dükalığı kralın yanında tutun.'), 60, 'historical'),
        ('stab', stability(60, 12), ('Order in the Realm', 'Krallıkta Düzen'), ('Avoid the collapse seen after 1356.', '1356 sonrasında görülen çöküşten kaçının.'), 60, 'challenge')]
    D['BUR'] = [
        ('flanders', own(['bel_flanders', 'nld_brabant'], 2), ('The Burgundian Netherlands', 'Burgundy Hollandası'), ('Philip the Bold acquired Flanders in 1384.', 'Cesur Philippe 1384’te Flandre’ı edindi.'), 120, 'historical'),
        ('income', income_rank(8), ('Wealth of the Low Countries', 'Alçak Ülkelerin Serveti'), ('The Low Countries made Burgundy rich.', 'Alçak Ülkeler Burgundy’yi zenginleştirdi.'), 120, 'historical'),
        ('alli', allies(2), ('Between France and England', 'Fransa ile İngiltere Arasında'), ('Play the great powers off one another.', 'Büyük güçleri birbirine karşı kullanın.'), 100, 'historical')]
    D['SCO'] = [
        ('survive', survive(120), ('Independence of Scotland', 'İskoçya’nın Bağımsızlığı'), ('Remain independent from England.', 'İngiltere’den bağımsız kalın.'), 120, 'historical'),
        ('auld', ally('FRA'), ('The Auld Alliance', 'Eski İttifak'), ('Keep the alliance with France.', 'Fransa ile ittifakı sürdürün.'), 30, 'historical'),
        ('lands', own(['gbr_lowland_scotland', 'gbr_highland_scotland'], 2), ('Hold the Kingdom', 'Krallığı Korumak'), ('Keep the Scottish provinces.', 'İskoç eyaletlerini elinizde tutun.'), 100, 'historical')]
    D['HRE'] = [
        ('gold', stability(60, 12), ('Golden Bull', 'Altın Bulla'), ('Charles IV regulated the imperial election in 1356 and kept order.', 'IV. Karl 1356’da imparatorluk seçimini düzenledi ve düzeni korudu.'), 80, 'historical'),
        ('bohemia', ally('BOH'), ('Bohemia as Base', 'Dayanak Olarak Bohemya'), ('Charles IV ruled from Prague.', 'IV. Karl Prag’dan hükmetti.'), 40, 'historical'),
        ('income', income_rank(5), ('Rich Cities of the Empire', 'İmparatorluğun Zengin Şehirleri'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge')]
    D['VEN'] = [
        ('genoa', wars(1), ('Rivalry with Genoa', 'Cenova ile Rekabet'), ('Venice fought Genoa for control of Eastern trade.', 'Venedik Doğu ticaretinin denetimi için Cenova ile savaştı.'), 120, 'historical'),
        ('income', income_rank(6), ('Master of the Sea', 'Denizlerin Efendisi'), ('Become one of the richest states.', 'En zengin devletlerden biri olun.'), 120, 'historical'),
        ('port', build(4, building='port'), ('Arsenal and Harbour', 'Tersane ve Liman'), ('Expand harbours.', 'Limanları genişletin.'), 100, 'challenge')]
    D['GEN'] = [
        ('venice', wars(1), ('Rivalry with Venice', 'Venedik ile Rekabet'), ('Genoa fought Venice for the Black Sea trade.', 'Cenova Karadeniz ticareti için Venedik ile savaştı.'), 120, 'historical'),
        ('trade', trade(5), ('Merchant Network', 'Tüccar Ağı'), ('Trade across the Mediterranean and Black Sea.', 'Akdeniz ve Karadeniz’de ticaret yapın.'), 100, 'historical'),
        ('income', income_rank(10), ('Banking and Shipping', 'Bankacılık ve Gemicilik'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge')]
    D['CAS'] = [
        ('granada', own(['esp_andalusia'], 1), ('Reconquista', 'Reconquista'), ('Castile pressed the conquest of Muslim Andalusia, taking Algeciras in 1344.', 'Kastilya Müslüman Endülüs’ün fethini sürdürdü ve 1344’te Algeciras’ı aldı.'), 150, 'historical'),
        ('trastamara', stability(60, 12), ('Trastámara Dynasty', 'Trastámara Hanedanı'), ('Survive the civil war of 1366–69.', '1366–69 iç savaşını atlatın.'), 60, 'historical'),
        ('france', ally('FRA'), ('Alliance with France', 'Fransa ile İttifak'), ('Castile’s fleet aided France.', 'Kastilya donanması Fransa’ya yardım etti.'), 60, 'historical')]
    D['ARA'] = [
        ('med', navy(5), ('Crown of Aragon at Sea', 'Aragon Tacı Denizde'), ('Aragon built a Mediterranean empire (Sicily, Sardinia).', 'Aragon bir Akdeniz imparatorluğu kurdu (Sicilya, Sardinya).'), 100, 'historical'),
        ('sicily', ally('SIC'), ('Sicilian Ties', 'Sicilya Bağları'), ('Keep ties with Sicily.', 'Sicilya ile bağları sürdürün.'), 60, 'historical'),
        ('income', income_rank(12), ('Trade of Barcelona', 'Barselona Ticareti'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge')]
    D['OTT'] = [
        ('rise', own(['tur_bithynia'], 1), ('Rise of the Ottomans', 'Osmanlı’nın Yükselişi'), ('From Bithynia, Orhan’s Ottomans crossed to Europe in the 1350s.', 'Bitinya’dan Orhan’ın Osmanlıları 1350’lerde Avrupa’ya geçti.'), 60, 'historical'),
        ('europe', own(['tur_eastern_thrace', 'bgr_thrace_bg'], 1), ('Foothold in Europe', 'Avrupa’da Tutunmak'), ('Take Gallipoli and Thrace.', 'Gelibolu ve Trakya’yı alın.'), 100, 'historical'),
        ('army', army_rank(8), ('Ghazi Warriors', 'Gazi Savaşçılar'), ('Raise a strong army.', 'Güçlü bir ordu kurun.'), 100, 'challenge')]
    D['MAM'] = [
        ('egypt', own_all(['egy_cairo', 'egy_delta', 'egy_upper_egypt']), ('Sultanate of Cairo', 'Kahire Sultanlığı'), ('Keep Egypt under Mamluk rule.', 'Mısır’ı Memlûk yönetiminde tutun.'), 60, 'historical'),
        ('syria', own(['syr_damascus', 'syr_aleppo', 'isr_judea'], 3), ('Syria and the Holy Cities', 'Suriye ve Kutsal Şehirler'), ('Hold Syria and the pilgrimage road.', 'Suriye’yi ve hac yolunu elinizde tutun.'), 100, 'historical'),
        ('plague', stability(55, 12), ('After the Black Death', 'Kara Ölüm Sonrası'), ('Recover from the plague of 1347–49.', '1347–49 vebasından toparlanın.'), 80, 'historical')]
    D['BYZ'] = [
        ('survive', survive(300), ('Survive the Palaiologoi', 'Palaiologoslar’ı Atlatmak'), ('Keep Constantinople against all odds.', 'Her şeye rağmen Konstantinopolis’i koruyun.'), 300, 'historical'),
        ('capital', capital_of('tur_constantinople'), ('The City', 'Şehir'), ('Hold Constantinople.', 'Konstantinopolis’i elinizde tutun.'), 320, 'historical'),
        ('ally', allies(2), ('Appeals to the West', 'Batı’ya Çağrılar'), ('Seek allies against the Ottomans.', 'Osmanlılara karşı müttefik arayın.'), 120, 'historical')]
    D['GOH'] = [
        ('rus', vassals(1), ('Tribute of Rus', 'Rus Haracı'), ('Keep Russian princes tributary.', 'Rus beylerini haraca bağlı tutun.'), 120, 'historical'),
        ('income', income_rank(8), ('Trade of the Steppe', 'Bozkır Ticareti'), ('Raise income from the trade routes.', 'Ticaret yollarından geliri artırın.'), 100, 'challenge'),
        ('stab', stability(55, 12), ('Khan’s Order', 'Han’ın Düzeni'), ('Avoid the Great Troubles after Janibeg.', 'Canibek sonrası Büyük Karışıklıklardan kaçının.'), 120, 'historical')]
    D['POL'] = [
        ('kazimierz', provs(6), ('Casimir the Great', 'Büyük Kazimierz'), ('Casimir III expanded Poland east to Galicia–Volhynia in the 1340s–50s.', 'III. Kazimierz Polonya’yı 1340–50’lerde Galiçya-Volhınya’ya kadar genişletti.'), 80, 'historical'),
        ('lit', ally('LIT'), ('Union with Lithuania', 'Litvanya ile Birlik'), ('The Union of Krewo (1385) tied Poland and Lithuania.', 'Krewo Birliği (1385) Polonya ile Litvanya’yı bağladı.'), 120, 'historical'),
        ('teu', wars(1), ('Grunwald', 'Grunwald'), ('Defeat the Teutonic Order.', 'Töton Şövalyelerini yenin.'), 280, 'historical')]
    return D
