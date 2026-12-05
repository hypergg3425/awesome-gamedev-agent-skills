"""Hand-written modern_world goals (great and middle powers). Gameplay challenges reflecting widely understood public strategic aims."""
from lib import *

def B():
    D = {}
    D['USA'] = [
        ('lead', income_rank(1), ('Keep the Lead', 'Liderliği Koruyun'), ('Washington aims to remain the largest economy.', 'Vaşington dünyanın en büyük ekonomisi olarak kalmayı hedefler.'), 140),
        ('alliances', allies(5), ('A Web of Partners', 'Ortaklar Ağı'), ('Alliance networks are the core of US strategy.', 'İttifak ağları ABD stratejisinin özüdür.'), 80),
        ('tech', tech(4.7), ('Innovation Edge', 'Yenilikçilikte Üstünlük'), ('Maintain a technological edge through research and universities.', 'Araştırma ve üniversitelerle teknolojik üstünlüğü sürdürün.'), 120),
        ('army', army_rank(1), ('Strongest Army', 'En Güçlü Ordu'), ('Keep the most capable armed forces in the world.', 'Dünyanın en yetkin silahlı kuvvetlerini koruyun.'), 100),
        ('trade', trade(8), ('Open Markets', 'Açık Pazarlar'), ('Trade agreements underpin American influence.', 'Ticaret anlaşmaları Amerikan etkisinin dayanağıdır.'), 90)]
    D['CHN'] = [
        ('rank1', income_rank(1), ('The Largest Economy', 'En Büyük Ekonomi'), ('Beijing aims to match and surpass the largest economy.', 'Pekin en büyük ekonomiyi yakalamayı ve geçmeyi hedefler.'), 140),
        ('tech', tech(4.7), ('Technological Self-Reliance', 'Teknolojide Kendine Yeterlilik'), ('Domestic innovation is a stated national priority.', 'Yerli yenilik ilan edilmiş bir ulusal önceliktir.'), 120),
        ('rail', build(12, building='railway'), ('Belt and Road', 'Kuşak ve Yol'), ('Expand rail and transport infrastructure at home.', 'Yurt içinde demiryolu ve ulaşım altyapısını genişletin.'), 100),
        ('navy', navy(10), ('A Blue-Water Navy', 'Açık Deniz Donanması'), ('Build a navy able to protect sea lanes.', 'Deniz yollarını koruyabilecek bir donanma kurun.'), 120),
        ('trade', trade(10), ('Trade Partner of the World', 'Dünyanın Ticaret Ortağı'), ('Sign many trade agreements.', 'Çok sayıda ticaret anlaşması imzalayın.'), 100)]
    D['DEU'] = [
        ('top4', income_rank(4), ('Industrial Heart of Europe', "Avrupa'nın Sanayi Merkezi"), ('Keep a top-four economy in the world.', 'Dünyanın ilk dört ekonomisinden biri olarak kalın.'), 120),
        ('fact', build(10, building='factory'), ('Modern Manufacturing', 'Modern Üretim'), ('Renew and expand industrial capacity.', 'Sanayi kapasitesini yenileyin ve genişletin.'), 100),
        ('ally', allies(4), ('Anchor of the Alliance', 'İttifakın Dayanağı'), ('Germany works through alliances and partnerships.', 'Almanya ittifaklar ve ortaklıklar yoluyla hareket eder.'), 80),
        ('army', army_rank(8), ('A Capable Armed Force', 'Yetkin Bir Silahlı Kuvvet'), ('Modernise the armed forces and raise defence readiness.', 'Silahlı kuvvetleri modernleştirin, savunma hazırlığını artırın.'), 100),
        ('debt', debt(0), ('Fiscal Discipline', 'Mali Disiplin'), ('Stay free of public debt.', 'Kamu borcundan uzak durun.'), 60)]
    D['FRA'] = [
        ('top5', income_rank(4), ('Grandeur of France', 'Fransa Görkemi'), ('France seeks to stay among the leading economies.', 'Fransa önde gelen ekonomiler arasında kalmayı amaçlar.'), 120),
        ('army', army_rank(3), ('Strategic Autonomy', 'Stratejik Özerklik'), ('Maintain a leading, independent military capacity.', 'Önde gelen, bağımsız bir askeri kapasite sürdürün.'), 100),
        ('navy', navy(8), ('Overseas Presence', 'Denizaşırı Varlık'), ('Keep a fleet to cover overseas territories.', 'Denizaşırı topraklar için bir filo bulundurun.'), 100),
        ('ally', ally('DEU'), ('The Franco-German Engine', 'Fransız-Alman Motoru'), ('Cooperation with Berlin is the pillar of European policy.', 'Berlin ile işbirliği Avrupa politikasının temel direğidir.'), 40),
        ('culture', tech(4.6), ('Science and Industry', 'Bilim ve Sanayi'), ('Invest in research and advanced industry.', 'Araştırmaya ve ileri sanayiye yatırım yapın.'), 120)]
    D['GBR'] = [
        ('city', build(4, building='bank'), ('Global Financial Centre', 'Küresel Finans Merkezi'), ('Keep London a leading centre of finance.', 'Londra’yı önde gelen bir finans merkezi olarak koruyun.'), 90),
        ('top5', income_rank(5), ('Global Britain', 'Küresel Britanya'), ('Remain among the five largest economies.', 'En büyük beş ekonomi arasında kalın.'), 120),
        ('trade', trade(8), ('Trade Beyond Europe', "Avrupa'nın Ötesinde Ticaret"), ('Seek trade agreements across the world.', 'Dünya genelinde ticaret anlaşmaları arayın.'), 90),
        ('navy', navy(8), ('Carrier Strike Capability', 'Uçak Gemisi Gücü'), ('Maintain a significant, globally deployable navy.', 'Küresel görevlendirilebilir, güçlü bir donanma sürdürün.'), 100),
        ('ally', ally('USA'), ('Special Relationship', 'Özel İlişki'), ('The alliance with Washington is central to British security.', 'Vaşington ile ittifak Britanya güvenliğinin merkezindedir.'), 20)]
    D['IND'] = [
        ('top3', income_rank(3), ('Third Largest Economy', 'Üçüncü Büyük Ekonomi'), ('New Delhi targets a top-three economy.', 'Yeni Delhi ilk üç ekonomi arasına girmeyi hedefler.'), 140),
        ('dev', dev_gain(40), ('Development for All', 'Herkes İçin Kalkınma'), ('Raise development across a huge and varied country.', 'Çok geniş ve çeşitli bir ülkede kalkınmayı artırın.'), 120),
        ('tech', tech(3.8), ('Digital India', 'Dijital Hindistan'), ('Close the technology gap with leading economies.', 'Önde gelen ekonomilerle teknoloji farkını kapatın.'), 120),
        ('multi', allies(3), ('Strategic Autonomy', 'Stratejik Özerklik'), ('Build several partnerships without joining a single bloc.', 'Tek bir bloğa girmeden birden çok ortaklık kurun.'), 100),
        ('rail', build(10, building='railway'), ('Connecting the Subcontinent', 'Alt Kıtayı Bağlamak'), ('Expand the railway network.', 'Demiryolu ağını genişletin.'), 110)]
    D['JPN'] = [
        ('econ', income_rank(5), ('Stable Economic Power', 'İstikrarlı Ekonomik Güç'), ('Preserve a top-five economy despite an ageing population.', 'Yaşlanan nüfusa rağmen ilk beş ekonomide kalın.'), 120),
        ('tech', tech(4.8), ('Robotics and Precision Industry', 'Robotik ve Hassas Sanayi'), ('Stay at the technological frontier.', 'Teknolojinin sınırında kalın.'), 120),
        ('usa', ally('USA'), ('Alliance with Washington', 'Vaşington ile İttifak'), ('Security cooperation with the United States anchors Japan.', 'ABD ile güvenlik işbirliği Japonya’nın dayanağıdır.'), 20),
        ('navy', navy(8), ('Maritime Defence', 'Deniz Savunması'), ('Maintain a capable navy for an island nation.', 'Bir ada ülkesi için yetkin bir donanma sürdürün.'), 100),
        ('peace', peace(80), ('Peaceful Nation', 'Barışçıl Ulus'), ('Stay out of war for twenty years.', 'Yirmi yıl savaşın dışında kalın.'), 100)]
    D['ITA'] = [
        ('econ', income_rank(7), ('Return to Growth', 'Büyümeye Dönüş'), ('Italy seeks to climb back up the economic table.', 'İtalya ekonomik sıralamada yukarı çıkmak ister.'), 120),
        ('med', navy(5), ('Mare Nostrum', 'Akdeniz’de Varlık'), ('Maintain a presence in the central Mediterranean.', 'Orta Akdeniz’de varlığınızı sürdürün.'), 100),
        ('debt', stability(70, 12), ('Stable Government', 'İstikrarlı Yönetim'), ('Deliver steady government for a decade.', 'Üç yıl boyunca istikrarlı yönetim sağlayın.'), 100),
        ('culture', build(8, category='social'), ('Heritage and Learning', 'Miras ve Eğitim'), ('Invest in culture, universities and hospitals.', 'Kültüre, üniversitelere ve hastanelere yatırım yapın.'), 110),
        ('trade', trade(6), ('Made in Italy', 'İtalyan Malı'), ('Open export markets for fashion, food and machinery.', 'Moda, gıda ve makine için ihracat pazarları açın.'), 90)]
    D['CAN'] = [
        ('econ', income_rank(8), ('Resource and Services Power', 'Kaynak ve Hizmet Gücü'), ('Hold a place among the eight largest economies.', 'En büyük sekiz ekonomi arasında yer alın.'), 120),
        ('trade', trade(7), ('Trading Nation', 'Ticaret Ulusu'), ('Diversify export markets beyond the closest neighbour.', 'İhracat pazarlarını en yakın komşunun ötesine çeşitlendirin.'), 90),
        ('dev', dev_gain(60), ('Opening the North', 'Kuzeyi Açmak'), ('Develop the vast northern provinces.', 'Geniş kuzey eyaletlerini geliştirin.'), 130),
        ('peace', peace(60), ('Peacekeeper', 'Barış Gücü'), ('Remain at peace while working with allies.', 'Müttefiklerle çalışırken barışta kalın.'), 100)]
    D['BRA'] = [
        ('econ', income_rank(7), ('Largest of South America', 'Güney Amerika’nın En Büyüğü'), ('Brazil seeks a top-seven economy.', 'Brezilya ilk yedi ekonomi arasına girmeyi hedefler.'), 130),
        ('rail', build(10, category='infrastructure'), ('Opening the Interior', 'İç Bölgeleri Açmak'), ('Roads, rails and ports to move harvests to market.', 'Hasadı pazara ulaştıracak yollar, raylar, limanlar.'), 110),
        ('trade', trade(7), ('Agricultural Powerhouse', 'Tarım Devi'), ('Win export markets for food and minerals.', 'Gıda ve madenler için ihracat pazarları kazanın.'), 100),
        ('bloc', allies(3), ('Voice of the Global South', 'Küresel Güney’in Sesi'), ('Lead a broad set of partnerships in the developing world.', 'Gelişmekte olan dünyada geniş bir ortaklıklar kümesine öncülük edin.'), 110),
        ('stab', stability(65, 12), ('Social Peace', 'Toplumsal Barış'), ('Keep stability through reform and growth.', 'Reform ve büyümeyle istikrarı koruyun.'), 100)]
    D['ESP'] = [
        ('econ', income_rank(9), ('Spanish Recovery', 'İspanya’nın Toparlanması'), ('Climb into the top ten economies.', 'İlk on ekonomi arasına girin.'), 110),
        ('tour', build(6, building='port'), ('Gateway to Two Seas', 'İki Denize Açılan Kapı'), ('Expand ports for trade and tourism.', 'Ticaret ve turizm için limanları genişletin.'), 100),
        ('tech', tech(4.5), ('Green Transition', 'Yeşil Dönüşüm'), ('Invest in renewable technology.', 'Yenilenebilir teknolojiye yatırım yapın.'), 120),
        ('ally', allies(4), ('European and Atlantic Anchor', 'Avrupa ve Atlantik Dayanağı'), ('Keep close ties with partners on both sides of the Atlantic.', 'Atlantik’in iki yakasındaki ortaklarla yakın bağlar sürdürün.'), 80)]
    D['MEX'] = [
        ('econ', income_rank(9), ('A Top-Ten Economy', 'İlk On Ekonomi'), ('Mexico seeks to rise in the global economic ranking.', 'Meksika küresel ekonomik sıralamada yükselmeyi hedefler.'), 120),
        ('fact', build(8, building='factory'), ('Nearshoring Boom', 'Yakın Üretim Atılımı'), ('Expand factories for export to the north.', 'Kuzeye ihracat için fabrikaları artırın.'), 100),
        ('trade', trade(7), ('Hub of the Americas', 'Amerikalar’ın Merkezi'), ('Sign trade deals across the hemisphere.', 'Yarım küre genelinde ticaret anlaşmaları yapın.'), 90),
        ('stab', stability(65, 12), ('Security and Order', 'Güvenlik ve Düzen'), ('Improve public order and keep stability.', 'Kamu düzenini iyileştirin ve istikrarı koruyun.'), 100)]
    D['RUS'] = [
        ('econ', income_rank(8), ('Diversified Economy', 'Çeşitlendirilmiş Ekonomi'), ('Broaden the economy beyond energy exports.', 'Ekonomiyi enerji ihracatının ötesine genişletin.'), 130),
        ('dev', dev_gain(100), ('Developing the Far East', 'Uzak Doğu’yu Geliştirmek'), ('Raise development across the vast eastern regions.', 'Geniş doğu bölgelerinde kalkınmayı artırın.'), 140),
        ('bloc', allies(4), ('Eurasian Partnerships', 'Avrasya Ortaklıkları'), ('Deepen cooperation with neighbours and partners.', 'Komşular ve ortaklarla işbirliğini derinleştirin.'), 100),
        ('army', army_rank(2), ('Armed Forces Reform', 'Silahlı Kuvvetler Reformu'), ('Keep one of the two strongest militaries.', 'En güçlü iki ordudan birini koruyun.'), 100),
        ('tech', tech(4.5), ('Technological Sovereignty', 'Teknolojik Egemenlik'), ('Reduce dependence on imported technology.', 'İthal teknolojiye bağımlılığı azaltın.'), 120)]
    D['KOR'] = [
        ('econ', income_rank(10), ('Miracle on the Han', 'Han Nehri Mucizesi'), ('Climb into the top ten economies.', 'İlk on ekonomi arasına girin.'), 110),
        ('tech', tech(4.8), ('Semiconductor Superpower', 'Yarı İletken Süper Gücü'), ('Lead in electronics and advanced technology.', 'Elektronik ve ileri teknolojide öncü olun.'), 110),
        ('usa', ally('USA'), ('Security Alliance', 'Güvenlik İttifakı'), ('The alliance with the United States underpins deterrence.', 'ABD ile ittifak caydırıcılığın temelidir.'), 20),
        ('army', army_rank(6), ('Deterrence', 'Caydırıcılık'), ('Keep a modern, ready army.', 'Modern ve hazır bir ordu bulundurun.'), 100),
        ('trade', trade(8), ('Export-led Growth', 'İhracata Dayalı Büyüme'), ('Win markets across the world.', 'Dünya genelinde pazarlar kazanın.'), 90)]
    D['AUS'] = [
        ('econ', income_rank(12), ('Lucky Country', 'Şanslı Ülke'), ('Rise in the economic rankings on minerals and services.', 'Madenler ve hizmetlerle ekonomik sıralamada yükselin.'), 120),
        ('trade', trade(8), ('Asia-Pacific Trade', 'Asya-Pasifik Ticareti'), ('Sign trade agreements around the Pacific.', 'Pasifik çevresinde ticaret anlaşmaları imzalayın.'), 90),
        ('mine', build(8, building='mine'), ('Mining Boom', 'Madencilik Atılımı'), ('Open new mines for export.', 'İhracat için yeni madenler açın.'), 100),
        ('navy', navy(5), ('Securing Sea Lanes', 'Deniz Yollarını Güvenceye Almak'), ('Build up the navy in step with regional partners.', 'Bölgesel ortaklarla birlikte donanmayı güçlendirin.'), 100)]
    D['IDN'] = [
        ('econ', income_rank(10), ('Archipelago Giant', 'Takımada Devi'), ('Indonesia aims to rank among the ten largest economies.', 'Endonezya ilk on ekonomi arasında yer almayı hedefler.'), 130),
        ('port', build(8, building='port'), ('Maritime Axis', 'Deniz Ekseni'), ('Connect the islands through ports.', 'Adaları limanlarla birbirine bağlayın.'), 110),
        ('stab', stability(65, 12), ('Unity in Diversity', 'Çeşitlilikte Birlik'), ('Hold a diverse archipelago together.', 'Çeşitli bir takımadayı bir arada tutun.'), 100),
        ('trade', trade(7), ('Non-Aligned Trader', 'Bağlantısız Tüccar'), ('Trade widely and avoid exclusive blocs.', 'Geniş ticaret yapın, dışlayıcı bloklardan kaçının.'), 100)]
    D['NLD'] = [
        ('port', build(6, building='port'), ('Gateway to Europe', 'Avrupa’nın Kapısı'), ('Expand port capacity around the Rhine delta.', 'Ren deltası çevresinde liman kapasitesini artırın.'), 90),
        ('trade', trade(9), ('Trading Nation', 'Ticaret Ulusu'), ('A small country that lives by trade.', 'Ticaretle yaşayan küçük bir ülke.'), 90),
        ('tech', tech(4.7), ('Agri-tech and Water Engineering', 'Tarım Teknolojisi ve Su Mühendisliği'), ('Lead in applied technology.', 'Uygulamalı teknolojide öncü olun.'), 110),
        ('ally', allies(4), ('Atlantic and European', 'Atlantik ve Avrupa'), ('Anchor security in alliances.', 'Güvenliği ittifaklara dayandırın.'), 80)]
    D['TUR'] = [
        ('top15', income_rank(15), ('Regional Power', 'Bölgesel Güç'), ('Ankara aims for a top-fifteen economy.', 'Ankara ilk on beş ekonomi arasına girmeyi hedefler.'), 100),
        ('bal', allies(3), ('Balanced Alliances', 'Dengeli İttifaklar'), ('Maintain several partnerships rather than depend on one.', 'Tek bir ortağa bağımlı kalmak yerine birçok ortaklık sürdürün.'), 90),
        ('rail', build(10, category='infrastructure'), ('Bridge Between Continents', 'Kıtalar Arasında Köprü'), ('Build transport links between Europe and Asia.', 'Avrupa ile Asya arasında ulaşım bağları kurun.'), 100),
        ('army', army_rank(8), ('Domestic Defence Industry', 'Yerli Savunma Sanayii'), ('Build capable, home-produced armed forces.', 'Yetkin, yerli üretime dayanan silahlı kuvvetler kurun.'), 100),
        ('trade', trade(8), ('Trade Corridor', 'Ticaret Koridoru'), ('Sign trade agreements across Europe, Asia and Africa.', 'Avrupa, Asya ve Afrika’da ticaret anlaşmaları imzalayın.'), 100)]
    D['POL'] = [
        ('army', army_rank(5), ('Eastern Shield', 'Doğu Kalkanı'), ('Poland is rapidly raising its military strength.', 'Polonya askeri gücünü hızla artırıyor.'), 100),
        ('econ', income_rank(14), ('Central European Tiger', 'Orta Avrupa Kaplanı'), ('Keep up its record of fast growth.', 'Hızlı büyüme çizgisini sürdürün.'), 110),
        ('usa', ally('USA'), ('Transatlantic Guarantee', 'Transatlantik Güvence'), ('A close security tie with the United States.', 'ABD ile yakın güvenlik bağı.'), 30),
        ('rail', build(8, category='infrastructure'), ('Transit Country', 'Transit Ülke'), ('Expand roads and railways on the east-west axis.', 'Doğu-batı ekseninde yolları ve demiryollarını genişletin.'), 100)]
    D['SAU'] = [
        ('div', income_rank(14), ('Vision for Diversification', 'Çeşitlendirme Vizyonu'), ('Grow the economy beyond oil.', 'Ekonomiyi petrolün ötesine büyütün.'), 110),
        ('ind', build(8, building='factory'), ('New Industries', 'Yeni Sanayiler'), ('Build factories and logistics hubs.', 'Fabrikalar ve lojistik merkezleri kurun.'), 100),
        ('gcc', allies(3), ('Gulf Cooperation', 'Körfez İşbirliği'), ('Strengthen security ties with the Gulf neighbours.', 'Körfez komşularıyla güvenlik bağlarını güçlendirin.'), 80),
        ('tech', tech(4.5), ('Knowledge Economy', 'Bilgi Ekonomisi'), ('Invest in universities and technology.', 'Üniversitelere ve teknolojiye yatırım yapın.'), 120)]
    D['CHE'] = [
        ('neutral', peace(120), ('Armed Neutrality', 'Silahlı Tarafsızlık'), ('Switzerland stays out of wars.', 'İsviçre savaşların dışında kalır.'), 130),
        ('bank', build(4, building='bank'), ('Financial Centre', 'Finans Merkezi'), ('Keep Swiss banking among the best.', 'İsviçre bankacılığını en iyiler arasında tutun.'), 90),
        ('tech', tech(4.8), ('Precision and Pharma', 'Hassasiyet ve İlaç'), ('Lead in precision industry and research.', 'Hassas sanayi ve araştırmada öncü olun.'), 110),
        ('trade', trade(9), ('Bilateral Path', 'İkili Anlaşmalar Yolu'), ('Reach many trade agreements without joining alliances.', 'İttifaklara girmeden çok sayıda ticaret anlaşmasına varın.'), 100),
        ('stab', stability(80, 16), ('Direct Democracy', 'Doğrudan Demokrasi'), ('Keep very high stability.', 'Çok yüksek istikrarı koruyun.'), 100)]
    D['TWN'] = [
        ('chip', tech(4.8), ('Silicon Island', 'Silikon Ada'), ('Lead the world in advanced chip manufacturing.', 'İleri çip üretiminde dünyaya öncülük edin.'), 110),
        ('trade', trade(8), ('Global Supply Chains', 'Küresel Tedarik Zincirleri'), ('Keep many trade partners.', 'Çok sayıda ticaret ortağı bulundurun.'), 90),
        ('econ', income_rank(18), ('Economic Resilience', 'Ekonomik Dayanıklılık'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('def', army_rank(12), ('Self-Defence', 'Öz Savunma'), ('Maintain a capable defensive force.', 'Yetkin bir savunma gücü sürdürün.'), 100)]
    D['IRL'] = [
        ('tech', tech(4.8), ('Tech Hub of Europe', 'Avrupa’nın Teknoloji Merkezi'), ('Attract advanced industry.', 'İleri sanayiyi çekin.'), 110),
        ('econ', income_rank(16), ('Celtic Tiger', 'Kelt Kaplanı'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('neutral', peace(100), ('Military Neutrality', 'Askeri Tarafsızlık'), ('Stay out of wars.', 'Savaşların dışında kalın.'), 120),
        ('trade', trade(8), ('Open Economy', 'Açık Ekonomi'), ('Trade widely.', 'Geniş ticaret yapın.'), 90)]
    D['ISR'] = [
        ('tech', tech(4.8), ('Start-up Nation', 'Girişimci Ulus'), ('Lead in high technology.', 'Yüksek teknolojide öncü olun.'), 100),
        ('army', army_rank(14), ('Qualitative Edge', 'Nitelik Üstünlüğü'), ('Keep a technologically advanced army.', 'Teknolojik olarak gelişmiş bir ordu bulundurun.'), 100),
        ('usa', ally('USA'), ('Strategic Partnership', 'Stratejik Ortaklık'), ('Seek a formal alliance with the United States.', 'ABD ile resmi bir ittifak arayın.'), 60),
        ('trade', trade(7), ('Regional Integration', 'Bölgesel Bütünleşme'), ('Expand trade agreements with neighbours and partners.', 'Komşular ve ortaklarla ticaret anlaşmalarını artırın.'), 100)]
    D['SWE'] = [
        ('tech', tech(4.8), ('Innovation Nation', 'Yenilikçi Ulus'), ('Lead in innovation and engineering.', 'Yenilik ve mühendislikte öncü olun.'), 110),
        ('welfare', build(8, category='social'), ('Welfare State', 'Refah Devleti'), ('Invest in schools and hospitals.', 'Okullara ve hastanelere yatırım yapın.'), 100),
        ('nato', allies(3), ('Joining the Western Alliance', 'Batı İttifakına Katılım'), ('Build firm security ties with neighbours and partners.', 'Komşular ve ortaklarla sağlam güvenlik bağları kurun.'), 80),
        ('stab', stability(80, 16), ('Consensus Society', 'Uzlaşma Toplumu'), ('Hold very high stability.', 'Çok yüksek istikrarı koruyun.'), 100)]
    D['ARE'] = [
        ('div', income_rank(20), ('Post-Oil Economy', 'Petrol Sonrası Ekonomi'), ('Diversify into finance, trade and tourism.', 'Finansa, ticarete ve turizme çeşitlenin.'), 100),
        ('port', build(5, building='port'), ('Global Logistics Hub', 'Küresel Lojistik Merkezi'), ('Expand ports and logistics.', 'Limanları ve lojistiği genişletin.'), 90),
        ('trade', trade(9), ('Trading Crossroads', 'Ticaret Kavşağı'), ('Sign many trade agreements.', 'Çok sayıda ticaret anlaşması imzalayın.'), 90),
        ('tech', tech(4.8), ('Future Economy', 'Geleceğin Ekonomisi'), ('Invest in technology and research.', 'Teknolojiye ve araştırmaya yatırım yapın.'), 110)]
    D['AUT'] = [
        ('neutral', peace(100), ('Neutral Austria', 'Tarafsız Avusturya'), ('Keep out of wars.', 'Savaşların dışında kalın.'), 120),
        ('econ', income_rank(22), ('Alpine Prosperity', 'Alp Refahı'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('trade', trade(7), ('Danube Trade', 'Tuna Ticareti'), ('Trade with neighbours on the Danube and beyond.', 'Tuna çevresindeki ve ötesindeki komşularla ticaret yapın.'), 90),
        ('culture', build(5, category='social'), ('Culture and Learning', 'Kültür ve Öğrenim'), ('Invest in universities and cultural institutions.', 'Üniversitelere ve kültür kurumlarına yatırım yapın.'), 100)]
    D['ARG'] = [
        ('debt', stability(65, 12), ('Macroeconomic Stability', 'Makroekonomik İstikrar'), ('Argentina aims to tame the boom-and-bust cycle.', 'Arjantin ekonomik dalgalanmaları dizginlemeyi hedefler.'), 100),
        ('econ', income_rank(22), ('Return to the Top Table', 'Üst Sıralara Dönüş'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('trade', trade(6), ('Pampas Exports', 'Pampa İhracatı'), ('Win export markets for grain and beef.', 'Tahıl ve et için ihracat pazarları kazanın.'), 100),
        ('flk', control(['flk_falkland_is'], 1), ('Diplomatic Claim', 'Diplomatik İddia'), ('Pursue the long-standing claim over the South Atlantic islands by lawful, measured means.', 'Güney Atlantik adaları üzerindeki uzun süreli iddiayı ölçülü ve meşru yollarla sürdürün.'), 200)]
    D['BEL'] = [
        ('port', build(4, building='port'), ('Port of Antwerp', 'Anvers Limanı'), ('Keep the ports competitive.', 'Limanları rekabetçi tutun.'), 90),
        ('trade', trade(8), ('Capital of Europe', 'Avrupa’nın Başkenti'), ('A small country at the centre of European diplomacy.', 'Avrupa diplomasisinin merkezinde küçük bir ülke.'), 90),
        ('tech', tech(4.6), ('Chemistry and Biotech', 'Kimya ve Biyoteknoloji'), ('Invest in research.', 'Araştırmaya yatırım yapın.'), 110),
        ('ally', allies(4), ('Allied by Geography', 'Coğrafyanın Müttefiki'), ('Keep close alliances.', 'Yakın ittifaklar sürdürün.'), 80)]
    D['NOR'] = [
        ('oil', treasury(4000), ('Sovereign Wealth', 'Egemen Servet'), ('Save the energy revenue for the future.', 'Enerji gelirlerini gelecek için biriktirin.'), 120),
        ('econ', income_rank(24), ('Prosperous North', 'Zengin Kuzey'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('tech', tech(4.7), ('Green Energy Leader', 'Yeşil Enerji Öncüsü'), ('Lead in clean technology.', 'Temiz teknolojide öncü olun.'), 110),
        ('navy', navy(4), ('Northern Waters', 'Kuzey Suları'), ('Guard the northern seas.', 'Kuzey denizlerini koruyun.'), 100)]
    D['ZAF'] = [
        ('econ', income_rank(25), ('Africa’s Industrial Core', 'Afrika’nın Sanayi Çekirdeği'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('stab', stability(65, 12), ('Rainbow Nation', 'Gökkuşağı Ulusu'), ('Strengthen cohesion and stability.', 'Toplumsal bütünlüğü ve istikrarı güçlendirin.'), 100),
        ('rail', build(8, category='infrastructure'), ('Power and Transport', 'Enerji ve Ulaşım'), ('Repair and expand infrastructure.', 'Altyapıyı onarın ve genişletin.'), 100),
        ('trade', trade(6), ('Gateway to the Continent', 'Kıtaya Açılan Kapı'), ('Be a hub for African trade.', 'Afrika ticaretinin merkezi olun.'), 100)]
    D['DNK'] = [
        ('green', tech(4.7), ('Wind and Design', 'Rüzgâr ve Tasarım'), ('Lead in green technology.', 'Yeşil teknolojide öncü olun.'), 110),
        ('trade', trade(7), ('Open Trading State', 'Açık Ticaret Devleti'), ('Trade across the Baltic and beyond.', 'Baltık’ta ve ötesinde ticaret yapın.'), 90),
        ('stab', stability(80, 16), ('Trust Society', 'Güven Toplumu'), ('Hold very high stability.', 'Çok yüksek istikrarı koruyun.'), 100),
        ('ally', allies(4), ('Nordic and Atlantic', 'İskandinav ve Atlantik'), ('Strengthen security partnerships.', 'Güvenlik ortaklıklarını güçlendirin.'), 80)]
    D['MYS'] = [
        ('econ', income_rank(25), ('Developed Nation Vision', 'Gelişmiş Ülke Vizyonu'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('tech', tech(3.8), ('Digital Corridor', 'Dijital Koridor'), ('Develop an electronics and digital economy.', 'Elektronik ve dijital bir ekonomi geliştirin.'), 120),
        ('port', build(5, building='port'), ('Strait Trade', 'Boğaz Ticareti'), ('Expand ports on the busiest shipping lane.', 'En işlek deniz yolu üzerinde limanları genişletin.'), 100),
        ('trade', trade(7), ('ASEAN Hub', 'ASEAN Merkezi'), ('Trade across Southeast Asia.', 'Güneydoğu Asya genelinde ticaret yapın.'), 100)]
    D['COL'] = [
        ('econ', income_rank(28), ('Andean Growth', 'And Büyümesi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('stab', stability(65, 12), ('Lasting Peace', 'Kalıcı Barış'), ('Consolidate stability across all regions.', 'Tüm bölgelerde istikrarı pekiştirin.'), 100),
        ('rail', build(8, category='infrastructure'), ('Connecting the Andes', 'Andları Bağlamak'), ('Build roads and ports.', 'Yollar ve limanlar inşa edin.'), 110),
        ('trade', trade(6), ('Pacific Alliance', 'Pasifik İttifakı'), ('Trade with Pacific partners.', 'Pasifik ortaklarıyla ticaret yapın.'), 100)]
    D['PHL'] = [
        ('econ', income_rank(28), ('Rising Tiger', 'Yükselen Kaplan'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('port', build(6, building='port'), ('Island Connectivity', 'Adalar Arası Bağlantı'), ('Connect the islands.', 'Adaları birbirine bağlayın.'), 110),
        ('usa', ally('USA'), ('Security Partner', 'Güvenlik Ortağı'), ('Deepen cooperation with the United States.', 'ABD ile işbirliğini derinleştirin.'), 40),
        ('navy', navy(3), ('Maritime Domain', 'Deniz Alanı'), ('Build coast-guard and naval capacity.', 'Sahil güvenlik ve deniz kapasitesi geliştirin.'), 100)]
    D['VNM'] = [
        ('econ', income_rank(28), ('Doi Moi Continues', 'Yenilenme Sürüyor'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('fact', build(8, building='factory'), ('Factory of Asia', 'Asya’nın Fabrikası'), ('Expand manufacturing.', 'İmalatı genişletin.'), 100),
        ('trade', trade(8), ('Diversified Trade', 'Çeşitlendirilmiş Ticaret'), ('Sign trade agreements with many partners.', 'Birçok ortakla ticaret anlaşması imzalayın.'), 100),
        ('bal', allies(2), ('Bamboo Diplomacy', 'Bambu Diplomasisi'), ('Keep balanced partnerships with major powers.', 'Büyük güçlerle dengeli ortaklıklar sürdürün.'), 100)]
    D['IRN'] = [
        ('econ', income_rank(28), ('Economic Resilience', 'Ekonomik Dayanıklılık'), ('Grow despite external pressure.', 'Dış baskıya rağmen büyüyün.'), 120),
        ('trade', trade(5), ('Trade Partners', 'Ticaret Ortakları'), ('Secure trade agreements with willing partners.', 'İstekli ortaklarla ticaret anlaşmaları yapın.'), 100),
        ('tech', tech(3.8), ('Science and Engineering', 'Bilim ve Mühendislik'), ('Raise technology through domestic universities.', 'Yerli üniversitelerle teknolojiyi yükseltin.'), 120),
        ('army', army_rank(14), ('Defensive Depth', 'Savunma Derinliği'), ('Maintain a strong defensive force.', 'Güçlü bir savunma gücü sürdürün.'), 100)]
    D['BGD'] = [
        ('econ', income_rank(30), ('Growth Story', 'Büyüme Öyküsü'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('fact', build(6, building='factory'), ('Garment Powerhouse', 'Hazır Giyim Gücü'), ('Expand manufacturing.', 'İmalatı genişletin.'), 100),
        ('hos', build(5, building='hospital'), ('Healthy Delta', 'Sağlıklı Delta'), ('Improve health care.', 'Sağlık hizmetlerini iyileştirin.'), 110),
        ('trade', trade(5), ('Open Markets', 'Açık Pazarlar'), ('Sign trade agreements.', 'Ticaret anlaşmaları imzalayın.'), 100)]
    D['THA'] = [
        ('econ', income_rank(30), ('Upper-Income Thailand', 'Yüksek Gelirli Tayland'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('rail', build(6, category='infrastructure'), ('Regional Hub', 'Bölgesel Merkez'), ('Link the mainland with rails and roads.', 'Anakarayı raylar ve yollarla bağlayın.'), 110),
        ('bal', allies(2), ('Bamboo Diplomacy', 'Bambu Diplomasisi'), ('Keep balanced partnerships.', 'Dengeli ortaklıklar sürdürün.'), 100),
        ('stab', stability(65, 12), ('Steady Rule', 'İstikrarlı Yönetim'), ('Hold stability for three years.', 'Üç yıl istikrarı koruyun.'), 100)]
    D['PAK'] = [
        ('econ', income_rank(30), ('Economic Revival', 'Ekonomik Canlanma'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('stab', stability(65, 12), ('Stability First', 'Önce İstikrar'), ('Hold stability for three years.', 'Üç yıl istikrarı koruyun.'), 110),
        ('rail', build(6, category='infrastructure'), ('Trade Corridor', 'Ticaret Koridoru'), ('Build roads, rails and ports.', 'Yollar, raylar ve limanlar inşa edin.'), 110),
        ('ally', allies(2), ('Trusted Partners', 'Güvenilir Ortaklar'), ('Keep close, lasting alliances.', 'Yakın ve kalıcı ittifaklar sürdürün.'), 80)]
    D['ROU'] = [
        ('econ', income_rank(32), ('Catching Up', 'Yakalama'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('rail', build(6, category='infrastructure'), ('Modern Transport', 'Modern Ulaşım'), ('Build roads and rails.', 'Yollar ve raylar inşa edin.'), 100),
        ('ally', allies(4), ('Euro-Atlantic Anchor', 'Avrupa-Atlantik Dayanağı'), ('Strengthen security ties.', 'Güvenlik bağlarını güçlendirin.'), 80),
        ('port', build(3, building='port'), ('Black Sea Gateway', 'Karadeniz Kapısı'), ('Expand port capacity.', 'Liman kapasitesini artırın.'), 100)]
    D['PRT'] = [
        ('econ', income_rank(34), ('Atlantic Opening', 'Atlantik’e Açılım'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('port', build(5, building='port'), ('Maritime Tradition', 'Denizcilik Geleneği'), ('Expand ports.', 'Limanları genişletin.'), 100),
        ('tech', tech(4.5), ('Green Energy', 'Yeşil Enerji'), ('Invest in clean energy.', 'Temiz enerjiye yatırım yapın.'), 110),
        ('trade', trade(6), ('Lusophone Ties', 'Portekizce Konuşan Dünya Bağları'), ('Trade across Atlantic partners.', 'Atlantik ortaklarıyla ticaret yapın.'), 100)]
    D['NZL'] = [
        ('trade', trade(7), ('Pacific Trader', 'Pasifik Tüccarı'), ('Reach many trade agreements.', 'Çok sayıda ticaret anlaşmasına varın.'), 90),
        ('stab', stability(80, 16), ('Clean and Green', 'Temiz ve Yeşil'), ('Hold very high stability.', 'Çok yüksek istikrarı koruyun.'), 100),
        ('farm', build(5, building='farm'), ('Pastoral Powerhouse', 'Tarım ve Hayvancılık Gücü'), ('Expand farming exports.', 'Tarım ihracatını artırın.'), 100),
        ('peace', peace(100), ('Quiet Corner', 'Sessiz Köşe'), ('Stay out of wars.', 'Savaşların dışında kalın.'), 120)]
    D['EGY'] = [
        ('econ', income_rank(32), ('New Capital, New Economy', 'Yeni Başkent, Yeni Ekonomi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('canal', build(4, building='canal'), ('Crossroads of Trade', 'Ticaretin Kavşağı'), ('Develop canals and ports.', 'Kanalları ve limanları geliştirin.'), 110),
        ('dev', dev_gain(30), ('Development of the Delta', 'Delta’nın Kalkınması'), ('Raise development.', 'Gelişmişliği artırın.'), 120),
        ('mediator', allies(3), ('Regional Mediator', 'Bölgesel Arabulucu'), ('Hold balanced partnerships.', 'Dengeli ortaklıklar sürdürün.'), 100)]
    D['CZE'] = [
        ('econ', income_rank(34), ('Industrial Heartland', 'Sanayi Bölgesi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('fact', build(5, building='factory'), ('Automotive Excellence', 'Otomotivde Mükemmellik'), ('Expand manufacturing.', 'İmalatı genişletin.'), 100),
        ('tech', tech(4.6), ('Research Base', 'Araştırma Tabanı'), ('Invest in research.', 'Araştırmaya yatırım yapın.'), 110),
        ('ally', allies(4), ('Visegrad and Beyond', 'Vişegrad ve Ötesi'), ('Keep close partnerships in the region.', 'Bölgede yakın ortaklıklar sürdürün.'), 80)]
    D['CHL'] = [
        ('econ', income_rank(36), ('Andean Stability', 'And Dağlarında İstikrar'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('mine', build(5, building='mine'), ('Copper and Lithium', 'Bakır ve Lityum'), ('Expand mining.', 'Madenciliği genişletin.'), 100),
        ('trade', trade(8), ('Open Trade', 'Açık Ticaret'), ('Sign many trade agreements.', 'Çok sayıda ticaret anlaşması imzalayın.'), 90),
        ('port', build(4, building='port'), ('Pacific Gateway', 'Pasifik Kapısı'), ('Expand ports.', 'Limanları genişletin.'), 100)]
    D['FIN'] = [
        ('tech', tech(4.8), ('Education and Technology', 'Eğitim ve Teknoloji'), ('Lead in education and technology.', 'Eğitimde ve teknolojide öncü olun.'), 110),
        ('army', army_rank(20), ('Total Defence', 'Toplam Savunma'), ('Keep a credible, well-trained army.', 'İnandırıcı, iyi eğitimli bir ordu bulundurun.'), 100),
        ('ally', allies(3), ('Security Partnerships', 'Güvenlik Ortaklıkları'), ('Build partnerships with Nordic and Western states.', 'İskandinav ve Batılı devletlerle ortaklıklar kurun.'), 80),
        ('stab', stability(80, 16), ('Trust and Order', 'Güven ve Düzen'), ('Hold very high stability.', 'Çok yüksek istikrarı koruyun.'), 100)]
    D['QAT'] = [
        ('div', income_rank(35), ('National Vision', 'Ulusal Vizyon'), ('Diversify beyond gas.', 'Doğalgazın ötesine çeşitlenin.'), 110),
        ('trade', trade(7), ('Gas Diplomacy', 'Doğalgaz Diplomasisi'), ('Secure partners for energy trade.', 'Enerji ticareti için ortaklar edinin.'), 100),
        ('tech', tech(4.8), ('Knowledge Hub', 'Bilgi Merkezi'), ('Invest in universities and research.', 'Üniversitelere ve araştırmaya yatırım yapın.'), 110),
        ('gcc', allies(3), ('Gulf Ties', 'Körfez Bağları'), ('Keep secure ties with neighbours.', 'Komşularla güvenli bağlar sürdürün.'), 80)]
    D['GRC'] = [
        ('econ', income_rank(40), ('Recovery', 'Toparlanma'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('port', build(5, building='port'), ('Shipping Nation', 'Denizci Ulus'), ('Expand ports.', 'Limanları genişletin.'), 100),
        ('navy', navy(5), ('Aegean Security', 'Ege Güvenliği'), ('Maintain a capable navy.', 'Yetkin bir donanma sürdürün.'), 100),
        ('peace', peace(60), ('Regional Calm', 'Bölgesel Sükûnet'), ('Stay at peace with neighbours.', 'Komşularla barış içinde kalın.'), 100)]
    D['PER'] = [
        ('econ', income_rank(40), ('Andean Growth', 'And Büyümesi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('mine', build(5, building='mine'), ('Mining Strength', 'Madencilik Gücü'), ('Expand mining.', 'Madenciliği genişletin.'), 100),
        ('trade', trade(7), ('Pacific Trade', 'Pasifik Ticareti'), ('Sign trade agreements.', 'Ticaret anlaşmaları imzalayın.'), 100),
        ('stab', stability(60, 12), ('Steady Institutions', 'İstikrarlı Kurumlar'), ('Hold stability.', 'İstikrarı koruyun.'), 100)]
    D['KAZ'] = [
        ('econ', income_rank(40), ('Heart of Eurasia', 'Avrasya’nın Kalbi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('rail', build(6, building='railway'), ('Middle Corridor', 'Orta Koridor'), ('Build rail links across the steppe.', 'Bozkır boyunca demiryolu bağlantıları kurun.'), 110),
        ('bal', allies(3), ('Multi-vector Policy', 'Çok Vektörlü Politika'), ('Keep several partnerships.', 'Birden çok ortaklık sürdürün.'), 90),
        ('oil', treasury(1500), ('Resource Savings', 'Kaynak Tasarrufu'), ('Save resource revenue.', 'Kaynak gelirlerini biriktirin.'), 110)]
    D['DZA'] = [
        ('econ', income_rank(40), ('Beyond Hydrocarbons', 'Hidrokarbonların Ötesi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('farm', build(6, building='farm'), ('Food Security', 'Gıda Güvenliği'), ('Expand farming.', 'Tarımı genişletin.'), 110),
        ('army', army_rank(20), ('Self-reliant Defence', 'Kendine Yeterli Savunma'), ('Keep a strong army.', 'Güçlü bir ordu bulundurun.'), 100),
        ('trade', trade(5), ('Mediterranean Partners', 'Akdeniz Ortakları'), ('Sign trade agreements.', 'Ticaret anlaşmaları imzalayın.'), 100)]
    D['IRQ'] = [
        ('stab', stability(60, 12), ('Rebuilding', 'Yeniden İnşa'), ('Consolidate stability.', 'İstikrarı pekiştirin.'), 100),
        ('econ', income_rank(40), ('Reconstruction', 'Yeniden Yapılanma'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('dev', dev_gain(20), ('Rebuilding Cities', 'Şehirleri Yeniden Kurmak'), ('Raise development.', 'Gelişmişliği artırın.'), 120),
        ('trade', trade(5), ('Open Doors', 'Açık Kapılar'), ('Sign trade agreements.', 'Ticaret anlaşmaları imzalayın.'), 100)]
    D['NGA'] = [
        ('econ', income_rank(40), ('Giant of Africa', 'Afrika’nın Devi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('pop', pop_at(6500), ('Demographic Dividend', 'Demografik Fırsat'), ('Grow a healthy, educated population.', 'Sağlıklı, eğitimli bir nüfus yetiştirin.'), 120),
        ('rail', build(5, category='infrastructure'), ('Linking the Regions', 'Bölgeleri Birleştirmek'), ('Build roads, rails and ports.', 'Yollar, raylar ve limanlar inşa edin.'), 110),
        ('stab', stability(60, 12), ('One Nigeria', 'Tek Nijerya'), ('Hold stability.', 'İstikrarı koruyun.'), 100)]
    D['UKR'] = [
        ('econ', income_rank(45), ('Rebuilding the Economy', 'Ekonomiyi Yeniden Kurmak'), ('Rebuild and grow.', 'Yeniden inşa edin ve büyüyün.'), 120),
        ('def', army_rank(10), ('Capable Defence', 'Yetkin Savunma'), ('Maintain strong, modern defence forces.', 'Güçlü, modern savunma kuvvetleri bulundurun.'), 100),
        ('ally', allies(3), ('European Path', 'Avrupa Yolu'), ('Build close partnerships with European states.', 'Avrupalı devletlerle yakın ortaklıklar kurun.'), 80),
        ('dev', dev_gain(25), ('Reconstruction', 'Yeniden Yapılanma'), ('Raise development.', 'Gelişmişliği artırın.'), 130)]
    D['HUN'] = [
        ('econ', income_rank(45), ('Central European Hub', 'Orta Avrupa Merkezi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('fact', build(4, building='factory'), ('Industrial Investment', 'Sanayi Yatırımı'), ('Expand manufacturing.', 'İmalatı genişletin.'), 100),
        ('trade', trade(7), ('Connectivity Policy', 'Bağlantı Politikası'), ('Trade in many directions.', 'Birçok yönde ticaret yapın.'), 100),
        ('rail', build(5, category='infrastructure'), ('Danube Corridor', 'Tuna Koridoru'), ('Build transport links.', 'Ulaşım bağlantıları kurun.'), 100)]
    D['ETH'] = [
        ('econ', income_rank(50), ('African Growth Leader', 'Afrika’nın Büyüme Öncüsü'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('dev', dev_gain(20), ('Infrastructure for Growth', 'Büyüme İçin Altyapı'), ('Raise development.', 'Gelişmişliği artırın.'), 120),
        ('pop', pop_at(6000), ('Growing Nation', 'Büyüyen Ulus'), ('Support population growth with food and health.', 'Gıda ve sağlıkla nüfus artışını destekleyin.'), 130),
        ('stab', stability(60, 12), ('Federal Peace', 'Federal Barış'), ('Hold stability.', 'İstikrarı koruyun.'), 100)]
    D['MAR'] = [
        ('econ', income_rank(50), ('Gateway to Africa', 'Afrika’ya Açılan Kapı'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('port', build(4, building='port'), ('Port Strategy', 'Liman Stratejisi'), ('Expand ports.', 'Limanları genişletin.'), 100),
        ('fact', build(5, building='factory'), ('Industrial Platform', 'Sanayi Platformu'), ('Expand manufacturing.', 'İmalatı genişletin.'), 100),
        ('trade', trade(7), ('Trade Diplomacy', 'Ticaret Diplomasisi'), ('Sign trade agreements.', 'Ticaret anlaşmaları imzalayın.'), 100)]
    D['KEN'] = [
        ('econ', income_rank(60), ('East African Hub', 'Doğu Afrika Merkezi'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 120),
        ('port', build(3, building='port'), ('Indian Ocean Gateway', 'Hint Okyanusu Kapısı'), ('Expand ports and rails.', 'Limanları ve demiryollarını genişletin.'), 110),
        ('tech', tech(2.8), ('Silicon Savannah', 'Silikon Savan'), ('Raise technology.', 'Teknolojiyi yükseltin.'), 120),
        ('trade', trade(4), ('Regional Market', 'Bölgesel Pazar'), ('Sign trade agreements.', 'Ticaret anlaşmaları imzalayın.'), 100)]
    D['SRB'] = [
        ('econ', income_rank(70), ('Balkan Revival', 'Balkan Canlanması'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('bal', allies(2), ('Military Neutrality', 'Askeri Tarafsızlık'), ('Keep balanced partnerships.', 'Dengeli ortaklıklar sürdürün.'), 100),
        ('fact', build(4, building='factory'), ('Industrial Investment', 'Sanayi Yatırımı'), ('Expand manufacturing.', 'İmalatı genişletin.'), 100),
        ('trade', trade(5), ('Crossroads Trade', 'Kavşak Ticareti'), ('Sign trade agreements.', 'Ticaret anlaşmaları imzalayın.'), 100)]
    D['UZB'] = [
        ('econ', income_rank(60), ('Opening Up', 'Dışa Açılma'), ('Climb the economic ranking.', 'Ekonomik sıralamada yükselin.'), 110),
        ('farm', build(5, building='farm'), ('Cotton and Beyond', 'Pamuğun Ötesi'), ('Diversify agriculture.', 'Tarımı çeşitlendirin.'), 100),
        ('trade', trade(5), ('Silk Road Revival', 'İpek Yolu’nun Canlanması'), ('Sign trade agreements.', 'Ticaret anlaşmaları imzalayın.'), 100),
        ('tech', tech(3.5), ('Digital Uzbekistan', 'Dijital Özbekistan'), ('Raise technology.', 'Teknolojiyi yükseltin.'), 120)]
    return D
