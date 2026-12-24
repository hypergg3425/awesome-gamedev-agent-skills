#!/usr/bin/env python3
"""Generates data/technologies_contemporary.json: tiers VI-VII of all 23 technology lines (networked infantry, drones,
loitering munitions, missile defence, smart grids, automated command systems, cyber defence ...), 23 modern
specialisations (tier V prerequisite, c. 1950-2020) and 18 specialisations for the industrial / world-war eras
(9 for c. 1895-1916 and 9 for 1936-1944, tier IV prerequisite). Specialisations older than 80 years are retired
by TechEra (scripts/systems/tech_era.gd). All numbers are GAMEPLAY ESTIMATES; tier VI-VII are speculative.
Nuclear weapons are not modelled. Run: python3 tools/gen_contemporary_techs.py (output is deterministic)."""
import json, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = json.load(open(ROOT + '/data/technologies.json'))['techs']

# (id, name EN, name TR, description EN, description TR, effects, era_year, prerequisites)
ROWS = [
 ('infantry_tactics_6', 'Networked Infantry', 'Ağ Destekli Piyade', 'Soldiers share maps and targets over secure radio networks.', 'Askerler haritaları ve hedefleri güvenli telsiz ağlarıyla paylaşır.', {'inf_atk': 0.132, 'inf_def': 0.099}, 2008, ['infantry_tactics_5']),
 ('infantry_tactics_7', 'Special-Operations Integration', 'Özel Harekât Entegrasyonu', 'Special forces and drones scout, mark and strike ahead of the line.', 'Özel kuvvetler ve insansız araçlar hat önünde keşif yapar, hedef işaretler ve vurur.', {'inf_atk': 0.15, 'inf_def': 0.112}, 2022, ['infantry_tactics_6']),
 ('cavalry_doctrine_6', 'Digitised Armour', 'Sayısallaştırılmış Zırh', 'Tanks carry battle computers, thermal sights and active protection.', 'Tanklar muharebe bilgisayarı, termal nişangâh ve aktif koruma taşır.', {'cav_atk': 0.166, 'move': 0.067}, 2010, ['cavalry_doctrine_5', 'infantry_tactics_5']),
 ('cavalry_doctrine_7', 'Drone-Supported Manoeuvre', 'İnsansız Araç Destekli Manevra', 'Reconnaissance and loitering drones guide the armoured columns.', 'Keşif ve bekleme modlu insansız araçlar zırhlı kolları yönlendirir.', {'cav_atk': 0.187, 'move': 0.075}, 2024, ['cavalry_doctrine_6']),
 ('artillery_6', 'Guided Rocket Artillery', 'Güdümlü Roketatar', 'Satellite-guided rockets strike far behind the front.', 'Uydu güdümlü roketler cephenin çok gerisini vurur.', {'art_atk': 0.166, 'siege': 0.166}, 2008, ['artillery_5', 'fortification_5']),
 ('artillery_7', 'Loitering Munitions', 'Bekleme Modlu Mühimmat', 'Cheap drones circle over the battlefield until a target appears.', 'Ucuz insansız araçlar hedef çıkana kadar savaş alanında dolaşır.', {'art_atk': 0.187, 'siege': 0.187}, 2022, ['artillery_6']),
 ('logistics_6', 'Satellite-Tracked Supply', 'Uydu İzlemeli İkmal', 'Every convoy and depot is tracked from orbit.', 'Her konvoy ve depo yörüngeden izlenir.', {'supply': 0.247, 'attrition': -0.166}, 2008, ['logistics_5', 'infrastructure_5']),
 ('logistics_7', 'Automated Sustainment', 'Otomatik İdame', 'Software forecasts shortages and reroutes supplies before they bite.', 'Yazılım eksikleri önceden hesaplar, ikmali sorun çıkmadan yönlendirir.', {'supply': 0.28, 'attrition': -0.187}, 2024, ['logistics_6']),
 ('fortification_6', 'Missile Defence Shield', 'Füze Savunma Kalkanı', 'Interceptors and radars cover cities and bases against missile strikes.', 'Önleyiciler ve radarlar şehirleri ve üsleri füze saldırısına karşı korur.', {'fort_def': 0.247, 'siege_def': 0.166}, 2010, ['fortification_5']),
 ('fortification_7', 'Layered Counter-Drone Defence', 'Katmanlı İnsansız Araç Savunması', 'Jammers, guns and lasers form layers against swarms of drones.', 'Bozucular, toplar ve lazerler insansız araç sürülerine karşı katmanlar oluşturur.', {'fort_def': 0.28, 'siege_def': 0.187}, 2024, ['fortification_6']),
 ('naval_warfare_6', 'Low-Observable Warships', 'Düşük Görünürlüklü Savaş Gemileri', 'Hulls and sensors designed to be hard to detect.', 'Yakalanması zor olacak şekilde tasarlanmış gövde ve sensörler.', {'naval_atk': 0.199, 'naval_transport': 0.166}, 2010, ['naval_warfare_5', 'logistics_5']),
 ('naval_warfare_7', 'Unmanned Naval Systems', 'İnsansız Deniz Sistemleri', 'Drone boats and underwater vehicles scout and strike at sea.', 'İnsansız botlar ve su altı araçları denizde keşif yapar ve vurur.', {'naval_atk': 0.225, 'naval_transport': 0.187}, 2024, ['naval_warfare_6']),
 ('agriculture_6', 'Precision Agriculture', 'Hassas Tarım', 'Satellite maps and sensors feed each field exactly what it needs.', 'Uydu haritaları ve sensörler her tarlaya tam ihtiyacı kadar girdi verir.', {'food': 0.199, 'pop_growth': 0.049}, 2010, ['agriculture_5']),
 ('agriculture_7', 'Climate-Smart Farming', 'İklime Duyarlı Tarım', 'Drought-resistant crops and vertical farms steady the harvest.', 'Kuraklığa dayanıklı ürünler ve dikey çiftlikler hasadı istikrarlı kılar.', {'food': 0.225, 'pop_growth': 0.056}, 2024, ['agriculture_6']),
 ('trade_6', 'E-Commerce Platforms', 'Elektronik Ticaret Platformları', 'Online marketplaces connect small producers with world buyers.', 'Çevrim içi pazarlar küçük üreticileri dünya alıcılarıyla buluşturur.', {'trade': 0.199, 'tariff': 0.033}, 2012, ['trade_5', 'banking_5']),
 ('trade_7', 'Digital Trade Corridors', 'Dijital Ticaret Koridorları', 'Paperless customs and tracked cargo speed up every border.', 'Kâğıtsız gümrük ve izlenen yükler her sınırı hızlandırır.', {'trade': 0.225, 'tariff': 0.038}, 2024, ['trade_6']),
 ('banking_6', 'Mobile and Instant Payments', 'Mobil ve Anlık Ödemeler', 'Money moves in seconds between any two accounts.', 'Para iki hesap arasında saniyeler içinde hareket eder.', {'interest': -0.199, 'credit': 0.247}, 2012, ['banking_5', 'trade_5']),
 ('banking_7', 'Digital Central-Bank Money', 'Dijital Merkez Bankası Parası', 'The state issues a digital currency alongside cash.', 'Devlet nakdin yanında dijital bir para birimi çıkarır.', {'interest': -0.225, 'credit': 0.28}, 2024, ['banking_6']),
 ('industry_6', 'Additive Manufacturing', 'Eklemeli Üretim', 'Three-dimensional printing makes parts where they are needed.', 'Üç boyutlu baskı parçaları ihtiyaç duyulan yerde üretir.', {'prod': 0.166, 'build_cost': -0.067}, 2012, ['industry_5', 'resource_extraction_5']),
 ('industry_7', 'Smart Factories', 'Akıllı Fabrikalar', 'Connected machines and robots adjust production on their own.', 'Birbirine bağlı makineler ve robotlar üretimi kendiliğinden ayarlar.', {'prod': 0.187, 'build_cost': -0.075}, 2024, ['industry_6']),
 ('infrastructure_6', 'Fibre and Mobile Networks', 'Fiber ve Mobil Ağlar', 'High-speed data links reach cities and villages alike.', 'Yüksek hızlı veri bağlantıları şehirlere ve köylere ulaşır.', {'infra': 0.247, 'build_speed': 0.083}, 2012, ['infrastructure_5']),
 ('infrastructure_7', 'Smart Grids and Renewable Energy', 'Akıllı Şebekeler ve Yenilenebilir Enerji', 'Wind, solar and storage feed a grid that balances itself.', 'Rüzgâr, güneş ve depolama kendini dengeleyen bir şebekeyi besler.', {'infra': 0.28, 'build_speed': 0.094}, 2022, ['infrastructure_6']),
 ('resource_extraction_6', 'Recycling and Rare-Earth Supply', 'Geri Dönüşüm ve Nadir Toprak Tedariki', 'Scrap is recovered and rare minerals are sourced for electronics.', 'Hurda geri kazanılır, elektronik için nadir mineraller temin edilir.', {'mine': 0.247}, 2012, ['resource_extraction_5']),
 ('resource_extraction_7', 'Offshore Wind and Solar Farms', 'Açık Deniz Rüzgârı ve Güneş Çiftlikleri', 'Large renewable plants replace coal and gas for power.', 'Büyük yenilenebilir santraller elektrik üretiminde kömür ve gazın yerini alır.', {'mine': 0.28}, 2024, ['resource_extraction_6']),
 ('bureaucracy_6', 'Digital Identity and Records', 'Dijital Kimlik ve Kayıtlar', 'Citizens deal with the state through one secure digital identity.', 'Vatandaşlar devletle tek ve güvenli bir dijital kimlik üzerinden işlem yapar.', {'admin_cap': 0.247, 'corruption': -0.132}, 2012, ['bureaucracy_5']),
 ('bureaucracy_7', 'Automated Public Services', 'Otomatik Kamu Hizmetleri', 'Routine permits and payments are handled without queues.', 'Rutin izin ve ödemeler sıra beklemeden halledilir.', {'admin_cap': 0.28, 'corruption': -0.15}, 2024, ['bureaucracy_6']),
 ('taxation_6', 'Real-Time Tax Reporting', 'Anlık Vergi Bildirimi', 'Sales and payroll reach the revenue service as they happen.', 'Satış ve bordro verileri gerçekleştiği anda gelir idaresine ulaşır.', {'tax': 0.166}, 2014, ['taxation_5', 'bureaucracy_5']),
 ('taxation_7', 'Digital Services Taxation', 'Dijital Hizmet Vergilendirmesi', 'Online platforms and cross-border services pay their share.', 'Çevrim içi platformlar ve sınır ötesi hizmetler paylarını öder.', {'tax': 0.187}, 2024, ['taxation_6']),
 ('public_admin_6', 'Smart-City Administration', 'Akıllı Şehir İdaresi', 'Sensors and open data help cities run transport and services.', 'Sensörler ve açık veri şehirlerin ulaşım ve hizmetleri yönetmesine yardım eder.', {'stability': 1.656, 'unrest': -0.132}, 2014, ['public_admin_5', 'bureaucracy_5']),
 ('public_admin_7', 'Resilient Emergency Services', 'Dirençli Acil Durum Hizmetleri', 'Early warning and rapid response limit the damage of crises.', 'Erken uyarı ve hızlı müdahale krizlerin zararını sınırlar.', {'stability': 1.872, 'unrest': -0.15}, 2024, ['public_admin_6']),
 ('centralization_6', 'Crisis Management Centres', 'Kriz Yönetim Merkezleri', 'A single operations room coordinates ministries in an emergency.', 'Tek bir harekât odası acil durumda bakanlıkları eşgüdümler.', {'legit': 0.667, 'reform_cost': -0.132}, 2012, ['centralization_5', 'bureaucracy_5']),
 ('centralization_7', 'Automated Command Systems', 'Otomatik Komuta Sistemleri', 'Decision-support software merges reports and proposes orders to the staff.', 'Karar destek yazılımı raporları birleştirir ve kurmaylara emir önerir.', {'legit': 0.754, 'reform_cost': -0.15}, 2024, ['centralization_6']),
 ('legal_reform_6', 'Cyber and Data Law', 'Siber ve Veri Hukuku', 'Clear rules for data, networks and online crime.', 'Veri, ağlar ve çevrim içi suçlar için açık kurallar.', {'stability': 1.656, 'diplo': 0.132}, 2014, ['legal_reform_5', 'public_admin_5']),
 ('legal_reform_7', 'Arms-Control Verification', 'Silah Kontrolü Denetimi', 'Inspections and treaties keep the great powers in check.', 'Denetimler ve antlaşmalar büyük güçleri dengede tutar.', {'stability': 1.872, 'diplo': 0.15}, 2024, ['legal_reform_6']),
 ('education_6', 'Online Learning', 'Çevrim İçi Öğrenim', 'Lessons and degrees reach students wherever they live.', 'Dersler ve diplomalar öğrencilere yaşadıkları yerde ulaşır.', {'research': 0.199, 'literacy': 0.049}, 2012, ['education_5']),
 ('education_7', 'Digital Skills Programmes', 'Dijital Beceri Programları', 'Every worker can retrain for the connected economy.', 'Her çalışan bağlantılı ekonomi için yeniden eğitim alabilir.', {'research': 0.225, 'literacy': 0.056}, 2024, ['education_6']),
 ('medicine_6', 'Genomic Medicine', 'Genom Tıbbı', "Treatments are tailored to the patient's genes.", 'Tedaviler hastanın genlerine göre uyarlanır.', {'disease': -0.247, 'pop_growth': 0.033}, 2012, ['medicine_5', 'education_5']),
 ('medicine_7', 'Remote Care and mRNA Vaccines', 'Uzaktan Bakım ve mRNA Aşıları', 'Fast-developed vaccines and telemedicine protect the population.', 'Hızla geliştirilen aşılar ve uzaktan sağlık hizmeti nüfusu korur.', {'disease': -0.28, 'pop_growth': 0.038}, 2022, ['medicine_6']),
 ('printing_6', 'Social Media and Streaming', 'Sosyal Medya ve Yayın Akışı', 'News and entertainment reach every phone at once.', 'Haber ve eğlence aynı anda her telefona ulaşır.', {'literacy': 0.067, 'prestige': 0.083}, 2012, ['printing_5', 'education_5']),
 ('printing_7', 'Cyber Defence and Information Integrity', 'Siber Savunma ve Bilgi Bütünlüğü', 'Networks are guarded and false reports are countered.', 'Ağlar korunur, yanlış haberlere karşı önlem alınır.', {'literacy': 0.075, 'prestige': 0.094}, 2024, ['printing_6']),
 ('engineering_6', 'Satellite Navigation and Mapping', 'Uydu Seyrüseferi ve Haritalama', 'Exact positions guide builders, fleets and farmers.', 'Kesin konumlar inşaatçılara, filolara ve çiftçilere yol gösterir.', {'build_cost': -0.099, 'build_speed': 0.099}, 2010, ['engineering_5', 'education_5']),
 ('engineering_7', 'Space-Based Reconnaissance', 'Uzay Tabanlı Keşif', 'Satellites watch roads, ports and borders from orbit.', 'Uydular yolları, limanları ve sınırları yörüngeden izler.', {'build_cost': -0.112, 'build_speed': 0.112}, 2024, ['engineering_6']),
 ('science_6', 'Quantum and Materials Research', 'Kuantum ve Malzeme Araştırması', 'New materials and devices come out of advanced laboratories.', 'Gelişmiş laboratuvarlardan yeni malzemeler ve cihazlar çıkar.', {'research': 0.247}, 2016, ['science_5', 'printing_5']),
 ('science_7', 'Computational Research Clusters', 'Hesaplamalı Araştırma Kümeleri', 'Vast computing power simulates experiments before they are built.', 'Büyük işlem gücü deneyleri kurulmadan önce benzetir.', {'research': 0.28}, 2024, ['science_6']),
 ('culture_6', 'Digital Heritage and Tourism', 'Dijital Miras ve Turizm', 'Museums and monuments reach visitors at home and abroad.', 'Müzeler ve anıtlar yurt içi ve yurt dışı ziyaretçilere ulaşır.', {'prestige': 0.132, 'happiness': 3.335}, 2012, ['culture_5', 'education_5']),
 ('culture_7', 'Creator Economy', 'İçerik Üreticisi Ekonomisi', 'Independent artists and studios find world audiences.', 'Bağımsız sanatçılar ve stüdyolar dünya çapında izleyici bulur.', {'prestige': 0.15, 'happiness': 3.77}, 2024, ['culture_6']),
 ('infantry_tactics_c', 'Special Forces', 'Özel Kuvvetler', 'Small elite teams raid, scout and sabotage deep in enemy land.', 'Küçük seçkin ekipler düşman topraklarının derininde baskın, keşif ve sabotaj yapar.', {'inf_atk': 0.05, 'spy_net': 0.05}, 2000, ['infantry_tactics_5']),
 ('cavalry_doctrine_c', 'Attack Helicopters', 'Taarruz Helikopterleri', 'Armed helicopters hunt armour and strike from unexpected angles.', 'Silahlı helikopterler zırhlı araçları avlar ve beklenmedik yönlerden vurur.', {'cav_atk': 0.06, 'move': 0.04}, 1995, ['cavalry_doctrine_5']),
 ('artillery_c', 'Counter-Battery Radar', 'Karşı Batarya Radarı', 'Radars trace incoming shells back to the guns that fired them.', 'Radarlar gelen mermilerin izini atıldığı toplara kadar sürer.', {'art_atk': 0.05, 'siege_def': 0.04}, 2000, ['artillery_5']),
 ('logistics_c', 'Strategic Airlift', 'Stratejik Hava Taşımacılığı', 'Heavy transport aircraft move troops and stores across continents.', 'Ağır nakliye uçakları birlik ve malzemeyi kıtalar arasında taşır.', {'supply': 0.06, 'move': 0.04}, 1990, ['logistics_5']),
 ('fortification_c', 'Electronic Warfare', 'Elektronik Harp', "Jamming and deception blind the enemy's radios and sensors.", 'Karıştırma ve aldatma düşmanın telsiz ve sensörlerini kör eder.', {'fort_def': 0.05, 'counter_intel': 0.06}, 1995, ['fortification_5']),
 ('naval_warfare_c', 'Strategic Deterrence Fleets', 'Stratejik Caydırıcı Filolar', 'Missile submarines give the state weight in every negotiation.', 'Füze denizaltıları devlete her müzakerede ağırlık kazandırır.', {'naval_atk': 0.04, 'prestige': 0.08}, 1990, ['naval_warfare_5']),
 ('agriculture_c', 'Biotechnology Crops', 'Biyoteknoloji Ürünleri', 'Engineered seed strains raise yields and resist pests.', 'Mühendislikle geliştirilen tohumlar verimi artırır ve zararlılara dayanır.', {'food': 0.05}, 2000, ['agriculture_5']),
 ('trade_c', 'Just-in-Time Supply Chains', 'Tam Zamanında Tedarik Zincirleri', 'Goods arrive exactly when factories and shops need them.', 'Mallar fabrikaların ve dükkânların tam ihtiyaç duyduğu anda gelir.', {'trade': 0.06}, 1995, ['trade_5']),
 ('banking_c', 'Digital Economy Framework', 'Dijital Ekonomi Çerçevesi', 'Clear rules let online businesses and payment firms flourish.', 'Açık kurallar çevrim içi işletmelerin ve ödeme şirketlerinin gelişmesini sağlar.', {'credit': 0.05, 'tax': 0.03}, 2005, ['banking_5']),
 ('industry_c', 'Industrial Robotics', 'Endüstriyel Robotlar', 'Robots take over dangerous and repetitive work in factories.', 'Robotlar fabrikalarda tehlikeli ve tekrarlayan işleri üstlenir.', {'prod': 0.05}, 2000, ['industry_5']),
 ('infrastructure_c', 'Container Ports and Airports', 'Konteyner Limanları ve Havalimanları', 'Large hubs move cargo and passengers around the clock.', 'Büyük merkezler yükü ve yolcuyu gece gündüz taşır.', {'infra': 0.06}, 1990, ['infrastructure_5']),
 ('resource_extraction_c', 'Nuclear and Hydro Power', 'Nükleer ve Hidroelektrik Enerji', 'Large power stations supply steady electricity to industry.', 'Büyük santraller sanayiye kesintisiz elektrik sağlar.', {'mine': 0.05}, 2000, ['resource_extraction_5']),
 ('bureaucracy_c', 'Electronic Procurement', 'Elektronik Satın Alma', 'Open online tenders cut waste and favouritism.', 'Açık çevrim içi ihaleler israfı ve kayırmacılığı azaltır.', {'corruption': -0.06}, 2005, ['bureaucracy_5']),
 ('taxation_c', 'Automated Customs', 'Otomatik Gümrük', 'Scanners and databases clear cargo quickly and fairly.', 'Tarayıcılar ve veri tabanları yükü hızlı ve adil biçimde işleme alır.', {'tariff': 0.03, 'tax': 0.03}, 2000, ['taxation_5']),
 ('public_admin_c', 'Social Insurance Systems', 'Sosyal Sigorta Sistemleri', 'Pensions and health cover steady the households of workers.', 'Emeklilik ve sağlık güvencesi çalışan hanelerin geçimini sağlamlaştırır.', {'stability': 0.6, 'unrest': -0.05}, 1990, ['public_admin_5']),
 ('centralization_c', 'Strategic Planning Offices', 'Stratejik Planlama Ofisleri', 'Long-term plans are coordinated across all ministries.', 'Uzun vadeli planlar tüm bakanlıklar arasında eşgüdümlenir.', {'reform_cost': -0.06}, 1995, ['centralization_5']),
 ('legal_reform_c', 'Human Rights Regime', 'İnsan Hakları Rejimi', 'Courts and treaties protect individuals against abuse of power.', 'Mahkemeler ve antlaşmalar bireyleri iktidarın kötüye kullanımına karşı korur.', {'legit': 0.3, 'diplo': 0.04}, 1995, ['legal_reform_5']),
 ('education_c', 'Research Universities', 'Araştırma Üniversiteleri', 'Universities turn funding into patents and new industries.', 'Üniversiteler kaynağı patentlere ve yeni sanayilere dönüştürür.', {'research': 0.06}, 1995, ['education_5']),
 ('medicine_c', 'Intensive Care and Imaging', 'Yoğun Bakım ve Görüntüleme', 'Scanners and intensive care save patients once beyond help.', 'Tarayıcılar ve yoğun bakım eskiden kurtarılamayan hastaları kurtarır.', {'disease': -0.08}, 1990, ['medicine_5']),
 ('printing_c', 'Broadband Internet', 'Geniş Bant İnternet', 'Fast home connections spread knowledge and trade.', 'Hızlı ev bağlantıları bilgiyi ve ticareti yayar.', {'literacy': 0.02, 'research': 0.04}, 2000, ['printing_5']),
 ('engineering_c', 'Satellite Reconnaissance', 'Uydu Keşfi', 'Imaging satellites reveal the movements of rival armies.', 'Görüntüleme uyduları rakip orduların hareketlerini ortaya çıkarır.', {'spy_net': 0.06, 'build_speed': 0.03}, 1995, ['engineering_5']),
 ('science_c', 'Space Programme', 'Uzay Programı', 'Launch vehicles and probes bring prestige and new knowledge.', 'Fırlatma araçları ve uzay sondaları itibar ve yeni bilgi getirir.', {'research': 0.05, 'prestige': 0.06}, 1995, ['science_5']),
 ('culture_c', 'Cultural Diplomacy', 'Kültür Diplomasisi', 'Festivals, exchanges and broadcasts build goodwill abroad.', 'Festivaller, değişim programları ve yayınlar yurt dışında iyi niyet kazandırır.', {'prestige': 0.05, 'diplo': 0.04}, 1995, ['culture_5']),
 ('infantry_tactics_w', 'Machine-Gun Tactics', 'Makineli Tüfek Taktikleri', 'Rapid-fire guns make open attacks deadly and defence stronger.', 'Seri atışlı silahlar açık arazide saldırıyı ölümcül, savunmayı güçlü kılar.', {'inf_def': 0.05, 'inf_atk': 0.03}, 1900, ['infantry_tactics_4']),
 ('fortification_w', 'Trench Systems', 'Siper Sistemleri', 'Deep trenches and wire shelter the defenders from shellfire.', 'Derin siperler ve dikenli teller savunanları top ateşinden korur.', {'fort_def': 0.06, 'siege_def': 0.05}, 1914, ['fortification_4']),
 ('artillery_w', 'Indirect Fire and Barrages', 'Dolaylı Ateş ve Baraj Ateşi', 'Guns fire on map coordinates, smothering whole sectors.', 'Toplar harita koordinatlarına ateş ederek tüm bölgeleri örter.', {'art_atk': 0.06, 'siege': 0.04}, 1912, ['artillery_4']),
 ('naval_warfare_w', 'Dreadnought Battleships', 'Dretnot Zırhlıları', 'All-big-gun battleships dominate the sea lanes.', 'Tamamı ağır toplu zırhlılar deniz yollarına hükmeder.', {'naval_atk': 0.07}, 1906, ['naval_warfare_4']),
 ('logistics_w', 'Motor Transport', 'Motorlu Nakliye', 'Lorries replace wagons for hauling stores to the front.', 'Kamyonlar cepheye malzeme taşımada arabaların yerini alır.', {'supply': 0.06, 'move': 0.03}, 1912, ['logistics_4']),
 ('cavalry_doctrine_w', 'Armoured Cars and Early Tanks', 'Zırhlı Araçlar ve İlk Tanklar', 'Armoured vehicles cross trenches and wire under fire.', 'Zırhlı araçlar ateş altında siperleri ve tel örgüleri aşar.', {'cav_atk': 0.06}, 1916, ['cavalry_doctrine_4', 'industry_4']),
 ('science_w', 'Early Aviation', 'İlk Havacılık', 'Aeroplanes scout the front and carry the first bombs.', 'Uçaklar cepheyi keşfeder ve ilk bombaları taşır.', {'research': 0.04, 'prestige': 0.04}, 1909, ['science_4']),
 ('infrastructure_w', 'Telegraph and Telephone Networks', 'Telgraf ve Telefon Ağları', 'Orders and news cross the country in minutes.', 'Emirler ve haberler ülkeyi dakikalar içinde aşar.', {'infra': 0.05}, 1895, ['infrastructure_4']),
 ('industry_w', 'Electrification', 'Elektrifikasyon', 'Electric motors and lighting reshape every factory.', 'Elektrik motorları ve aydınlatma her fabrikayı baştan şekillendirir.', {'prod': 0.05}, 1900, ['industry_4']),
 ('infantry_tactics_x', 'Combined-Arms Assault Groups', 'Birleşik Silah Taarruz Grupları', 'Infantry, engineers and guns attack as small mixed teams.', 'Piyade, istihkâm ve toplar karma küçük ekipler halinde saldırır.', {'inf_atk': 0.05, 'inf_def': 0.03}, 1940, ['infantry_tactics_4']),
 ('cavalry_doctrine_x', 'Armoured Divisions', 'Zırhlı Tümenler', 'Massed tanks and motorised infantry break through and run deep.', 'Yığılmış tanklar ve motorlu piyade cepheyi yarıp derine iner.', {'cav_atk': 0.07, 'move': 0.04}, 1939, ['cavalry_doctrine_4', 'industry_4']),
 ('artillery_x', 'Rocket Artillery and Self-Propelled Guns', 'Roketatar ve Kendinden Tahrikli Toplar', 'Guns on tracks keep pace with the advancing columns.', 'Paletli toplar ilerleyen kollarla aynı hızda gider.', {'art_atk': 0.06, 'move': 0.02}, 1942, ['artillery_4']),
 ('logistics_x', 'Mechanised Supply Columns', 'Mekanize İkmal Kolları', 'Trucks and fuel convoys feed fast offensives.', 'Kamyonlar ve akaryakıt konvoyları hızlı taarruzları besler.', {'supply': 0.05, 'attrition': -0.04}, 1940, ['logistics_4']),
 ('fortification_x', 'Radar and Anti-Aircraft Defence', 'Radar ve Uçaksavar Savunması', 'Radar warns of raids and guns drive the bombers off.', 'Radar baskınları önceden bildirir, toplar bombardıman uçaklarını püskürtür.', {'fort_def': 0.05, 'siege_def': 0.04}, 1940, ['fortification_4']),
 ('naval_warfare_x', 'Aircraft Carriers and Sonar', 'Uçak Gemileri ve Sonar', 'Carrier air groups and sonar change how fleets fight and escort.', 'Uçak gemisi hava grupları ve sonar filoların savaşma ve koruma biçimini değiştirir.', {'naval_atk': 0.07, 'naval_transport': 0.04}, 1941, ['naval_warfare_4']),
 ('science_x', 'Radar and Codebreaking', 'Radar ve Şifre Çözme', "Electronics and mathematics reveal the enemy's moves.", 'Elektronik ve matematik düşmanın hamlelerini ortaya çıkarır.', {'research': 0.05, 'counter_intel': 0.04}, 1940, ['science_4']),
 ('engineering_x', 'Jet Propulsion and Rocketry', 'Jet Tahriki ve Roket Bilimi', 'Jet engines and rockets open a new age of flight.', 'Jet motorları ve roketler yeni bir uçuş çağı açar.', {'research': 0.04, 'prestige': 0.04}, 1944, ['engineering_4']),
 ('industry_x', 'Wartime Mass Production', 'Savaş Dönemi Seri Üretimi', 'Whole economies turn to producing the tools of war.', 'Bütün ekonomiler savaş araç gereci üretimine yönelir.', {'prod': 0.06}, 1940, ['industry_4']),
]

# (cost_rp, cost_gold, era) per kind; specs are 0.7 of the cost of the tier they hang on
COST = {'tier6': (3400, 850, 5), 'tier7': (4200, 1050, 5), 'modern_spec': (1900, 475, 5), 'old_spec': (1295, 323, 4)}


def build():
    techs = {}
    for tid, en, tr, den, dtr, eff, year, pre in ROWS:
        line, suffix = tid.rsplit('_', 1)
        spec = not suffix.isdigit()
        if spec:
            level = 5 if line + '_5' in pre else 4
            kind = 'modern_spec' if level == 5 else 'old_spec'
        else:
            level = int(suffix)
            kind = 'tier%d' % level
        rp, gold, era = COST[kind]
        base = BASE[line + '_1']
        t = {'id': tid, 'line': line, 'branch': base['branch'], 'level': level, 'name': {'en': en, 'tr': tr},
             'line_name': base['line_name'], 'cost_rp': rp, 'cost_gold': gold, 'prereq': pre, 'effects': eff,
             'era': era, 'era_year': year}
        if spec:
            t['spec'] = True
        t['approximate'] = True
        t['desc'] = {'en': den, 'tr': dtr}
        techs[tid] = t
    return techs


if __name__ == '__main__':
    techs = build()
    with open(ROOT + '/data/technologies_contemporary.json', 'w', encoding='utf-8') as f:
        json.dump({'techs': techs}, f, ensure_ascii=False, indent=1)
    print(len(techs), 'contemporary techs')
