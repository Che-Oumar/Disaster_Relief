-- Same fictional data as PostgreSQL. Loads with or without triggers; re-runnable.
PRAGMA foreign_keys = ON;
BEGIN;
DELETE FROM Distribution;
DELETE FROM Request;
DELETE FROM Donation;
DELETE FROM Inventory;
DELETE FROM Volunteer;
DELETE FROM Household;
DELETE FROM Shelter;
DELETE FROM Community;
INSERT INTO Community (CommunityID, CommunityName, Parish) VALUES
(1,'Frangipani Bay','Saint John'),
(2,'Cotton Bay','Saint Mary'),
(3,'Coral Gardens','Saint Paul'),
(4,'Coral Point','Saint Peter'),
(5,'Frangipani Point','Saint Philip'),
(6,'Pelican Heights','Saint George'),
(7,'Palm Heights','Saint John'),
(8,'Mango Bay','Saint Mary'),
(9,'Breadfruit Bay','Saint Paul'),
(10,'Sunset Point','Saint Peter'),
(11,'Tamarind Heights','Saint Philip'),
(12,'Frangipani Estate','Saint George'),
(13,'Palm Gardens','Saint John'),
(14,'Silver Village','Saint Mary'),
(15,'Ocean Heights','Saint Paul'),
(16,'Cedar View','Saint Peter'),
(17,'Pelican Village','Saint Philip'),
(18,'Mango Point','Saint George'),
(19,'Harbour Estate','Saint John'),
(20,'Palm Grove','Saint Mary'),
(21,'Silver Heights','Saint Paul'),
(22,'Coral Village','Saint Peter'),
(23,'Harbour Gardens','Saint Philip'),
(24,'Cotton Point','Saint George'),
(25,'Pelican Gardens','Saint John'),
(26,'Harbour Village','Saint Mary'),
(27,'Tamarind Grove','Saint Paul'),
(28,'Cotton View','Saint Peter'),
(29,'Palm View','Saint Philip'),
(30,'Tamarind Gardens','Saint George'),
(31,'Sugar Heights','Saint John'),
(32,'Harbour Heights','Saint Mary'),
(33,'Coral View','Saint Paul'),
(34,'Ocean Estate','Saint Peter'),
(35,'Pelican Point','Saint Philip'),
(36,'Palm Point','Saint George'),
(37,'Breadfruit Heights','Saint John'),
(38,'Coral Grove','Saint Mary'),
(39,'Coral Estate','Saint Paul'),
(40,'Coral Bay','Saint Peter'),
(41,'Mango Grove','Saint Philip'),
(42,'River Heights','Saint George'),
(43,'Mango Village','Saint John'),
(44,'Pelican Estate','Saint Mary'),
(45,'Mango Gardens','Saint Paul'),
(46,'Cedar Heights','Saint Peter'),
(47,'Sugar Bay','Saint Philip'),
(48,'River Bay','Saint George'),
(49,'Silver View','Saint John'),
(50,'Sunset Estate','Saint Mary'),
(51,'Cotton Heights','Saint Paul'),
(52,'River Grove','Saint Peter'),
(53,'Tamarind Point','Saint Philip'),
(54,'Tamarind Bay','Saint George'),
(55,'Breadfruit Point','Saint John'),
(56,'River Estate','Saint Mary'),
(57,'Silver Gardens','Saint Paul'),
(58,'Cedar Point','Saint Peter'),
(59,'Silver Grove','Saint Philip'),
(60,'Sugar Estate','Saint George'),
(61,'Palm Village','Saint John'),
(62,'Palm Estate','Saint Mary'),
(63,'Harbour Bay','Saint Paul'),
(64,'Tamarind Estate','Saint Peter'),
(65,'Mango Heights','Saint Philip'),
(66,'Tamarind View','Saint George'),
(67,'Breadfruit View','Saint John'),
(68,'Ocean Grove','Saint Mary'),
(69,'Ocean Village','Saint Paul'),
(70,'Cedar Gardens','Saint Peter'),
(71,'Cedar Village','Saint Philip'),
(72,'Harbour View','Saint George'),
(73,'Cotton Grove','Saint John'),
(74,'Sugar Point','Saint Mary'),
(75,'Sunset Grove','Saint Paul');

INSERT INTO Shelter (ShelterID, CommunityID, ShelterName, Capacity, isOpen) VALUES
(1,1,'Frangipani Bay Church Hall',160,1),
(2,2,'Cotton Bay Church Hall',80,1),
(3,3,'Coral Gardens Community Centre',225,1),
(4,4,'Coral Point Parish Shelter',95,1),
(5,5,'Frangipani Point Church Hall',240,1),
(6,6,'Pelican Heights Church Hall',60,1),
(7,7,'Palm Heights Community Centre',140,1),
(8,8,'Mango Bay Community Centre',190,1),
(9,9,'Breadfruit Bay Community Centre',120,0),
(10,10,'Sunset Point Church Hall',50,1),
(11,11,'Tamarind Heights Church Hall',160,1),
(12,12,'Frangipani Estate Primary School Shelter',35,1),
(13,13,'Palm Gardens Parish Shelter',210,1),
(14,14,'Silver Village Sports Complex',220,1),
(15,15,'Ocean Heights Church Hall',220,1),
(16,16,'Cedar View Community Centre',245,1),
(17,17,'Pelican Village Church Hall',150,1),
(18,18,'Mango Point Sports Complex',35,0),
(19,19,'Harbour Estate Community Centre',125,1),
(20,20,'Palm Grove Community Centre',200,1),
(21,21,'Silver Heights Community Centre',65,1),
(22,22,'Coral Village Community Centre',70,1),
(23,23,'Harbour Gardens Church Hall',35,1),
(24,24,'Cotton Point Sports Complex',150,1),
(25,25,'Pelican Gardens Sports Complex',240,1),
(26,26,'Harbour Village Parish Shelter',35,1),
(27,27,'Tamarind Grove Parish Shelter',155,0),
(28,28,'Cotton View Community Centre',35,1),
(29,29,'Palm View Sports Complex',110,1),
(30,30,'Tamarind Gardens Parish Shelter',55,1),
(31,31,'Sugar Heights Parish Shelter',110,1),
(32,32,'Harbour Heights Church Hall',45,1),
(33,33,'Coral View Primary School Shelter',180,1),
(34,34,'Ocean Estate Parish Shelter',75,1),
(35,35,'Pelican Point Church Hall',100,1),
(36,36,'Palm Point Primary School Shelter',145,0),
(37,37,'Breadfruit Heights Sports Complex',205,1),
(38,38,'Coral Grove Primary School Shelter',230,1),
(39,39,'Coral Estate Community Centre',140,1),
(40,40,'Coral Bay Community Centre',230,1),
(41,41,'Mango Grove Church Hall',200,1),
(42,42,'River Heights Community Centre',35,1),
(43,43,'Mango Village Parish Shelter',125,1),
(44,44,'Pelican Estate Sports Complex',200,1),
(45,45,'Mango Gardens Community Centre',55,0),
(46,46,'Cedar Heights Parish Shelter',110,1),
(47,47,'Sugar Bay Parish Shelter',240,1),
(48,48,'River Bay Church Hall',200,1),
(49,49,'Silver View Sports Complex',90,1),
(50,50,'Sunset Estate Parish Shelter',235,1),
(51,51,'Cotton Heights Parish Shelter',80,1),
(52,52,'River Grove Primary School Shelter',130,1),
(53,53,'Tamarind Point Community Centre',65,1),
(54,54,'Tamarind Bay Church Hall',50,0),
(55,55,'Breadfruit Point Parish Shelter',75,1),
(56,56,'River Estate Community Centre',130,1),
(57,57,'Silver Gardens Community Centre',150,1),
(58,58,'Cedar Point Community Centre',140,1),
(59,59,'Silver Grove Parish Shelter',195,1),
(60,60,'Sugar Estate Sports Complex',215,1),
(61,61,'Palm Village Community Centre',185,1),
(62,62,'Palm Estate Primary School Shelter',80,1),
(63,63,'Harbour Bay Parish Shelter',135,0),
(64,64,'Tamarind Estate Church Hall',85,1),
(65,65,'Mango Heights Church Hall',140,1),
(66,66,'Tamarind View Primary School Shelter',170,1),
(67,67,'Breadfruit View Church Hall',135,1),
(68,68,'Ocean Grove Sports Complex',110,1),
(69,69,'Ocean Village Church Hall',100,1),
(70,70,'Cedar Gardens Community Centre',115,1),
(71,71,'Cedar Village Sports Complex',155,1),
(72,72,'Harbour View Sports Complex',135,0),
(73,73,'Cotton Grove Parish Shelter',195,1),
(74,74,'Sugar Point Church Hall',45,1),
(75,75,'Sunset Grove Church Hall',205,1);

INSERT INTO Household (HouseholdID, CommunityID, CaseNumber, ContactName, PhoneNumber, StreetAddress, HouseholdSize, ConsentDate, RegisteredOn) VALUES
(1,1,'DRM-0001','Marissa Richards','268-773-7793','107 Station Avenue',6,'2026-01-26','2026-02-10'),
(2,2,'DRM-0002','Terrence Joseph','268-464-1614','97 Hill Crescent',5,'2026-01-26','2026-02-03'),
(3,3,'DRM-0003','Terrence Winter','268-464-4427','102 Station Avenue',4,'2026-01-25','2026-02-13'),
(4,4,'DRM-0004','Imani Walters','268-734-2294','72 Hill Crescent',4,'2026-02-14','2026-02-14'),
(5,5,'DRM-0005','Deja Abbott','268-720-6406','29 Station Avenue',2,'2026-01-11','2026-01-16'),
(6,6,'DRM-0006','Jerome Barnes','268-734-2380','73 Old Fort Road',5,'2026-02-19','2026-03-09'),
(7,7,'DRM-0007','Abigail Daniel','268-720-2770','4 Mill Row',7,'2026-02-09','2026-02-10'),
(8,8,'DRM-0008','Devon Isaac','268-773-9411','30 Station Avenue',5,'2026-01-16','2026-01-26'),
(9,9,'DRM-0009','Xavier Nicholas','268-734-6207','78 Station Avenue',3,'2026-01-26','2026-02-05'),
(10,10,'DRM-0010','Renee Peters','268-464-9028','18 Market Street',4,'2026-01-21','2026-02-01'),
(11,11,'DRM-0011','Yolanda Matthew','268-764-4256','48 Mill Row',4,'2026-01-21','2026-02-02'),
(12,12,'DRM-0012','Xavier Baptiste','268-720-1887','105 Old Fort Road',6,'2026-01-24','2026-02-09'),
(13,13,'DRM-0013','Tamika Roberts','268-773-5892','62 Bethel Terrace',2,'2026-02-17','2026-03-05'),
(14,14,'DRM-0014','Zane Henry','268-773-6326','63 School Alley',5,'2026-02-07','2026-02-18'),
(15,15,'DRM-0015','Ricardo Spencer','268-464-3856','98 Mill Row',8,'2026-01-16','2026-02-01'),
(16,16,'DRM-0016','Kayla Baptiste','268-764-2742','119 Bethel Terrace',8,'2026-02-07','2026-02-07'),
(17,17,'DRM-0017','Amara Daniel','268-720-4435','55 Pasture Drive',6,'2026-02-03','2026-02-07'),
(18,18,'DRM-0018','Abigail Williams','268-720-5434','100 Station Avenue',2,'2026-02-06','2026-02-16'),
(19,19,'DRM-0019','Chantelle Roberts','268-788-7422','69 Bethel Terrace',5,'2026-01-28','2026-02-03'),
(20,20,'DRM-0020','Deja Martin','268-773-3508','94 Bay Road',2,'2026-01-14','2026-02-01'),
(21,21,'DRM-0021','Latoya Spencer','268-788-1565','36 Mill Row',8,'2026-01-08','2026-01-13'),
(22,22,'DRM-0022','Darius Roberts','268-734-9852','89 School Alley',2,'2026-01-13','2026-01-18'),
(23,23,'DRM-0023','Sasha Gomes','268-788-1878','97 Bay Road',5,'2026-01-16','2026-01-29'),
(24,24,'DRM-0024','Amara Prince','268-773-9023','117 Pasture Drive',8,'2026-02-15','2026-02-24'),
(25,25,'DRM-0025','Tamika Richards','268-773-6966','114 Pasture Drive',2,'2026-01-19','2026-02-01'),
(26,26,'DRM-0026','Shania Samuel','268-734-3386','92 Pasture Drive',1,'2026-01-14','2026-01-14'),
(27,27,'DRM-0027','Marissa Jarvis','268-464-6783','76 Mill Row',3,'2026-01-08','2026-01-08'),
(28,28,'DRM-0028','Jada Gomes','268-773-4134','112 Church Lane',3,'2026-01-15','2026-01-28'),
(29,29,'DRM-0029','Quincy Francis','268-720-4950','29 Station Avenue',2,'2026-01-17','2026-01-22'),
(30,30,'DRM-0030','Kayla Roberts','268-764-7933','59 School Alley',5,'2026-02-08','2026-02-17'),
(31,31,'DRM-0031','Nia Isaac','268-788-8216','72 Bethel Terrace',4,'2026-02-14','2026-02-20'),
(32,32,'DRM-0032','Nia Walters','268-720-2898','97 Church Lane',3,'2026-02-21','2026-03-12'),
(33,33,'DRM-0033','Priya Abbott','268-720-2886','23 Hill Crescent',5,'2026-02-18','2026-02-24'),
(34,34,'DRM-0034','Vanessa Baptiste','268-464-9960','19 Mill Row',3,'2026-02-01','2026-02-12'),
(35,35,'DRM-0035','Imani Henry','268-464-8808','67 Station Avenue',7,'2026-01-30','2026-02-10'),
(36,36,'DRM-0036','Chantelle Martin','268-720-2760','102 Bay Road',4,'2026-02-05','2026-02-16'),
(37,37,'DRM-0037','Nathaniel Williams','268-764-1790','90 Pasture Drive',3,'2026-02-03','2026-02-11'),
(38,38,'DRM-0038','Darius Francis','268-464-8552','60 School Alley',4,'2026-02-17','2026-03-05'),
(39,39,'DRM-0039','Xavier Peters','268-464-5523','38 Market Street',2,'2026-02-07','2026-02-08'),
(40,40,'DRM-0040','Wesley Martin','268-773-8412','73 Church Lane',3,'2026-01-09','2026-01-27'),
(41,41,'DRM-0041','Malik Charles','268-773-8841','70 Market Street',2,'2026-02-03','2026-02-13'),
(42,42,'DRM-0042','Latoya Thomas','268-464-2722','51 Church Lane',2,'2026-01-13','2026-01-21'),
(43,43,'DRM-0043','Sasha Samuel','268-464-2165','97 Bethel Terrace',4,'2026-01-06','2026-01-16'),
(44,44,'DRM-0044','Fiona Francis','268-720-6030','61 Hill Crescent',3,'2026-02-19','2026-03-05'),
(45,45,'DRM-0045','Imani Roberts','268-720-7554','31 Pasture Drive',6,'2026-02-18','2026-02-28'),
(46,46,'DRM-0046','Yolanda Simon','268-464-9011','32 Bethel Terrace',2,'2026-01-31','2026-02-06'),
(47,47,'DRM-0047','Marissa Barnes','268-464-8803','76 Old Fort Road',4,'2026-02-23','2026-02-23'),
(48,48,'DRM-0048','Andre Lewis','268-720-7303','94 Market Street',4,'2026-02-05','2026-02-09'),
(49,49,'DRM-0049','Omari Payne','268-720-9541','41 Mill Row',5,'2026-01-23','2026-02-10'),
(50,50,'DRM-0050','Omari George','268-734-9519','22 Pasture Drive',2,'2026-01-06','2026-01-17'),
(51,51,'DRM-0051','Sasha Yearwood','268-773-2244','71 Bay Road',4,'2026-01-18','2026-01-21'),
(52,52,'DRM-0052','Renee Richards','268-764-7568','1 Hill Crescent',2,'2026-01-11','2026-01-19'),
(53,53,'DRM-0053','Darius Gomes','268-720-9597','35 School Alley',2,'2026-02-22','2026-02-27'),
(54,54,'DRM-0054','Quincy Henry','268-720-2895','116 Station Avenue',4,'2026-01-07','2026-01-08'),
(55,55,'DRM-0055','Zane George','268-788-8650','108 Pasture Drive',5,'2026-01-27','2026-01-28'),
(56,56,'DRM-0056','Xavier Lewis','268-788-8888','7 Mill Row',2,'2026-01-17','2026-01-19'),
(57,57,'DRM-0057','Terrence Daniel','268-720-1119','37 Bethel Terrace',5,'2026-01-22','2026-02-06'),
(58,58,'DRM-0058','Deja Spencer','268-464-9954','22 Pasture Drive',5,'2026-01-21','2026-02-08'),
(59,59,'DRM-0059','Renee Weekes','268-720-9114','105 Market Street',4,'2026-02-08','2026-02-15'),
(60,60,'DRM-0060','Terrence Phillip','268-764-8602','12 Hill Crescent',1,'2026-02-08','2026-02-21'),
(61,61,'DRM-0061','Abigail Christian','268-773-2464','57 Bethel Terrace',2,'2026-01-29','2026-02-05'),
(62,62,'DRM-0062','Quincy Gomes','268-773-4266','65 School Alley',3,'2026-01-15','2026-01-20'),
(63,63,'DRM-0063','Vanessa Richards','268-464-1310','45 Church Lane',5,'2026-02-03','2026-02-07'),
(64,64,'DRM-0064','Kemar Christian','268-773-4984','106 Station Avenue',6,'2026-02-10','2026-02-14'),
(65,65,'DRM-0065','Renee Payne','268-734-3878','64 Pasture Drive',2,'2026-02-17','2026-02-17'),
(66,66,'DRM-0066','Yolanda Abbott','268-464-9159','81 Old Fort Road',5,'2026-01-29','2026-02-08'),
(67,67,'DRM-0067','Tamika Baptiste','268-734-2363','96 Bethel Terrace',1,'2026-02-06','2026-02-14'),
(68,68,'DRM-0068','Vanessa Abbott','268-464-7180','113 Hill Crescent',8,'2026-01-20','2026-02-08'),
(69,69,'DRM-0069','Vanessa Gomes','268-773-3943','40 Pasture Drive',1,'2026-02-17','2026-02-17'),
(70,70,'DRM-0070','Andre Martin','268-788-3875','92 Station Avenue',4,'2026-01-26','2026-02-02'),
(71,71,'DRM-0071','Yolanda Prince','268-764-3607','78 Pasture Drive',7,'2026-02-16','2026-03-03'),
(72,72,'DRM-0072','Jerome Christian','268-464-3083','1 Bethel Terrace',4,'2026-01-12','2026-01-16'),
(73,73,'DRM-0073','Elijah Nicholas','268-734-1332','57 Bethel Terrace',3,'2026-01-31','2026-02-04'),
(74,74,'DRM-0074','Bianca Walters','268-788-1082','57 Bethel Terrace',2,'2026-01-29','2026-02-05'),
(75,75,'DRM-0075','Vanessa Peters','268-764-2118','109 Old Fort Road',8,'2026-01-25','2026-02-08'),
(76,1,'DRM-0076','Shania Francis','268-764-5872','33 Station Avenue',5,'2026-02-23','2026-03-08'),
(77,2,'DRM-0077','Devon Joseph','268-734-6130','105 Bay Road',2,'2026-02-04','2026-02-21'),
(78,3,'DRM-0078','Ricardo Christian','268-720-4495','90 Mill Row',5,'2026-01-06','2026-01-18');

INSERT INTO Volunteer (VolunteerID, ShelterID, FirstName, LastName, Email, Phone, Role, isActive) VALUES
(1,1,'Kemar','Roberts','volunteer1@example.org','268-773-3989','Field',1),
(2,1,'Amara','Michael','volunteer2@example.org','268-734-9820','Warehouse',1),
(3,1,'Andre','Williams','volunteer3@example.org','268-788-5595','Coordinator',1),
(4,2,'Fiona','Samuel','volunteer4@example.org','268-773-5828','Field',1),
(5,2,'Jamal','Isaac','volunteer5@example.org','268-773-3172','Warehouse',1),
(6,2,'Zane','Winter','volunteer6@example.org','268-764-3806','Coordinator',1),
(7,3,'Sasha','Spencer','volunteer7@example.org','268-788-4039','Field',1),
(8,3,'Vanessa','Payne','volunteer8@example.org','268-734-5534','Warehouse',1),
(9,3,'Tamika','Phillip','volunteer9@example.org','268-734-3644','Coordinator',0),
(10,4,'Omari','Barnes','volunteer10@example.org','268-464-7744','Field',1),
(11,4,'Isaiah','Richards','volunteer11@example.org','268-464-1938','Warehouse',1),
(12,4,'Kemar','Edwards','volunteer12@example.org','268-734-3015','Coordinator',1),
(13,5,'Tamika','Joseph','volunteer13@example.org','268-734-6160','Field',1),
(14,5,'Simone','Gomes','volunteer14@example.org','268-788-1622','Warehouse',1),
(15,5,'Terrence','Williams','volunteer15@example.org','268-720-8580','Coordinator',1),
(16,6,'Terrence','Charles','volunteer16@example.org','268-734-9212','Field',1),
(17,6,'Ricardo','Joseph','volunteer17@example.org','268-734-6837','Warehouse',1),
(18,6,'Xavier','Phillip','volunteer18@example.org','268-734-6415','Coordinator',1),
(19,7,'Jamal','Thomas','volunteer19@example.org','268-764-6224','Field',1),
(20,7,'Andre','Winter','volunteer20@example.org','268-734-4234','Warehouse',1),
(21,7,'Latoya','Yearwood','volunteer21@example.org','268-720-3010','Coordinator',1),
(22,8,'Marissa','Michael','volunteer22@example.org','268-773-6800','Field',1),
(23,8,'Sasha','Simon','volunteer23@example.org','268-764-3069','Warehouse',1),
(24,8,'Darius','Samuel','volunteer24@example.org','268-764-4920','Coordinator',1),
(25,9,'Ricardo','Phillip','volunteer25@example.org','268-720-3051','Field',1),
(26,9,'Vanessa','Daniel','volunteer26@example.org','268-788-9869','Warehouse',1),
(27,9,'Kemar','Daniel','volunteer27@example.org','268-734-3419','Coordinator',1),
(28,10,'Sasha','Matthew','volunteer28@example.org','268-734-9866','Field',1),
(29,10,'Hana','Richards','volunteer29@example.org','268-734-3271','Warehouse',1),
(30,10,'Caleb','Samuel','volunteer30@example.org','268-720-1622','Coordinator',1),
(31,11,'Imani','Winter','volunteer31@example.org','268-734-9527','Field',1),
(32,11,'Kemar','Payne','volunteer32@example.org','268-788-1186','Warehouse',1),
(33,11,'Omari','Prince','volunteer33@example.org','268-464-4634','Coordinator',0),
(34,12,'Darius','Phillip','volunteer34@example.org','268-788-7538','Field',1),
(35,12,'Isaiah','Jarvis','volunteer35@example.org','268-773-5518','Warehouse',1),
(36,12,'Renee','Barnes','volunteer36@example.org','268-734-8524','Coordinator',1),
(37,13,'Fiona','Nicholas','volunteer37@example.org','268-764-6114','Field',1),
(38,13,'Amara','Spencer','volunteer38@example.org','268-764-3519','Warehouse',1),
(39,13,'Darius','Jarvis','volunteer39@example.org','268-773-7690','Coordinator',1),
(40,14,'Amara','Abbott','volunteer40@example.org','268-720-2379','Field',1),
(41,14,'Sasha','Joseph','volunteer41@example.org','268-788-5342','Warehouse',1),
(42,14,'Yolanda','Yearwood','volunteer42@example.org','268-773-4557','Coordinator',1),
(43,15,'Wesley','Yearwood','volunteer43@example.org','268-773-1731','Field',1),
(44,15,'Chantelle','Walters','volunteer44@example.org','268-773-3589','Warehouse',1),
(45,15,'Abigail','Richards','volunteer45@example.org','268-720-7376','Coordinator',1),
(46,16,'Isaiah','Phillip','volunteer46@example.org','268-734-1681','Field',1),
(47,16,'Kayla','Matthew','volunteer47@example.org','268-720-3657','Warehouse',1),
(48,16,'Elijah','Barnes','volunteer48@example.org','268-734-6852','Coordinator',1),
(49,17,'Devon','Henry','volunteer49@example.org','268-788-1154','Field',1),
(50,17,'Bianca','Peters','volunteer50@example.org','268-764-7924','Warehouse',1),
(51,17,'Kemar','Richards','volunteer51@example.org','268-788-9457','Coordinator',1),
(52,18,'Shania','Christian','volunteer52@example.org','268-773-3371','Field',1),
(53,18,'Imani','Davis','volunteer53@example.org','268-773-1032','Warehouse',1),
(54,18,'Nia','Weekes','volunteer54@example.org','268-734-5958','Coordinator',1),
(55,19,'Gareth','Baptiste','volunteer55@example.org','268-773-5065','Field',1),
(56,19,'Amara','Gomes','volunteer56@example.org','268-764-2759','Warehouse',1),
(57,19,'Marissa','Henry','volunteer57@example.org','268-734-5939','Coordinator',1),
(58,20,'Jamal','Weekes','volunteer58@example.org','268-764-9171','Field',1),
(59,20,'Zane','Christian','volunteer59@example.org','268-720-6876','Warehouse',1),
(60,20,'Yolanda','Peters','volunteer60@example.org','268-734-2352','Coordinator',0),
(61,21,'Tamika','Simon','volunteer61@example.org','268-734-5346','Field',1),
(62,21,'Elijah','Weekes','volunteer62@example.org','268-734-8087','Warehouse',1),
(63,21,'Jerome','Baptiste','volunteer63@example.org','268-734-9080','Coordinator',1),
(64,22,'Simone','Prince','volunteer64@example.org','268-720-8585','Field',1),
(65,22,'Zane','Joseph','volunteer65@example.org','268-764-7252','Warehouse',1),
(66,22,'Elijah','Prince','volunteer66@example.org','268-788-3090','Coordinator',1),
(67,23,'Zane','Yearwood','volunteer67@example.org','268-464-6243','Field',1),
(68,23,'Terrence','Michael','volunteer68@example.org','268-720-9931','Warehouse',1),
(69,23,'Malik','Abbott','volunteer69@example.org','268-734-3350','Coordinator',1),
(70,24,'Chantelle','Williams','volunteer70@example.org','268-734-8504','Field',1),
(71,24,'Renee','Lewis','volunteer71@example.org','268-464-6393','Warehouse',1),
(72,24,'Gareth','Isaac','volunteer72@example.org','268-464-9104','Coordinator',1),
(73,25,'Elijah','Williams','volunteer73@example.org','268-720-7953','Field',1),
(74,25,'Zane','Gomes','volunteer74@example.org','268-764-3833','Warehouse',1),
(75,25,'Malik','Weekes','volunteer75@example.org','268-788-5131','Coordinator',1);

INSERT INTO Inventory (InventoryID, ShelterID, ItemName, QuantityOnHand) VALUES
(1,1,'Baby Supplies',41),
(2,1,'Flashlight',82),
(3,1,'Food Pack',56),
(4,2,'Canned Food',37),
(5,2,'Sleeping Mat',62),
(6,2,'First Aid Kit',0),
(7,3,'Cleaning Supplies',80),
(8,3,'Mosquito Net',56),
(9,3,'Hygiene Kit',66),
(10,4,'Rice',88),
(11,4,'Water Container',39),
(12,4,'Blanket',3),
(13,5,'Tarpaulin',62),
(14,5,'Drinking Water',65),
(15,5,'Baby Supplies',57),
(16,6,'Flashlight',25),
(17,6,'Food Pack',27),
(18,6,'Canned Food',6),
(19,7,'Sleeping Mat',68),
(20,7,'First Aid Kit',66),
(21,7,'Cleaning Supplies',43),
(22,8,'Mosquito Net',89),
(23,8,'Hygiene Kit',40),
(24,8,'Rice',4),
(25,9,'Water Container',91),
(26,9,'Blanket',44),
(27,9,'Tarpaulin',87),
(28,10,'Drinking Water',51),
(29,10,'Baby Supplies',55),
(30,10,'Flashlight',8),
(31,11,'Food Pack',25),
(32,11,'Canned Food',84),
(33,11,'Sleeping Mat',56),
(34,12,'First Aid Kit',89),
(35,12,'Cleaning Supplies',56),
(36,12,'Mosquito Net',3),
(37,13,'Hygiene Kit',81),
(38,13,'Rice',18),
(39,13,'Water Container',20),
(40,14,'Blanket',70),
(41,14,'Tarpaulin',83),
(42,14,'Drinking Water',2),
(43,15,'Baby Supplies',70),
(44,15,'Flashlight',30),
(45,15,'Food Pack',38),
(46,16,'Canned Food',32),
(47,16,'Sleeping Mat',61),
(48,16,'First Aid Kit',1),
(49,17,'Cleaning Supplies',50),
(50,17,'Mosquito Net',42),
(51,17,'Hygiene Kit',36),
(52,18,'Rice',72),
(53,18,'Water Container',20),
(54,18,'Blanket',5),
(55,19,'Tarpaulin',48),
(56,19,'Drinking Water',27),
(57,19,'Baby Supplies',28),
(58,20,'Flashlight',37),
(59,20,'Food Pack',37),
(60,20,'Canned Food',7),
(61,21,'Sleeping Mat',75),
(62,21,'First Aid Kit',55),
(63,21,'Cleaning Supplies',79),
(64,22,'Mosquito Net',14),
(65,22,'Hygiene Kit',19),
(66,22,'Rice',5),
(67,23,'Water Container',38),
(68,23,'Blanket',79),
(69,23,'Tarpaulin',89),
(70,24,'Drinking Water',69),
(71,24,'Baby Supplies',39),
(72,24,'Flashlight',5),
(73,25,'Food Pack',36),
(74,25,'Canned Food',40),
(75,25,'Sleeping Mat',51),
(76,1,'Soap',6),
(77,2,'Face Masks',45),
(78,3,'Batteries',80);

INSERT INTO Donation (DonationID, InventoryID, VolunteerID, DonorName, Quantity, ReceivedOn) VALUES
(1,1,2,'Island Relief Group',47,'2026-03-04'),
(2,2,2,'Community Support Network',87,'2026-03-01'),
(3,3,2,'Anonymous',67,'2026-03-06'),
(4,4,5,'Fishermen Co-operative',43,'2026-03-01'),
(5,5,5,'St. John’s Youth Club',65,'2026-03-12'),
(6,6,5,'Fishermen Co-operative',10,'2026-03-11'),
(7,7,8,'Community Support Network',91,'2026-03-08'),
(8,8,8,'Rotary Volunteers',63,'2026-03-16'),
(9,9,8,'Village Bakery',75,'2026-03-04'),
(10,10,11,'Village Bakery',98,'2026-03-04'),
(11,11,11,'Community Support Network',47,'2026-02-25'),
(12,12,11,'Coral Coast Traders',13,'2026-03-03'),
(13,13,14,'Community Support Network',65,'2026-02-23'),
(14,14,14,'Island Relief Group',75,'2026-02-27'),
(15,15,14,'Island Relief Group',63,'2026-03-13'),
(16,16,17,'Sunrise Hardware',30,'2026-02-26'),
(17,17,17,'Harbour Supplies Ltd',38,'2026-02-22'),
(18,18,17,'Island Relief Group',14,'2026-03-16'),
(19,19,20,'Island Relief Group',73,'2026-03-07'),
(20,20,20,'Antigua Community Fund',67,'2026-02-25'),
(21,21,20,'Village Bakery',52,'2026-03-05'),
(22,22,23,'Harbour Supplies Ltd',93,'2026-03-11'),
(23,23,23,'Fishermen Co-operative',47,'2026-03-03'),
(24,24,23,'Leeward Pharmacy',8,'2026-03-02'),
(25,25,26,'Community Support Network',98,'2026-03-08'),
(26,26,26,'Village Bakery',49,'2026-03-08'),
(27,27,26,'Fishermen Co-operative',97,'2026-03-06'),
(28,28,29,'Anonymous',56,'2026-02-23'),
(29,29,29,'Leeward Pharmacy',67,'2026-03-14'),
(30,30,29,'Rotary Volunteers',14,'2026-03-12'),
(31,31,32,'Sunrise Hardware',34,'2026-03-03'),
(32,32,32,'Rotary Volunteers',93,'2026-03-04'),
(33,33,32,'Fishermen Co-operative',64,'2026-02-28'),
(34,34,35,'Antigua Community Fund',99,'2026-02-20'),
(35,35,35,'Island Relief Group',61,'2026-03-05'),
(36,36,35,'Community Support Network',10,'2026-02-21'),
(37,37,38,'Leeward Pharmacy',85,'2026-03-06'),
(38,38,38,'Sunrise Hardware',22,'2026-03-01'),
(39,39,38,'Island Relief Group',25,'2026-02-23'),
(40,40,41,'Harbour Supplies Ltd',72,'2026-03-09'),
(41,41,41,'Rotary Volunteers',86,'2026-03-13'),
(42,42,41,'Anonymous',12,'2026-02-28'),
(43,43,44,'Island Relief Group',81,'2026-03-10'),
(44,44,44,'Sunrise Hardware',39,'2026-02-20'),
(45,45,44,'Coral Coast Traders',43,'2026-02-28'),
(46,46,47,'Rotary Volunteers',42,'2026-03-16'),
(47,47,47,'St. John’s Youth Club',68,'2026-02-22'),
(48,48,47,'Rotary Volunteers',9,'2026-02-28'),
(49,49,50,'Island Relief Group',61,'2026-03-09'),
(50,50,50,'Fishermen Co-operative',51,'2026-03-06'),
(51,51,50,'Harbour Supplies Ltd',47,'2026-03-09'),
(52,52,53,'Leeward Pharmacy',79,'2026-03-03'),
(53,53,53,'St. John’s Youth Club',26,'2026-03-12'),
(54,54,53,'Antigua Community Fund',17,'2026-02-27'),
(55,55,56,'Harbour Supplies Ltd',53,'2026-03-06'),
(56,56,56,'Anonymous',36,'2026-02-28'),
(57,57,56,'Anonymous',37,'2026-03-14'),
(58,58,59,'Island Relief Group',40,'2026-03-12'),
(59,59,59,'Rotary Volunteers',43,'2026-02-20'),
(60,60,59,'Coral Coast Traders',13,'2026-03-09'),
(61,61,62,'Leeward Pharmacy',87,'2026-03-13'),
(62,62,62,'Sunrise Hardware',65,'2026-03-03'),
(63,63,62,'Sunrise Hardware',85,'2026-03-03'),
(64,64,65,'Sunrise Hardware',23,'2026-03-05'),
(65,65,65,'Leeward Pharmacy',27,'2026-03-07'),
(66,66,65,'Island Relief Group',10,'2026-02-23'),
(67,67,68,'Sunrise Hardware',45,'2026-02-28'),
(68,68,68,'Antigua Community Fund',85,'2026-03-07'),
(69,69,68,'Fishermen Co-operative',97,'2026-03-01'),
(70,70,71,'Coral Coast Traders',72,'2026-03-09'),
(71,71,71,'Rotary Volunteers',48,'2026-03-11'),
(72,72,71,'Anonymous',16,'2026-03-14'),
(73,73,74,'Island Relief Group',42,'2026-03-15'),
(74,74,74,'Community Support Network',47,'2026-03-01'),
(75,75,74,'Anonymous',61,'2026-03-14'),
(76,76,2,'Anonymous',6,'2026-03-05'),
(77,77,5,'Anonymous',45,'2026-03-05'),
(78,78,8,'Anonymous',80,'2026-03-05');

INSERT INTO Request (RequestID, HouseholdID, InventoryID, QuantityRequested, Urgency, Status, RequestedOn) VALUES
(1,1,1,6,'High','Pending','2026-04-09'),
(2,2,2,5,'Medium','Pending','2026-04-23'),
(3,3,3,11,'Medium','Pending','2026-04-13'),
(4,4,4,6,'Low','Pending','2026-04-08'),
(5,5,5,5,'High','Pending','2026-04-26'),
(6,6,6,10,'High','Pending','2026-04-28'),
(7,7,7,11,'Medium','Pending','2026-04-08'),
(8,8,8,7,'High','Pending','2026-04-28'),
(9,9,9,9,'Medium','Pending','2026-03-20'),
(10,10,10,12,'High','Pending','2026-04-12'),
(11,11,11,8,'High','Pending','2026-03-21'),
(12,12,12,10,'Medium','Pending','2026-04-19'),
(13,13,13,3,'Medium','Pending','2026-03-26'),
(14,14,14,10,'Medium','Pending','2026-04-22'),
(15,15,15,8,'Medium','Pending','2026-03-20'),
(16,16,16,5,'Medium','Pending','2026-04-15'),
(17,17,17,11,'High','Pending','2026-04-10'),
(18,18,18,8,'Low','Pending','2026-04-17'),
(19,19,19,5,'Low','Pending','2026-04-18'),
(20,20,20,3,'Medium','Pending','2026-04-11'),
(21,21,21,9,'Medium','Pending','2026-04-05'),
(22,22,22,4,'Medium','Pending','2026-03-30'),
(23,23,23,7,'Medium','Pending','2026-04-16'),
(24,24,24,4,'Medium','Pending','2026-03-25'),
(25,25,25,9,'High','Pending','2026-04-26'),
(26,26,26,5,'Medium','Pending','2026-04-05'),
(27,27,27,10,'Medium','Pending','2026-04-05'),
(28,28,28,5,'Medium','Pending','2026-04-22'),
(29,29,29,12,'Low','Pending','2026-04-01'),
(30,30,30,8,'High','Pending','2026-03-27'),
(31,31,31,9,'Medium','Pending','2026-04-27'),
(32,32,32,9,'High','Pending','2026-04-17'),
(33,33,33,8,'Low','Pending','2026-04-11'),
(34,34,34,10,'Low','Pending','2026-04-15'),
(35,35,35,7,'Medium','Pending','2026-04-23'),
(36,36,36,7,'Medium','Pending','2026-04-05'),
(37,37,37,4,'Low','Pending','2026-03-23'),
(38,38,38,4,'High','Pending','2026-04-23'),
(39,39,39,5,'Low','Pending','2026-04-15'),
(40,40,40,4,'Critical','Pending','2026-04-13'),
(41,41,41,3,'High','Pending','2026-04-07'),
(42,42,42,10,'Low','Pending','2026-03-23'),
(43,43,43,11,'Low','Pending','2026-04-14'),
(44,44,44,9,'High','Pending','2026-04-17'),
(45,45,45,7,'High','Pending','2026-03-26'),
(46,46,46,10,'Medium','Pending','2026-03-29'),
(47,47,47,7,'Low','Pending','2026-03-26'),
(48,48,48,8,'Medium','Pending','2026-03-24'),
(49,49,49,11,'Low','Pending','2026-04-10'),
(50,50,50,11,'Low','Pending','2026-04-23'),
(51,51,51,11,'Medium','Pending','2026-03-28'),
(52,52,52,7,'High','Pending','2026-04-13'),
(53,53,53,6,'Low','Pending','2026-03-31'),
(54,54,54,12,'Low','Pending','2026-04-07'),
(55,55,55,7,'Medium','Pending','2026-03-22'),
(56,56,56,9,'High','Pending','2026-03-26'),
(57,57,57,9,'Low','Pending','2026-04-09'),
(58,58,58,3,'Critical','Pending','2026-04-07'),
(59,59,59,6,'Critical','Pending','2026-03-20'),
(60,60,60,8,'Low','Pending','2026-04-20'),
(61,61,61,12,'Low','Pending','2026-04-11'),
(62,62,62,10,'High','Pending','2026-03-23'),
(63,63,63,6,'Medium','Pending','2026-04-05'),
(64,64,64,9,'Medium','Pending','2026-03-25'),
(65,65,65,10,'Critical','Pending','2026-03-23'),
(66,66,66,5,'High','Pending','2026-04-19'),
(67,67,67,7,'Low','Pending','2026-04-16'),
(68,68,68,6,'Medium','Pending','2026-03-20'),
(69,69,69,8,'Low','Pending','2026-03-28'),
(70,70,70,5,'Medium','Pending','2026-04-16'),
(71,71,71,9,'Low','Pending','2026-04-14'),
(72,72,72,11,'High','Pending','2026-04-25'),
(73,73,73,6,'High','Pending','2026-04-10'),
(74,74,74,7,'Low','Pending','2026-04-18'),
(75,75,75,12,'Medium','Pending','2026-04-18'),
(76,1,1,1,'High','Cancelled','2026-05-06'),
(77,2,2,3,'Medium','Cancelled','2026-05-15'),
(78,3,3,1,'Medium','Cancelled','2026-06-02'),
(79,4,4,5,'High','Cancelled','2026-05-18'),
(80,5,5,3,'Medium','Cancelled','2026-05-07');

UPDATE Inventory SET QuantityOnHand = 100000;
INSERT INTO Distribution (DistributionID, RequestID, VolunteerID, Quantity, DistributedOn) VALUES
(1,1,1,6,'2026-05-11'),
(2,2,1,5,'2026-05-26'),
(3,3,1,11,'2026-06-14'),
(4,4,4,6,'2026-05-03'),
(5,5,4,3,'2026-05-09'),
(6,6,4,10,'2026-05-20'),
(7,7,7,11,'2026-05-27'),
(8,8,7,7,'2026-06-02'),
(9,9,7,9,'2026-05-27'),
(10,10,10,10,'2026-05-16'),
(11,11,10,8,'2026-05-07'),
(12,12,10,10,'2026-05-11'),
(13,13,13,3,'2026-05-08'),
(14,14,13,10,'2026-06-10'),
(15,15,13,6,'2026-05-07'),
(16,16,16,5,'2026-05-07'),
(17,17,16,11,'2026-06-08'),
(18,18,16,8,'2026-05-30'),
(19,19,19,5,'2026-05-28'),
(20,20,19,1,'2026-05-07'),
(21,21,19,9,'2026-06-04'),
(22,22,22,4,'2026-05-01'),
(23,23,22,7,'2026-05-07'),
(24,24,22,4,'2026-06-06'),
(25,25,25,7,'2026-05-20'),
(26,26,25,5,'2026-05-03'),
(27,27,25,10,'2026-05-14'),
(28,28,28,5,'2026-05-20'),
(29,29,28,12,'2026-06-08'),
(30,30,28,6,'2026-06-12'),
(31,31,31,9,'2026-05-25'),
(32,32,31,9,'2026-06-07'),
(33,33,31,8,'2026-05-25'),
(34,34,34,10,'2026-05-30'),
(35,35,34,5,'2026-05-04'),
(36,36,34,7,'2026-05-01'),
(37,37,37,4,'2026-05-24'),
(38,38,37,4,'2026-06-03'),
(39,39,37,5,'2026-05-15'),
(40,40,40,2,'2026-05-03'),
(41,41,40,3,'2026-05-27'),
(42,42,40,10,'2026-05-27'),
(43,43,43,11,'2026-05-04'),
(44,44,43,9,'2026-06-10'),
(45,45,43,5,'2026-05-09'),
(46,46,46,10,'2026-05-14'),
(47,47,46,7,'2026-05-13'),
(48,48,46,8,'2026-05-01'),
(49,49,49,11,'2026-05-17'),
(50,50,49,9,'2026-05-05'),
(51,51,49,11,'2026-05-11'),
(52,52,52,7,'2026-05-17'),
(53,53,52,6,'2026-05-24'),
(54,54,52,12,'2026-06-04'),
(55,55,55,5,'2026-05-20'),
(56,56,55,9,'2026-05-14'),
(57,57,55,9,'2026-05-19'),
(58,58,58,3,'2026-05-28'),
(59,59,58,6,'2026-05-02'),
(60,60,58,6,'2026-06-03'),
(61,61,61,12,'2026-06-13'),
(62,62,61,10,'2026-06-10'),
(63,63,61,6,'2026-06-05'),
(64,64,64,9,'2026-06-10'),
(65,65,64,8,'2026-06-11'),
(66,66,64,5,'2026-05-26'),
(67,67,67,7,'2026-05-15'),
(68,68,67,6,'2026-05-08'),
(69,69,67,8,'2026-05-13'),
(70,70,70,3,'2026-05-19'),
(71,71,70,9,'2026-05-25'),
(72,72,70,11,'2026-06-01'),
(73,73,73,6,'2026-06-05'),
(74,74,73,7,'2026-05-12'),
(75,75,73,10,'2026-05-03');

UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 1;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 2;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 3;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 4;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 5;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 6;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 7;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 8;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 9;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 10;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 11;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 12;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 13;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 14;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 15;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 16;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 17;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 18;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 19;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 20;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 21;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 22;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 23;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 24;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 25;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 26;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 27;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 28;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 29;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 30;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 31;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 32;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 33;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 34;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 35;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 36;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 37;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 38;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 39;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 40;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 41;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 42;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 43;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 44;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 45;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 46;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 47;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 48;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 49;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 50;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 51;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 52;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 53;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 54;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 55;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 56;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 57;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 58;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 59;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 60;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 61;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 62;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 63;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 64;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 65;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 66;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 67;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 68;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 69;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 70;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 71;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 72;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 73;
UPDATE Request SET Status = 'Fulfilled' WHERE RequestID = 74;
UPDATE Request SET Status = 'Pending' WHERE RequestID = 75;
UPDATE Request SET Status = 'Cancelled' WHERE RequestID = 76;
UPDATE Request SET Status = 'Cancelled' WHERE RequestID = 77;
UPDATE Request SET Status = 'Cancelled' WHERE RequestID = 78;
UPDATE Request SET Status = 'Cancelled' WHERE RequestID = 79;
UPDATE Request SET Status = 'Cancelled' WHERE RequestID = 80;
UPDATE Inventory SET QuantityOnHand = 41 WHERE InventoryID = 1;
UPDATE Inventory SET QuantityOnHand = 82 WHERE InventoryID = 2;
UPDATE Inventory SET QuantityOnHand = 56 WHERE InventoryID = 3;
UPDATE Inventory SET QuantityOnHand = 37 WHERE InventoryID = 4;
UPDATE Inventory SET QuantityOnHand = 62 WHERE InventoryID = 5;
UPDATE Inventory SET QuantityOnHand = 0 WHERE InventoryID = 6;
UPDATE Inventory SET QuantityOnHand = 80 WHERE InventoryID = 7;
UPDATE Inventory SET QuantityOnHand = 56 WHERE InventoryID = 8;
UPDATE Inventory SET QuantityOnHand = 66 WHERE InventoryID = 9;
UPDATE Inventory SET QuantityOnHand = 88 WHERE InventoryID = 10;
UPDATE Inventory SET QuantityOnHand = 39 WHERE InventoryID = 11;
UPDATE Inventory SET QuantityOnHand = 3 WHERE InventoryID = 12;
UPDATE Inventory SET QuantityOnHand = 62 WHERE InventoryID = 13;
UPDATE Inventory SET QuantityOnHand = 65 WHERE InventoryID = 14;
UPDATE Inventory SET QuantityOnHand = 57 WHERE InventoryID = 15;
UPDATE Inventory SET QuantityOnHand = 25 WHERE InventoryID = 16;
UPDATE Inventory SET QuantityOnHand = 27 WHERE InventoryID = 17;
UPDATE Inventory SET QuantityOnHand = 6 WHERE InventoryID = 18;
UPDATE Inventory SET QuantityOnHand = 68 WHERE InventoryID = 19;
UPDATE Inventory SET QuantityOnHand = 66 WHERE InventoryID = 20;
UPDATE Inventory SET QuantityOnHand = 43 WHERE InventoryID = 21;
UPDATE Inventory SET QuantityOnHand = 89 WHERE InventoryID = 22;
UPDATE Inventory SET QuantityOnHand = 40 WHERE InventoryID = 23;
UPDATE Inventory SET QuantityOnHand = 4 WHERE InventoryID = 24;
UPDATE Inventory SET QuantityOnHand = 91 WHERE InventoryID = 25;
UPDATE Inventory SET QuantityOnHand = 44 WHERE InventoryID = 26;
UPDATE Inventory SET QuantityOnHand = 87 WHERE InventoryID = 27;
UPDATE Inventory SET QuantityOnHand = 51 WHERE InventoryID = 28;
UPDATE Inventory SET QuantityOnHand = 55 WHERE InventoryID = 29;
UPDATE Inventory SET QuantityOnHand = 8 WHERE InventoryID = 30;
UPDATE Inventory SET QuantityOnHand = 25 WHERE InventoryID = 31;
UPDATE Inventory SET QuantityOnHand = 84 WHERE InventoryID = 32;
UPDATE Inventory SET QuantityOnHand = 56 WHERE InventoryID = 33;
UPDATE Inventory SET QuantityOnHand = 89 WHERE InventoryID = 34;
UPDATE Inventory SET QuantityOnHand = 56 WHERE InventoryID = 35;
UPDATE Inventory SET QuantityOnHand = 3 WHERE InventoryID = 36;
UPDATE Inventory SET QuantityOnHand = 81 WHERE InventoryID = 37;
UPDATE Inventory SET QuantityOnHand = 18 WHERE InventoryID = 38;
UPDATE Inventory SET QuantityOnHand = 20 WHERE InventoryID = 39;
UPDATE Inventory SET QuantityOnHand = 70 WHERE InventoryID = 40;
UPDATE Inventory SET QuantityOnHand = 83 WHERE InventoryID = 41;
UPDATE Inventory SET QuantityOnHand = 2 WHERE InventoryID = 42;
UPDATE Inventory SET QuantityOnHand = 70 WHERE InventoryID = 43;
UPDATE Inventory SET QuantityOnHand = 30 WHERE InventoryID = 44;
UPDATE Inventory SET QuantityOnHand = 38 WHERE InventoryID = 45;
UPDATE Inventory SET QuantityOnHand = 32 WHERE InventoryID = 46;
UPDATE Inventory SET QuantityOnHand = 61 WHERE InventoryID = 47;
UPDATE Inventory SET QuantityOnHand = 1 WHERE InventoryID = 48;
UPDATE Inventory SET QuantityOnHand = 50 WHERE InventoryID = 49;
UPDATE Inventory SET QuantityOnHand = 42 WHERE InventoryID = 50;
UPDATE Inventory SET QuantityOnHand = 36 WHERE InventoryID = 51;
UPDATE Inventory SET QuantityOnHand = 72 WHERE InventoryID = 52;
UPDATE Inventory SET QuantityOnHand = 20 WHERE InventoryID = 53;
UPDATE Inventory SET QuantityOnHand = 5 WHERE InventoryID = 54;
UPDATE Inventory SET QuantityOnHand = 48 WHERE InventoryID = 55;
UPDATE Inventory SET QuantityOnHand = 27 WHERE InventoryID = 56;
UPDATE Inventory SET QuantityOnHand = 28 WHERE InventoryID = 57;
UPDATE Inventory SET QuantityOnHand = 37 WHERE InventoryID = 58;
UPDATE Inventory SET QuantityOnHand = 37 WHERE InventoryID = 59;
UPDATE Inventory SET QuantityOnHand = 7 WHERE InventoryID = 60;
UPDATE Inventory SET QuantityOnHand = 75 WHERE InventoryID = 61;
UPDATE Inventory SET QuantityOnHand = 55 WHERE InventoryID = 62;
UPDATE Inventory SET QuantityOnHand = 79 WHERE InventoryID = 63;
UPDATE Inventory SET QuantityOnHand = 14 WHERE InventoryID = 64;
UPDATE Inventory SET QuantityOnHand = 19 WHERE InventoryID = 65;
UPDATE Inventory SET QuantityOnHand = 5 WHERE InventoryID = 66;
UPDATE Inventory SET QuantityOnHand = 38 WHERE InventoryID = 67;
UPDATE Inventory SET QuantityOnHand = 79 WHERE InventoryID = 68;
UPDATE Inventory SET QuantityOnHand = 89 WHERE InventoryID = 69;
UPDATE Inventory SET QuantityOnHand = 69 WHERE InventoryID = 70;
UPDATE Inventory SET QuantityOnHand = 39 WHERE InventoryID = 71;
UPDATE Inventory SET QuantityOnHand = 5 WHERE InventoryID = 72;
UPDATE Inventory SET QuantityOnHand = 36 WHERE InventoryID = 73;
UPDATE Inventory SET QuantityOnHand = 40 WHERE InventoryID = 74;
UPDATE Inventory SET QuantityOnHand = 51 WHERE InventoryID = 75;
UPDATE Inventory SET QuantityOnHand = 6 WHERE InventoryID = 76;
UPDATE Inventory SET QuantityOnHand = 45 WHERE InventoryID = 77;
UPDATE Inventory SET QuantityOnHand = 80 WHERE InventoryID = 78;
COMMIT;
