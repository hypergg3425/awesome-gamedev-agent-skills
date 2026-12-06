"""Historical goals, part D: industrial_era (1871), july_crisis_1914."""
from lib import *

def industrial_era():
    D = {}
    D['GBR'] = [
        ('workshop', income_rank(1), ('Workshop of the World', 'Dünyanın Atölyesi'), ('Britain led industry and finance in the 1870s.', 'İngiltere 1870’lerde sanayi ve finansta öndeydi.'), 80, 'historical'),
        ('navy', navy(20), ('Two-Power Standard', 'İki Güç Standardı'), ('Keep a navy at least as strong as the next two.', 'Donanmayı bir sonraki iki güçten en az o kadar güçlü tutun.'), 100, 'historical'),
        ('india', own(['ind_maharashtra', 'ind_karnataka', 'ind_tamil_nadu'], 3), ('The Jewel of the Crown', 'Tacın Mücevheri'), ('Hold India.', 'Hindistan’ı elinizde tutun.'), 150, 'historical'),
        ('empire', provs(60), ('Empire on which the Sun Never Sets', 'Güneş Batmayan İmparatorluk'), ('Expand the colonial empire.', 'Sömürge imparatorluğunu genişletin.'), 150, 'historical')]
    D['GER'] = [
        ('unity', stability(65, 12), ('Bismarck’s Reich', 'Bismarck’ın Reich’ı'), ('The empire was proclaimed in January 1871; consolidate it.', 'İmparatorluk Ocak 1871’de ilan edildi; pekiştirin.'), 40, 'historical'),
        ('isolate', allies(2), ('Isolate France', 'Fransa’yı Yalnızlaştırmak'), ('Bismarck built the League of Three Emperors (1873) and the Dual Alliance (1879).', 'Bismarck Üç İmparator Birliği’ni (1873) ve İkili İttifak’ı (1879) kurdu.'), 40, 'historical'),
        ('fact', build(10, building='factory'), ('Industrial Take-off', 'Sanayi Atılımı'), ('Germany overtook Britain in steel by 1900.', 'Almanya 1900’e doğru çelikte İngiltere’yi geçti.'), 100, 'historical'),
        ('income', income_rank(2), ('Second Economy', 'İkinci Ekonomi'), ('Rise to second place.', 'İkinci sıraya yükselin.'), 140, 'challenge')]
    D['FRA'] = [
        ('republic', stability(60, 12), ('The Third Republic', 'Üçüncü Cumhuriyet'), ('Consolidate the republic after the Commune.', 'Komün sonrası cumhuriyeti pekiştirin.'), 40, 'historical'),
        ('revanche', own(['fra_alsace', 'fra_lorraine'], 2), ('Alsace and Lorraine', 'Alsas ve Loren'), ('France lost Alsace and most of Lorraine in 1871.', 'Fransa 1871’de Alsas’ı ve Loren’in çoğunu kaybetti.'), 180, 'historical'),
        ('colonies', provs(30), ('Colonial Empire', 'Sömürge İmparatorluğu'), ('France built a colonial empire from the 1880s.', 'Fransa 1880’lerden itibaren sömürge imparatorluğu kurdu.'), 150, 'historical'),
        ('russia', ally('RUS'), ('Franco-Russian Alliance', 'Fransız-Rus İttifakı'), ('The alliance of 1892–94 ended French isolation.', '1892–94 ittifakı Fransa’nın yalnızlığına son verdi.'), 100, 'historical')]
    D['RUS'] = [
        ('reform', stability(55, 12), ('Great Reforms', 'Büyük Reformlar'), ('Consolidate Alexander II’s emancipation and reforms.', 'II. Aleksandr’ın kurtuluş ve reformlarını pekiştirin.'), 60, 'historical'),
        ('turk', wars(1), ('Russo-Turkish War', 'Osmanlı-Rus Savaşı'), ('Win the war of 1877–78.', '1877–78 savaşını kazanın.'), 24, 'historical'),
        ('rail', build(8, building='railway'), ('Trans-Siberian', 'Trans-Sibirya'), ('Build railways across the empire.', 'İmparatorluk boyunca demiryolları inşa edin.'), 120, 'historical'),
        ('asia', own(['kaz_aqtobe', 'uzb_bukhoro'], 1), ('Conquest of Central Asia', 'Orta Asya’nın Fethi'), ('Russia took Khiva, Bukhara and Kokand.', 'Rusya Hive, Buhara ve Hokand’ı aldı.'), 80, 'historical')]
    D['AUH'] = [
        ('ausgleich', stability(60, 12), ('The Dual Monarchy', 'İkili Monarşi'), ('Make the Compromise of 1867 work.', '1867 Uzlaşması’nı işletin.'), 60, 'historical'),
        ('bosnia', own(['bih_bosnia_and_herz'], 1), ('Occupation of Bosnia', 'Bosna’nın İşgali'), ('Austria-Hungary occupied Bosnia in 1878 under the Congress of Berlin.', 'Avusturya-Macaristan 1878’de Berlin Kongresi uyarınca Bosna’yı işgal etti.'), 24, 'historical'),
        ('ally', ally('GER'), ('The Dual Alliance', 'İkili İttifak'), ('Ally with Germany (1879).', 'Almanya ile ittifak yapın (1879).'), 40, 'historical')]
    D['USA'] = [
        ('rebuild', stability(60, 12), ('Reconstruction', 'Yeniden Yapılanma'), ('Restore the Union after the Civil War.', 'İç Savaş sonrası Birliği yeniden kurun.'), 60, 'historical'),
        ('rail', build(12, building='railway'), ('Transcontinental Railways', 'Kıtalararası Demiryolları'), ('The first transcontinental railroad opened in 1869.', 'İlk kıtalararası demiryolu 1869’da açıldı.'), 100, 'historical'),
        ('econ', income_rank(2), ('Gilded Age Economy', 'Yaldızlı Çağ Ekonomisi'), ('Rise to challenge Britain.', 'İngiltere’ye meydan okumak için yükselin.'), 140, 'historical'),
        ('west', provs(18), ('Settling the West', 'Batı’nın İskânı'), ('Develop the western territories.', 'Batı topraklarını geliştirin.'), 120, 'historical')]
    D['ITA'] = [
        ('rome', capital_of('ita_lazio'), ('Rome the Capital', 'Başkent Roma'), ('Italy took Rome in 1870 and moved the capital in 1871.', 'İtalya 1870’de Roma’yı aldı ve başkenti 1871’de taşıdı.'), 4, 'historical'),
        ('triple', ally('GER'), ('Triple Alliance', 'Üçlü İttifak'), ('Italy joined Germany and Austria-Hungary in 1882.', 'İtalya 1882’de Almanya ve Avusturya-Macaristan’a katıldı.'), 60, 'historical'),
        ('north', own(['aut_tyrol'], 1), ('Irredenta', 'İrredenta'), ('Press Italian claims in Trentino and Trieste by lawful means.', 'Trentino ve Trieste’deki İtalyan iddialarını meşru yollarla sürdürün.'), 160, 'historical'),
        ('income', income_rank(6), ('Industrial North', 'Sanayileşen Kuzey'), ('Industrialise.', 'Sanayileşin.'), 120, 'challenge')]
    D['JPN'] = [
        ('meiji', tech(3.0), ('Meiji Restoration', 'Meiji Restorasyonu'), ('Modernise state, army and industry.', 'Devleti, orduyu ve sanayiyi modernleştirin.'), 60, 'historical'),
        ('fact', build(8, building='factory'), ('Rich Country, Strong Army', 'Zengin Ülke, Güçlü Ordu'), ('Fukoku kyōhei: build industry.', 'Fukoku kyōhei: sanayi kurun.'), 80, 'historical'),
        ('korea', control(['kor_gangwon', 'kor_north_gyeongsang'], 1), ('Influence in Korea', 'Kore’de Nüfuz'), ('Japan pressed for influence in Korea from 1876.', 'Japonya 1876’dan itibaren Kore’de nüfuz için bastırdı.'), 100, 'historical'),
        ('navy', navy(8), ('Imperial Navy', 'İmparatorluk Donanması'), ('Build a modern fleet.', 'Modern bir filo kurun.'), 100, 'historical')]
    D['QNG'] = [
        ('selfstrength', tech(2.8), ('Self-Strengthening', 'Kendini Güçlendirme'), ('Modernise arsenals and shipyards.', 'Cephaneliği ve tersaneleri modernleştirin.'), 80, 'historical'),
        ('stab', stability(60, 12), ('Tongzhi Restoration', 'Tongzhi Restorasyonu'), ('Restore order after Taiping and Nian rebellions.', 'Taiping ve Nian isyanları sonrası düzeni sağlayın.'), 60, 'historical'),
        ('xinjiang', own(['chn_xinjiang'], 1), ('Recover Xinjiang', 'Sincan’ı Geri Almak'), ('Zuo Zongtang retook Xinjiang in 1877–78.', 'Zuo Zongtang 1877–78’de Sincan’ı geri aldı.'), 24, 'historical')]
    D['OTT'] = [
        ('tanzimat', stability(55, 12), ('Tanzimat and the Constitution', 'Tanzimat ve Anayasa'), ('The constitution came in 1876; keep the state together.', 'Anayasa 1876’da geldi; devleti bir arada tutun.'), 40, 'historical'),
        ('balkan', wars(1), ('War of 1877–78', '93 Harbi'), ('Survive the Russo-Turkish war.', 'Osmanlı-Rus savaşına dayanın.'), 24, 'historical'),
        ('debt', debt(0), ('Public Debt Administration', 'Düyun-ı Umumiye'), ('The state defaulted in 1875; restore finances.', 'Devlet 1875’te temerrüde düştü; maliyeyi düzeltin.'), 100, 'historical')]
    D['ESP'] = [('x', stability(55, 12), ('Restoration', 'Restorasyon'), ('Hold Spain together after the Carlist wars and the 1868 revolution.', 'Karlist savaşları ve 1868 devriminden sonra İspanya’yı bir arada tutun.'), 40, 'historical'),
        ('cuba', stability(60, 12), ('Hold the Colonies', 'Sömürgeleri Elde Tutmak'), ('Keep Cuba and the Philippines.', 'Küba ve Filipinler’i elinizde tutun.'), 100, 'historical'),
        ('income', income_rank(8), ('Industrialise', 'Sanayileşmek'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge')]
    D['SPA'] = D.pop('ESP')
    D['NLD'] = [
        ('colonies', trade(5), ('East Indies Trade', 'Doğu Hint Ticareti'), ('Develop the Dutch East Indies.', 'Hollanda Doğu Hint Adaları’nı geliştirin.'), 80, 'historical'),
        ('neutral', peace(80), ('Neutrality', 'Tarafsızlık'), ('Stay neutral in European wars.', 'Avrupa savaşlarında tarafsız kalın.'), 150, 'historical'),
        ('income', income_rank(10), ('Trading Nation', 'Ticaret Ulusu'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge')]
    D['EGY'] = [
        ('canal', stability(55, 12), ('The Suez Canal', 'Süveyş Kanalı'), ('The canal opened in 1869; Egypt’s debts led to foreign control.', 'Kanal 1869’da açıldı; Mısır’ın borçları yabancı denetime yol açtı.'), 40, 'historical'),
        ('debt', debt(0), ('Pay the Debt', 'Borcu Ödemek'), ('Avoid bankruptcy and control by creditors.', 'İflastan ve alacaklıların denetiminden kaçının.'), 60, 'historical'),
        ('sudan', own(['sdn_northern'], 1), ('Upper Nile', 'Yukarı Nil'), ('Extend the frontier south.', 'Sınırı güneye genişletin.'), 100, 'historical')]
    D['BRA'] = [
        ('paraguay', stability(60, 12), ('After the Paraguayan War', 'Paraguay Savaşı Sonrası'), ('Brazil ended the war in 1870.', 'Brezilya savaşı 1870’te bitirdi.'), 40, 'historical'),
        ('coffee', income_rank(15), ('Coffee Economy', 'Kahve Ekonomisi'), ('Raise income from coffee.', 'Kahveden geliri artırın.'), 120, 'historical'),
        ('republic', stability(65, 12), ('Abolition and Republic', 'Kölelik Karşıtlığı ve Cumhuriyet'), ('Slavery ended in 1888; the empire fell in 1889.', 'Kölelik 1888’de sona erdi; imparatorluk 1889’da düştü.'), 80, 'historical')]
    D['SWN'] = [
        ('union', stability(65, 12), ('The Union', 'Birlik'), ('Sweden and Norway share a king.', 'İsveç ve Norveç bir kralı paylaşır.'), 80, 'historical'),
        ('iron', income_rank(15), ('Iron and Timber', 'Demir ve Kereste'), ('Industrialise.', 'Sanayileşin.'), 120, 'historical'),
        ('neutral', peace(80), ('Scandinavian Neutrality', 'İskandinav Tarafsızlığı'), ('Stay out of European wars.', 'Avrupa savaşlarının dışında kalın.'), 150, 'historical')]
    D['MEX'] = [
        ('porfirio', stability(65, 12), ('Porfiriato', 'Porfiriato'), ('Consolidate order and railways.', 'Düzeni ve demiryollarını pekiştirin.'), 80, 'historical'),
        ('rail', build(5, building='railway'), ('Railways', 'Demiryolları'), ('Build railways.', 'Demiryolları inşa edin.'), 100, 'historical'),
        ('trade', trade(4), ('Foreign Investment', 'Yabancı Yatırım'), ('Attract trade and capital.', 'Ticareti ve sermayeyi çekin.'), 100, 'challenge')]
    D['CAN'] = [
        ('confed', provs(6), ('Dominion of Canada', 'Kanada Dominyonu'), ('Confederation in 1867; build the nation to the Pacific.', '1867 Konfederasyonu; ulusu Pasifik’e dek kurun.'), 60, 'historical'),
        ('cpr', build(6, building='railway'), ('Canadian Pacific Railway', 'Kanada Pasifik Demiryolu'), ('The line was completed in 1885.', 'Hat 1885’te tamamlandı.'), 60, 'historical'),
        ('income', income_rank(14), ('Wheat and Timber', 'Buğday ve Kereste'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge')]
    return D

def july_crisis_1914():
    D = {}
    D['GER'] = [
        ('schlieffen', own_pat(['fra_*', 'bel_*'], 8, 'France and Belgium', 'Fransa ve Belçika'), ('The Schlieffen Plan', 'Schlieffen Planı'), ('Germany planned to beat France in weeks by marching through Belgium.', 'Almanya Belçika’dan geçerek Fransa’yı haftalar içinde yenmeyi planladı.'), 4, 'historical'),
        ('ally', ally('AUH'), ('The Blank Cheque', 'Açık Çek'), ('Berlin backed Vienna against Serbia in July 1914.', 'Berlin Temmuz 1914’te Viyana’yı Sırbistan’a karşı destekledi.'), 4, 'historical'),
        ('navy', navy(20), ('High Seas Fleet', 'Açık Deniz Filosu'), ('Tirpitz built a fleet to rival Britain.', 'Tirpitz İngiltere’ye rakip bir filo kurdu.'), 30, 'historical'),
        ('east', wars(1), ('Tannenberg', 'Tannenberg'), ('Defeat Russia in the east.', 'Doğuda Rusya’yı yenin.'), 12, 'historical')]
    D['FRA'] = [
        ('alsace', own(['fra_alsace', 'fra_lorraine'], 2), ('Plan XVII: the Lost Provinces', 'XVII. Plan: Kayıp Eyaletler'), ('France planned an offensive into Alsace-Lorraine.', 'Fransa Alsas-Loren’e saldırı planladı.'), 8, 'historical'),
        ('hold', own(['fra_ile_de_france', 'fra_champagne', 'fra_picardy'], 3), ('Miracle of the Marne', 'Marne Mucizesi'), ('Hold Paris and the heartland in September 1914.', 'Eylül 1914’te Paris’i ve çekirdek toprakları koruyun.'), 4, 'historical'),
        ('russia', ally('RUS'), ('The Russian Alliance', 'Rus İttifakı'), ('Keep the alliance that pins Germany on two fronts.', 'Almanya’yı iki cephede tutan ittifakı sürdürün.'), 4, 'historical'),
        ('survive', survive(18), ('Standing in 1918', '1918’de Ayakta'), ('Still stand in autumn 1918.', '1918 sonbaharında hâlâ ayakta olun.'), 18, 'challenge')]
    D['GBR'] = [
        ('belgium', ally('FRA'), ('Guarantee of Belgium', 'Belçika’nın Güvencesi'), ('Britain entered the war over German violation of Belgian neutrality.', 'İngiltere Almanya’nın Belçika tarafsızlığını çiğnemesi üzerine savaşa girdi.'), 4, 'historical'),
        ('navy', navy(25), ('Blockade', 'Abluka'), ('Hold command of the sea and blockade Germany.', 'Denizlere hâkim olun ve Almanya’yı abluka altına alın.'), 30, 'historical'),
        ('empire', provs(40), ('Hold the Empire', 'İmparatorluğu Korumak'), ('Keep the global empire together.', 'Küresel imparatorluğu bir arada tutun.'), 100, 'historical'),
        ('income', income_rank(1), ('Financing the Allies', 'Müttefikleri Finanse Etmek'), ('Keep the largest economy to pay for allies.', 'Müttefikleri finanse etmek için en büyük ekonomiyi koruyun.'), 60, 'challenge')]
    D['RUS'] = [
        ('plan19', own(['rus_koenigsberg', 'ukr_galicia_volhynia', 'pol_lesser_poland'], 2), ('Plan 19: Galicia and East Prussia', '19. Plan: Galiçya ve Doğu Prusya'), ('Russia mobilised to strike Austria-Hungary and Germany.', 'Rusya Avusturya-Macaristan ve Almanya’ya vurmak için seferber oldu.'), 8, 'historical'),
        ('serbia', ally('SRB'), ('Protector of the Slavs', 'Slavların Hamisi'), ('Russia backed Serbia.', 'Rusya Sırbistan’ı destekledi.'), 4, 'historical'),
        ('straits', own(['tur_constantinople', 'tur_eastern_thrace'], 1), ('The Straits', 'Boğazlar'), ('Russia coveted control of Constantinople and the Straits.', 'Rusya İstanbul ve Boğazlar’ın denetimini istedi.'), 24, 'historical'),
        ('survive', survive(18), ('Surviving the Great War', 'Büyük Savaştan Sağ Çıkmak'), ('Hold on through 1917.', '1917 boyunca dayanın.'), 18, 'challenge')]
    D['AUH'] = [
        ('serbia', destroy('SRB'), ('Settle with Serbia', 'Sırbistan’la Hesaplaşma'), ('Vienna’s ultimatum aimed to crush Serbia.', 'Viyana’nın ültimatomu Sırbistan’ı ezmeyi hedefliyordu.'), 6, 'historical'),
        ('ally', ally('GER'), ('The German Alliance', 'Alman İttifakı'), ('Rely on Germany.', 'Almanya’ya güvenin.'), 4, 'historical'),
        ('stab', stability(55, 12), ('Hold the Monarchy Together', 'Monarşiyi Bir Arada Tutmak'), ('Keep the many nationalities loyal.', 'Birçok milleti sadık tutun.'), 18, 'challenge'),
        ('survive', survive(18), ('Still Standing', 'Hâlâ Ayakta'), ('Survive to 1918.', '1918’e dek ayakta kalın.'), 18, 'historical')]
    D['SRB'] = [
        ('survive', survive(12), ('Survive the Ultimatum', 'Ültimatomdan Sağ Çıkmak'), ('Serbia faced Austria-Hungary in July 1914.', 'Sırbistan Temmuz 1914’te Avusturya-Macaristan ile karşılaştı.'), 12, 'historical'),
        ('russia', ally('RUS'), ('Russian Protection', 'Rus Koruması'), ('Rely on Russia.', 'Rusya’ya güvenin.'), 4, 'historical'),
        ('south', own_pat(['bih_*', 'hrv_*', 'svn_*', 'mne_*', 'alb_*'], 3, 'the South Slav lands', 'Güney Slav toprakları'), ('Yugoslav Ideal', 'Yugoslav İdeali'), ('Serbian leaders spoke of uniting the South Slavs.', 'Sırp liderler Güney Slavları birleştirmekten söz etti.'), 20, 'historical')]
    D['OTT'] = [
        ('germany', ally('GER'), ('The Secret Treaty', 'Gizli Antlaşma'), ('The Ottomans signed a secret alliance with Germany on 2 August 1914.', 'Osmanlılar 2 Ağustos 1914’te Almanya ile gizli ittifak imzaladı.'), 4, 'historical'),
        ('straits', own(['tur_constantinople', 'tur_eastern_thrace', 'tur_bithynia'], 3), ('Defend the Straits', 'Boğazları Savunmak'), ('Hold Constantinople and the Straits (Gallipoli, 1915).', 'İstanbul ve Boğazlar’ı koruyun (Çanakkale, 1915).'), 10, 'historical'),
        ('suez', control(['egy_sinai', 'egy_delta'], 1), ('Sinai and Suez', 'Sina ve Süveyş'), ('Ottoman plans targeted the Suez Canal.', 'Osmanlı planları Süveyş Kanalı’nı hedefledi.'), 6, 'historical'),
        ('survive', survive(18), ('Surviving the Great War', 'Büyük Savaştan Sağ Çıkmak'), ('Hold the empire together.', 'İmparatorluğu bir arada tutun.'), 18, 'challenge')]
    D['ITA'] = [
        ('neutral', peace(4), ('Neutrality of 1914', '1914 Tarafsızlığı'), ('Italy declared neutrality in August 1914.', 'İtalya Ağustos 1914’te tarafsızlık ilan etti.'), 4, 'historical'),
        ('irredenta', own(['aut_tyrol', 'hrv_dalmatia'], 1), ('Irredenta', 'İrredenta'), ('Trentino and Dalmatia were promised in the Treaty of London (1915).', 'Trentino ve Dalmaçya 1915 Londra Antlaşması’nda vaat edildi.'), 20, 'historical'),
        ('ally', ally('FRA'), ('Choose a Side', 'Taraf Seçmek'), ('Italy left the Triple Alliance and joined the Entente in 1915.', 'İtalya 1915’te Üçlü İttifak’tan ayrılıp İtilaf Devletleri’ne katıldı.'), 12, 'historical')]
    D['USA'] = [
        ('neutral', peace(12), ('Strict Neutrality', 'Kesin Tarafsızlık'), ('Wilson declared neutrality in August 1914.', 'Wilson Ağustos 1914’te tarafsızlık ilan etti.'), 12, 'historical'),
        ('trade', trade(6), ('Arsenal of the Allies', 'İtilaf’ın Cephaneliği'), ('Trade with the belligerents.', 'Savaşan taraflarla ticaret yapın.'), 30, 'historical'),
        ('income', income_rank(1), ('Largest Economy', 'En Büyük Ekonomi'), ('Overtake Britain.', 'İngiltere’yi geçin.'), 60, 'challenge'),
        ('navy', navy(10), ('Naval Programme', 'Deniz Programı'), ('Build the fleet.', 'Donanmayı kurun.'), 40, 'historical')]
    D['JPN'] = [
        ('alliance', allies(1), ('Anglo-Japanese Alliance', 'İngiliz-Japon İttifakı'), ('Japan joined the Allies in August 1914 under the alliance.', 'Japonya Ağustos 1914’te ittifak gereği İtilaf’a katıldı.'), 4, 'historical'),
        ('tsingtao', wars(1), ('Tsingtao', 'Tsingtao'), ('Japan seized the German leasehold in Shandong.', 'Japonya Almanya’nın Şandong’daki kiralık bölgesini ele geçirdi.'), 8, 'historical'),
        ('navy', navy(12), ('Imperial Navy', 'İmparatorluk Donanması'), ('Build the navy.', 'Donanmayı kurun.'), 40, 'historical')]
    D['CHN'] = [
        ('stab', stability(55, 12), ('Republic of China', 'Çin Cumhuriyeti'), ('Yuan Shikai held power in 1914; keep the republic together.', 'Yuan Shikai 1914’te iktidardaydı; cumhuriyeti bir arada tutun.'), 30, 'historical'),
        ('income', income_rank(8), ('Develop the Republic', 'Cumhuriyeti Geliştirmek'), ('Raise income.', 'Geliri artırın.'), 80, 'challenge'),
        ('rail', build(5, building='railway'), ('Railways', 'Demiryolları'), ('Build railways.', 'Demiryolları inşa edin.'), 80, 'historical')]
    D['ESP'] = [
        ('neutral', peace(30), ('Spanish Neutrality', 'İspanyol Tarafsızlığı'), ('Spain stayed neutral throughout the war.', 'İspanya savaş boyunca tarafsız kaldı.'), 18, 'historical'),
        ('trade', trade(5), ('Neutral Trade', 'Tarafsız Ticaret'), ('Trade with both sides.', 'İki tarafla da ticaret yapın.'), 30, 'historical'),
        ('income', income_rank(10), ('War Boom', 'Savaş Patlaması'), ('Raise income.', 'Geliri artırın.'), 60, 'challenge')]
    D['NLD'] = [
        ('neutral', peace(36), ('Dutch Neutrality', 'Hollanda Tarafsızlığı'), ('The Netherlands stayed neutral.', 'Hollanda tarafsız kaldı.'), 18, 'historical'),
        ('trade', trade(4), ('Neutral Carrier', 'Tarafsız Taşıyıcı'), ('Trade with both sides.', 'İki tarafla da ticaret yapın.'), 30, 'historical'),
        ('income', income_rank(9), ('Rotterdam Trade', 'Rotterdam Ticareti'), ('Raise income.', 'Geliri artırın.'), 60, 'challenge')]
    D['BEL'] = [
        ('survive', survive(18), ('Brave Little Belgium', 'Cesur Küçük Belçika'), ('Belgium resisted the German invasion.', 'Belçika Alman işgaline direndi.'), 18, 'historical'),
        ('hold', own(['bel_flanders', 'bel_wallonia'], 1), ('Keep a Corner of the Homeland', 'Anayurttan Bir Köşeyi Korumak'), ('The Belgian army held the Yser in October 1914.', 'Belçika ordusu Ekim 1914’te Yser’i tuttu.'), 8, 'historical'),
        ('alliance', allies(1), ('Guaranteed Neutrality', 'Güvenceli Tarafsızlık'), ('The great powers guaranteed Belgium in 1839.', 'Büyük güçler 1839’da Belçika’ya güvence verdi.'), 4, 'historical')]
    D['GRE'] = [
        ('venizelos', stability(60, 12), ('Venizelos and the Crown', 'Venizelos ve Taç'), ('The National Schism split Greece over the war.', 'Ulusal Bölünme Yunanistan’ı savaş konusunda ikiye böldü.'), 30, 'historical'),
        ('megali', own(['grc_aegean_isles'], 1), ('Megali Idea', 'Megali İdea'), ('Greece held the islands won in 1912–13.', 'Yunanistan 1912–13’te kazandığı adaları elinde tuttu.'), 12, 'historical'),
        ('income', income_rank(18), ('Port Economy', 'Liman Ekonomisi'), ('Raise income.', 'Geliri artırın.'), 80, 'challenge')]
    D['BUL'] = [
        ('revenge', own_pat(['grc_macedonia', 'mkd_*'], 1, 'Macedonia', 'Makedonya'), ('Lost Macedonia', 'Kayıp Makedonya'), ('Bulgaria lost Macedonia in the 1913 Second Balkan War and joined the Central Powers in 1915.', 'Bulgaristan 1913 İkinci Balkan Savaşı’nda Makedonya’yı kaybetti ve 1915’te İttifak Devletleri’ne katıldı.'), 24, 'historical'),
        ('army', army_rank(10), ('Army of Bulgaria', 'Bulgaristan Ordusu'), ('Keep a strong army.', 'Güçlü bir ordu bulundurun.'), 20, 'challenge'),
        ('neutral', peace(4), ('Neutral in 1914', '1914’te Tarafsız'), ('Bulgaria stayed neutral until 1915.', 'Bulgaristan 1915’e dek tarafsız kaldı.'), 4, 'historical')]
    D['ROU'] = [
        ('neutral', peace(8), ('Neutral Romania', 'Tarafsız Romanya'), ('Romania stayed neutral until August 1916.', 'Romanya Ağustos 1916’ya dek tarafsız kaldı.'), 8, 'historical'),
        ('transylvania', own(['rou_transylvania'], 1), ('Transylvania', 'Transilvanya'), ('Romania joined the Entente in 1916 with Transylvania as the prize.', 'Romanya 1916’da Transilvanya ödülüyle İtilaf’a katıldı.'), 12, 'historical'),
        ('income', income_rank(18), ('Oil and Grain', 'Petrol ve Tahıl'), ('Raise income.', 'Geliri artırın.'), 80, 'challenge')]
    return D
