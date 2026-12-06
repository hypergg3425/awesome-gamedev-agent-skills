"""Historical goals, part C: age_of_revolutions, austerlitz."""
from lib import *

def age_of_revolutions():
    D = {}
    D['FRA'] = [
        ('stab', stability(55, 12), ('Save the Revolution', 'Devrimi Kurtarmak'), ('The Revolution of 1789 faced internal revolt and foreign war.', '1789 Devrimi iç isyan ve dış savaşla karşılaştı.'), 40, 'historical'),
        ('war', wars(2), ('The Revolutionary Wars', 'Devrim Savaşları'), ('France fought the First Coalition from 1792.', 'Fransa 1792’den itibaren Birinci Koalisyon’la savaştı.'), 60, 'historical'),
        ('rhine', own(['bel_flanders', 'bel_wallonia', 'deu_rhineland'], 2), ('The Natural Frontiers', 'Doğal Sınırlar'), ('The Republic annexed Belgium and the left bank of the Rhine.', 'Cumhuriyet Belçika’yı ve Ren’in sol yakasını ilhak etti.'), 60, 'historical'),
        ('income', income_rank(2), ('Finances of the Republic', 'Cumhuriyetin Maliyesi'), ('Restore the finances that brought down the monarchy.', 'Monarşiyi deviren maliyeyi düzeltin.'), 80, 'challenge')]
    D['GBR'] = [
        ('pitt', income_rank(1), ('Pitt’s Britain', 'Pitt’in İngiltere’si'), ('Keep Britain’s finances strong for the long war.', 'Uzun savaş için İngiltere’nin maliyesini güçlü tutun.'), 80, 'historical'),
        ('navy', navy(15), ('Rule the Waves', 'Denizlere Hâkim Olmak'), ('The Royal Navy secured Britain’s trade.', 'Kraliyet Donanması İngiliz ticaretini güvence altına aldı.'), 60, 'historical'),
        ('coal', ally('AUT'), ('Coalition against France', 'Fransa’ya Karşı Koalisyon'), ('Britain subsidised coalitions against France.', 'İngiltere Fransa’ya karşı koalisyonlara para yardımı yaptı.'), 40, 'historical'),
        ('india', own(['ind_karnataka', 'ind_odisha'], 1), ('Company Raj', 'Şirket Yönetimi'), ('The East India Company extended its power in India.', 'Doğu Hindistan Şirketi Hindistan’daki gücünü genişletti.'), 80, 'historical')]
    D['AUT'] = [
        ('vienna', survive(100), ('Habsburg Monarchy Endures', 'Habsburg Monarşisi Ayakta'), ('Survive the revolutionary wars.', 'Devrim savaşlarına dayanın.'), 100, 'historical'),
        ('poland', own(['pol_lesser_poland'], 1), ('Partitions of Poland', 'Polonya’nın Paylaşımı'), ('Austria took Lesser Poland in 1795.', 'Avusturya 1795’te Küçük Polonya’yı aldı.'), 24, 'historical'),
        ('reform', stability(60, 12), ('Josephine Reforms', 'Josephinist Reformlar'), ('Preserve order after Joseph II’s reforms.', 'II. Joseph’in reformlarından sonra düzeni koruyun.'), 40, 'historical')]
    D['RUS'] = [
        ('poland', own(['pol_masovia', 'pol_podlasie', 'ukr_podolia'], 2), ('Partitions of Poland', 'Polonya’nın Paylaşımı'), ('Catherine II shared in the partitions of 1793 and 1795.', 'II. Yekaterina 1793 ve 1795 paylaşımlarına katıldı.'), 24, 'historical'),
        ('black', own(['ukr_pontic_steppe'], 1), ('Black Sea Coast', 'Karadeniz Kıyısı'), ('Russia won the northern Black Sea coast from the Ottomans.', 'Rusya kuzey Karadeniz kıyısını Osmanlılardan kazandı.'), 40, 'historical'),
        ('turk', wars(1), ('War with the Ottomans', 'Osmanlı ile Savaş'), ('Win the Russo-Turkish war of 1787–92.', '1787–92 Osmanlı-Rus savaşını kazanın.'), 24, 'historical'),
        ('income', income_rank(3), ('Great Power', 'Büyük Güç'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['PRU'] = [
        ('frederick', army_rank(2), ('Army of Frederick', 'Friedrich’in Ordusu'), ('Keep a strong army.', 'Güçlü bir ordu tutun.'), 40, 'historical'),
        ('poland', own(['pol_greater_poland', 'pol_masovia'], 1), ('Partitions of Poland', 'Polonya’nın Paylaşımı'), ('Prussia gained Greater Poland in 1793.', 'Prusya 1793’te Büyük Polonya’yı kazandı.'), 24, 'historical'),
        ('basel', peace(24), ('Peace of Basel', 'Basel Barışı'), ('Prussia left the coalition in 1795.', 'Prusya 1795’te koalisyondan ayrıldı.'), 40, 'historical')]
    D['SPA'] = [
        ('empire', stability(55, 12), ('Bourbon Reforms', 'Bourbon Reformları'), ('Keep the American and European empire together.', 'Amerika ve Avrupa imparatorluğunu bir arada tutun.'), 100, 'historical'),
        ('france', wars(1), ('War of the Convention', 'Konvansiyon Savaşı'), ('Spain fought France in 1793–95.', 'İspanya 1793–95’te Fransa ile savaştı.'), 20, 'historical'),
        ('income', income_rank(4), ('American Silver', 'Amerikan Gümüşü'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['USA'] = [
        ('const', stability(65, 12), ('A More Perfect Union', 'Daha Mükemmel Bir Birlik'), ('Hold the new republic together under the Constitution.', 'Anayasa altında yeni cumhuriyeti bir arada tutun.'), 40, 'historical'),
        ('west', provs(8), ('Westward Expansion', 'Batıya Genişleme'), ('Grow towards the Mississippi.', 'Mississippi’ye doğru büyüyün.'), 140, 'historical'),
        ('trade', trade(5), ('Neutral Trade', 'Tarafsız Ticaret'), ('Trade with all sides.', 'Tüm taraflarla ticaret yapın.'), 80, 'historical'),
        ('peace', peace(60), ('Washington’s Neutrality', 'Washington’un Tarafsızlığı'), ('Stay out of the European wars.', 'Avrupa savaşlarının dışında kalın.'), 100, 'historical')]
    D['OTT'] = [
        ('selim', tech(2.5), ('Nizam-ı Cedid', 'Nizam-ı Cedid'), ('Selim III began modern military reforms.', 'III. Selim modern askeri reformlara başladı.'), 100, 'historical'),
        ('egypt', own_all(['egy_cairo', 'egy_delta', 'egy_upper_egypt']), ('Hold Egypt', 'Mısır’ı Elde Tutmak'), ('Bonaparte invaded Egypt in 1798.', 'Bonaparte 1798’de Mısır’ı işgal etti.'), 40, 'historical'),
        ('russia', wars(1), ('War with Russia', 'Rusya ile Savaş'), ('Withstand the Russian advance.', 'Rus ilerleyişine karşı koyun.'), 24, 'historical')]
    D['QNG'] = [
        ('qianlong', income_rank(1), ('High Qing', 'Yüksek Qing'), ('The Qing under Qianlong were the largest economy.', 'Qianlong dönemindeki Qing en büyük ekonomiydi.'), 100, 'historical'),
        ('stab', stability(65, 12), ('White Lotus Rebellion', 'Beyaz Nilüfer İsyanı'), ('Keep order after 1796.', '1796’dan sonra düzeni koruyun.'), 60, 'historical'),
        ('trade', trade(3), ('Canton System', 'Kanton Sistemi'), ('Trade through the single port of Canton.', 'Tek liman olan Kanton üzerinden ticaret yapın.'), 80, 'historical')]
    D['NLD'] = [
        ('stad', stability(55, 12), ('Patriots and Orangists', 'Yurtseverler ve Orangistler'), ('Keep the Republic together as revolution spreads.', 'Devrim yayılırken Cumhuriyet’i bir arada tutun.'), 20, 'historical'),
        ('trade', trade(6), ('Colonial Trade', 'Sömürge Ticareti'), ('Keep the East Indies trade.', 'Doğu Hint ticaretini sürdürün.'), 80, 'historical'),
        ('income', income_rank(6), ('Amsterdam Finance', 'Amsterdam Finansı'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['POL'] = [
        ('const', survive(24), ('Constitution of 3 May', '3 Mayıs Anayasası'), ('Poland adopted Europe’s first modern constitution in 1791.', 'Polonya 1791’de Avrupa’nın ilk modern anayasasını kabul etti.'), 24, 'historical'),
        ('army', army_rank(6), ('Kościuszko’s Army', 'Kościuszko’nun Ordusu'), ('Raise an army to defend the nation.', 'Ulusu savunmak için bir ordu kurun.'), 20, 'historical'),
        ('allies', allies(2), ('Seek Allies', 'Müttefik Aramak'), ('Find protectors against partition.', 'Paylaşıma karşı koruyucu bulun.'), 12, 'historical')]
    D['POR'] = [
        ('neutral', peace(40), ('Armed Neutrality', 'Silahlı Tarafsızlık'), ('Keep out of the continental wars as long as possible.', 'Kıta savaşlarının dışında mümkün olduğunca kalın.'), 60, 'historical'),
        ('gbr', ally('GBR'), ('The Oldest Alliance', 'En Eski İttifak'), ('Keep the alliance with Britain.', 'İngiltere ile ittifakı sürdürün.'), 20, 'historical'),
        ('brazil', own(['bra_minas_gerais', 'bra_maranhao'], 2), ('Gold of Brazil', 'Brezilya Altını'), ('Hold the colony of Brazil.', 'Brezilya kolonisini elinizde tutun.'), 100, 'historical')]
    D['SWE'] = [
        ('gustav', stability(55, 12), ('Gustavian Sweden', 'Gustavcı İsveç'), ('Gustav III strengthened royal power in 1772.', 'III. Gustav 1772’de kraliyet gücünü pekiştirdi.'), 40, 'historical'),
        ('finland', own(['fin_south_finland', 'fin_north_finland'], 2), ('Hold Finland', 'Finlandiya’yı Elde Tutmak'), ('Keep the eastern half of the realm.', 'Krallığın doğu yarısını elinizde tutun.'), 100, 'historical'),
        ('income', income_rank(8), ('Iron Exports', 'Demir İhracatı'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge')]
    D['MYS'] = [
        ('tipu', army_rank(5), ('Tipu Sultan’s Rockets', 'Tipu Sultan’ın Roketleri'), ('Mysore used rocket artillery against the British.', 'Mysore İngilizlere karşı roket topçusu kullandı.'), 40, 'historical'),
        ('war', wars(1), ('Anglo-Mysore Wars', 'İngiliz-Mysore Savaşları'), ('Resist British expansion.', 'İngiliz genişlemesine direnin.'), 40, 'historical'),
        ('trade', trade(3), ('Trade of Mysore', 'Mysore Ticareti'), ('Develop the economy.', 'Ekonomiyi geliştirin.'), 80, 'challenge')]
    D['JPN'] = [
        ('seclusion', peace(100), ('Sakoku', 'Sakoku'), ('Japan stayed closed to most foreign contact.', 'Japonya dış temasa büyük ölçüde kapalı kaldı.'), 150, 'historical'),
        ('income', income_rank(8), ('Edo Prosperity', 'Edo Refahı'), ('Raise income.', 'Geliri artırın.'), 120, 'challenge'),
        ('stab', stability(70, 12), ('Tokugawa Peace', 'Tokugawa Barışı'), ('Keep two centuries of peace.', 'İki yüzyıllık barışı sürdürün.'), 120, 'historical')]
    return D

def austerlitz():
    D = {}
    D['FRA'] = [
        ('victory', wars(2), ('Napoleon’s Campaigns', 'Napolyon’un Seferleri'), ('Win the wars of 1805–07.', '1805–07 savaşlarını kazanın.'), 24, 'historical'),
        ('italy', own(['ita_lombardy', 'ita_piedmont', 'ita_liguria'], 2), ('Hold Italy', 'İtalya’yı Elde Tutmak'), ('Keep the Italian dependencies.', 'İtalyan bağımlı devletlerini elinizde tutun.'), 40, 'historical'),
        ('rhine', ally('BAV'), ('Confederation of the Rhine', 'Ren Konfederasyonu'), ('Bind south German states to France (1806).', 'Güney Alman devletlerini Fransa’ya bağlayın (1806).'), 12, 'historical'),
        ('britain', ally('SPA'), ('Continental System', 'Kıta Ablukası'), ('Isolate Britain with allies.', 'Müttefiklerle İngiltere’yi yalıtın.'), 24, 'historical')]
    D['GBR'] = [
        ('trafalgar', navy(15), ('Command of the Sea', 'Denizlere Hâkimiyet'), ('Trafalgar, October 1805, secured British sea power.', 'Ekim 1805 Trafalgar İngiliz deniz gücünü pekiştirdi.'), 4, 'historical'),
        ('coalition', allies(2), ('Third Coalition', 'Üçüncü Koalisyon'), ('Build coalitions against France.', 'Fransa’ya karşı koalisyonlar kurun.'), 6, 'historical'),
        ('income', income_rank(1), ('Workshop of the World', 'Dünyanın Atölyesi'), ('Finance the war through trade.', 'Savaşı ticaretle finanse edin.'), 60, 'challenge')]
    D['AUT'] = [
        ('survive', survive(24), ('Survive Austerlitz', 'Austerlitz’i Atlatmak'), ('Austria lost at Austerlitz in December 1805.', 'Avusturya Aralık 1805’te Austerlitz’de yenildi.'), 24, 'historical'),
        ('italy', own(['ita_veneto', 'aut_tyrol'], 1), ('Venetia and Tyrol', 'Venetia ve Tirol'), ('Keep Venetia and the Tyrol.', 'Venetia ve Tirol’ü elinizde tutun.'), 4, 'historical'),
        ('army', army_rank(3), ('Archduke Charles’s Reforms', 'Arşidük Karl’ın Reformları'), ('Rebuild the army.', 'Orduyu yeniden kurun.'), 40, 'historical')]
    D['RUS'] = [
        ('allied', ally('AUT'), ('Alliance with Austria', 'Avusturya ile İttifak'), ('Alexander I joined Austria against France.', 'I. Aleksandr Fransa’ya karşı Avusturya’ya katıldı.'), 4, 'historical'),
        ('tilsit', wars(1), ('Eylau and Friedland', 'Eylau ve Friedland'), ('Win the wars against France.', 'Fransa’ya karşı savaşları kazanın.'), 24, 'historical'),
        ('ott', own(['rou_moldavia'], 1), ('Danubian Principalities', 'Tuna Prensillikleri'), ('Russia pressed the Ottomans in 1806–12.', 'Rusya 1806–12’de Osmanlıları sıkıştırdı.'), 40, 'historical')]
    D['PRU'] = [
        ('neutral', peace(8), ('Neutrality in 1805', '1805’te Tarafsızlık'), ('Prussia hesitated and stayed neutral until 1806.', 'Prusya duraksadı ve 1806’ya dek tarafsız kaldı.'), 8, 'historical'),
        ('jena', army_rank(3), ('Army of Frederick', 'Friedrich’in Ordusu'), ('The army was beaten at Jena–Auerstedt (1806); reform it.', 'Ordu 1806’da Jena-Auerstedt’te yenildi; reform edin.'), 12, 'historical'),
        ('reform', tech(3.0), ('Stein–Hardenberg Reforms', 'Stein–Hardenberg Reformları'), ('Modernise state and army.', 'Devleti ve orduyu modernleştirin.'), 60, 'historical')]
    D['SPA'] = [
        ('france', ally('FRA'), ('Alliance with France', 'Fransa ile İttifak'), ('Spain was allied with Napoleon in 1805.', 'İspanya 1805’te Napolyon’la müttefikti.'), 4, 'historical'),
        ('fleet', navy(10), ('Trafalgar', 'Trafalgar'), ('Spanish ships fought at Trafalgar; rebuild.', 'İspanyol gemileri Trafalgar’da savaştı; yeniden kurun.'), 12, 'historical'),
        ('stab', stability(55, 12), ('Godoy’s Spain', 'Godoy’un İspanyası'), ('Keep order at home.', 'Ülkede düzeni koruyun.'), 24, 'historical')]
    D['OTT'] = [
        ('selim', tech(2.8), ('Nizam-ı Cedid', 'Nizam-ı Cedid'), ('Selim III’s new army corps.', 'III. Selim’in yeni ordusu.'), 40, 'historical'),
        ('serb', stability(55, 12), ('Serbian Uprising', 'Sırp İsyanı'), ('Contain the revolt of 1804.', '1804 isyanını sınırlayın.'), 24, 'historical'),
        ('egypt', own_all(['egy_cairo', 'egy_delta', 'egy_upper_egypt']), ('Hold Egypt', 'Mısır’ı Elde Tutmak'), ('Muhammad Ali took power in Egypt from 1805.', 'Mehmed Ali 1805’ten itibaren Mısır’da iktidara geldi.'), 24, 'historical')]
    D['USA'] = [
        ('louisiana', provs(7), ('The Louisiana Purchase', 'Louisiana Satın Alımı'), ('Expand west after 1803.', '1803’ten sonra batıya doğru genişleyin.'), 80, 'historical'),
        ('trade', trade(5), ('Neutral Carrier', 'Tarafsız Taşıyıcı'), ('Trade with both sides.', 'Her iki tarafla ticaret yapın.'), 40, 'historical'),
        ('barbary', navy(3), ('Barbary Wars', 'Berberi Savaşları'), ('Protect trade in the Mediterranean.', 'Akdeniz’de ticareti koruyun.'), 20, 'historical')]
    D['SWE'] = [
        ('coalition', ally('GBR'), ('Alliance with Britain', 'İngiltere ile İttifak'), ('Gustav IV joined the Third Coalition.', 'IV. Gustav Üçüncü Koalisyon’a katıldı.'), 6, 'historical'),
        ('finland', own(['fin_south_finland', 'fin_north_finland'], 2), ('Hold Finland', 'Finlandiya’yı Elde Tutmak'), ('Russia took Finland in 1808–09.', 'Rusya 1808–09’da Finlandiya’yı aldı.'), 16, 'historical'),
        ('pom', own(['swe_gotaland'], 1), ('Defend the Realm', 'Krallığı Savunmak'), ('Keep core Sweden.', 'Çekirdek İsveç’i koruyun.'), 40, 'challenge')]
    D['POR'] = [
        ('neutral', peace(12), ('Walking the Tightrope', 'İp Üstünde Yürümek'), ('Portugal tried to stay neutral between Britain and France.', 'Portekiz İngiltere ile Fransa arasında tarafsız kalmaya çalıştı.'), 12, 'historical'),
        ('gbr', ally('GBR'), ('Ancient Alliance', 'Eski İttifak'), ('Keep the British alliance.', 'İngiliz ittifakını sürdürün.'), 12, 'historical'),
        ('brazil', own(['bra_minas_gerais'], 1), ('Brazil', 'Brezilya'), ('The court moved to Brazil in 1807.', 'Saray 1807’de Brezilya’ya taşındı.'), 40, 'historical')]
    D['NLD'] = [
        ('batavian', ally('FRA'), ('Batavian Republic', 'Batav Cumhuriyeti'), ('The Netherlands was a French satellite.', 'Hollanda bir Fransız uydusuydu.'), 4, 'historical'),
        ('trade', trade(4), ('Colonial Trade', 'Sömürge Ticareti'), ('Keep trade alive under the blockade.', 'Abluka altında ticareti sürdürün.'), 40, 'challenge'),
        ('stab', stability(55, 12), ('Order under Schimmelpenninck', 'Schimmelpenninck Altında Düzen'), ('Keep order.', 'Düzeni koruyun.'), 24, 'historical')]
    D['QNG'] = [
        ('jiaqing', stability(65, 12), ('Jiaqing Era', 'Jiaqing Dönemi'), ('Restore order after the White Lotus Rebellion.', 'Beyaz Nilüfer İsyanı sonrası düzeni sağlayın.'), 40, 'historical'),
        ('income', income_rank(1), ('Largest Economy', 'En Büyük Ekonomi'), ('Remain the richest empire.', 'En zengin imparatorluk olarak kalın.'), 100, 'challenge'),
        ('trade', trade(3), ('Canton Trade', 'Kanton Ticareti'), ('Trade through Canton.', 'Kanton üzerinden ticaret yapın.'), 80, 'historical')]
    D['JPN'] = [
        ('seclusion', peace(60), ('Seclusion Policy', 'Kapalı Kapı Politikası'), ('Avoid foreign entanglements.', 'Yabancı bağlantılardan kaçının.'), 80, 'historical'),
        ('income', income_rank(8), ('Rice Economy', 'Pirinç Ekonomisi'), ('Raise income.', 'Geliri artırın.'), 100, 'challenge'),
        ('stab', stability(70, 12), ('Tokugawa Order', 'Tokugawa Düzeni'), ('Keep the shogunate stable.', 'Şogunluğu istikrarlı tutun.'), 100, 'historical')]
    return D
