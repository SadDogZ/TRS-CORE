-- MySQL dump 10.13  Distrib 8.4.11, for Linux (x86_64)
--
-- Host: localhost    Database: credentials
-- ------------------------------------------------------
-- Server version	8.4.11


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `AddendumStatus`
--

DROP TABLE IF EXISTS `AddendumStatus`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AddendumStatus` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `allowsWork` tinyint(1) NOT NULL DEFAULT '0',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `sortOrder` int NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `AddendumStatus_code_key` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AddendumStatus`
--

LOCK TABLES `AddendumStatus` WRITE;
/*!40000 ALTER TABLE `AddendumStatus` DISABLE KEYS */;
INSERT INTO `AddendumStatus` VALUES (1,'DRAFT','Черновик',0,1,1,'2026-11-13 11:12:37.384','2026-11-13 11:12:37.384'),(2,'ACTIVE','Действует',1,1,2,'2026-11-13 11:12:37.384','2026-11-13 11:12:37.384'),(3,'CLOSED','Закрыто',0,1,3,'2026-11-13 11:12:37.384','2026-11-13 11:12:37.384');
/*!40000 ALTER TABLE `AddendumStatus` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AddendumWorkPermission`
--

DROP TABLE IF EXISTS `AddendumWorkPermission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AddendumWorkPermission` (
  `id` int NOT NULL AUTO_INCREMENT,
  `addendumId` int NOT NULL,
  `workTypeId` int NOT NULL,
  `isAllowed` tinyint(1) NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `AddendumWorkPermission_addendumId_workTypeId_key` (`addendumId`,`workTypeId`),
  KEY `AddendumWorkPermission_workTypeId_isAllowed_idx` (`workTypeId`,`isAllowed`),
  CONSTRAINT `AddendumWorkPermission_addendumId_fkey` FOREIGN KEY (`addendumId`) REFERENCES `ContractAddendum` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `AddendumWorkPermission_workTypeId_fkey` FOREIGN KEY (`workTypeId`) REFERENCES `WorkType` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AddendumWorkPermission`
--

LOCK TABLES `AddendumWorkPermission` WRITE;
/*!40000 ALTER TABLE `AddendumWorkPermission` DISABLE KEYS */;
/*!40000 ALTER TABLE `AddendumWorkPermission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AssignmentStatus`
--

DROP TABLE IF EXISTS `AssignmentStatus`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AssignmentStatus` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `sortOrder` int NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `AssignmentStatus_code_key` (`code`),
  KEY `AssignmentStatus_isActive_sortOrder_idx` (`isActive`,`sortOrder`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AssignmentStatus`
--

LOCK TABLES `AssignmentStatus` WRITE;
/*!40000 ALTER TABLE `AssignmentStatus` DISABLE KEYS */;
INSERT INTO `AssignmentStatus` VALUES (1,'ACTIVE','Действующее',1,1,'2026-11-13 11:12:37.370','2026-11-13 11:12:37.370'),(2,'CLOSED','Закрыто',1,2,'2026-11-13 11:12:37.370','2026-11-13 11:12:37.370'),(3,'TRANSFERRED','Переведено',1,3,'2026-11-13 11:12:37.370','2026-11-13 11:12:37.370');
/*!40000 ALTER TABLE `AssignmentStatus` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AuditLog`
--

DROP TABLE IF EXISTS `AuditLog`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AuditLog` (
  `id` int NOT NULL AUTO_INCREMENT,
  `actorId` int DEFAULT NULL,
  `action` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entityType` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entityId` int DEFAULT NULL,
  `targetUserId` int DEFAULT NULL,
  `diff` json DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `AuditLog_createdAt_idx` (`createdAt`),
  KEY `AuditLog_targetUserId_idx` (`targetUserId`),
  KEY `AuditLog_actorId_fkey` (`actorId`),
  CONSTRAINT `AuditLog_actorId_fkey` FOREIGN KEY (`actorId`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `AuditLog_targetUserId_fkey` FOREIGN KEY (`targetUserId`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=170 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AuditLog`
--

LOCK TABLES `AuditLog` WRITE;
/*!40000 ALTER TABLE `AuditLog` DISABLE KEYS */;
INSERT INTO `AuditLog` VALUES (1,1,'user.create','User',2,2,'{\"email\": {\"to\": \"bpo_senior_mech@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_senior_mech\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 101-21-11\", \"from\": null}, \"fullName\": {\"to\": \"Андреев Максим Игоревич\", \"from\": null}, \"position\": {\"to\": \"Старший механик\", \"from\": null}}','2026-11-13 08:32:40.187'),(2,1,'user.create','User',3,3,'{\"email\": {\"to\": \"bpo_nzv_mgr@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_mgr\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 102-22-12\", \"from\": null}, \"fullName\": {\"to\": \"Беляев Роман Сергеевич\", \"from\": null}, \"position\": {\"to\": \"Менеджер БПО\", \"from\": null}}','2026-11-13 08:32:40.579'),(3,1,'user.create','User',4,4,'{\"email\": {\"to\": \"bpo_astr_mgr@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_mgr\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 108-28-18\", \"from\": null}, \"fullName\": {\"to\": \"Зайцев Никита Алексеевич\", \"from\": null}, \"position\": {\"to\": \"Менеджер БПО\", \"from\": null}}','2026-11-13 08:32:40.926'),(4,1,'user.create','User',5,5,'{\"email\": {\"to\": \"bpo_usi_mgr@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_mgr\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 114-34-24\", \"from\": null}, \"fullName\": {\"to\": \"Орлов Матвей Константинович\", \"from\": null}, \"position\": {\"to\": \"Менеджер БПО\", \"from\": null}}','2026-11-13 08:32:41.274'),(5,1,'user.create','User',6,6,'{\"email\": {\"to\": \"bpo_nur_mgr@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_mgr\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 120-40-30\", \"from\": null}, \"fullName\": {\"to\": \"Фомин Артём Валерьевич\", \"from\": null}, \"position\": {\"to\": \"Менеджер БПО\", \"from\": null}}','2026-11-13 08:32:41.610'),(6,1,'user.create','User',7,7,'{\"email\": {\"to\": \"bpo_ysh_mgr@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_mgr\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 126-46-36\", \"from\": null}, \"fullName\": {\"to\": \"Юдин Михаил Евгеньевич\", \"from\": null}, \"position\": {\"to\": \"Менеджер БПО\", \"from\": null}}','2026-11-13 08:32:41.935'),(7,1,'user.create','User',8,8,'{\"email\": {\"to\": \"bpo_nzv_coord@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_coord\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 103-23-13\", \"from\": null}, \"fullName\": {\"to\": \"Воробьёв Кирилл Андреевич\", \"from\": null}, \"position\": {\"to\": \"Координатор проекта\", \"from\": null}}','2026-11-13 08:32:42.268'),(8,1,'user.create','User',9,9,'{\"email\": {\"to\": \"bpo_astr_coord@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_coord\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 109-29-19\", \"from\": null}, \"fullName\": {\"to\": \"Ильин Михаил Романович\", \"from\": null}, \"position\": {\"to\": \"Координатор проекта\", \"from\": null}}','2026-11-13 08:32:42.610'),(9,1,'user.create','User',10,10,'{\"email\": {\"to\": \"bpo_usi_coord@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_coord\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 115-35-25\", \"from\": null}, \"fullName\": {\"to\": \"Павлов Андрей Аркадьевич\", \"from\": null}, \"position\": {\"to\": \"Координатор проекта\", \"from\": null}}','2026-11-13 08:32:42.954'),(10,1,'user.create','User',11,11,'{\"email\": {\"to\": \"bpo_nur_coord@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_coord\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 121-41-31\", \"from\": null}, \"fullName\": {\"to\": \"Харитонов Игорь Петрович\", \"from\": null}, \"position\": {\"to\": \"Координатор проекта\", \"from\": null}}','2026-11-13 08:32:43.324'),(11,1,'user.create','User',12,12,'{\"email\": {\"to\": \"bpo_ysh_coord@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_coord\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 127-47-37\", \"from\": null}, \"fullName\": {\"to\": \"Яковлев Кирилл Владимирович\", \"from\": null}, \"position\": {\"to\": \"Координатор проекта\", \"from\": null}}','2026-11-13 08:32:43.650'),(12,1,'user.create','User',13,13,'{\"email\": {\"to\": \"bpo_nzv_mech_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_mech_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 104-24-14\", \"from\": null}, \"fullName\": {\"to\": \"Гаврилов Денис Павлович\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:43.974'),(13,1,'user.create','User',14,14,'{\"email\": {\"to\": \"bpo_nzv_mech_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_mech_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 106-26-16\", \"from\": null}, \"fullName\": {\"to\": \"Егоров Илья Максимович\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:44.299'),(14,1,'user.create','User',15,15,'{\"email\": {\"to\": \"bpo_astr_mech_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_mech_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 110-30-20\", \"from\": null}, \"fullName\": {\"to\": \"Козлов Егор Владимирович\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:44.643'),(15,1,'user.create','User',16,16,'{\"email\": {\"to\": \"bpo_astr_mech_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_mech_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 112-32-22\", \"from\": null}, \"fullName\": {\"to\": \"Макаров Тимофей Ильич\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:44.997'),(16,1,'user.create','User',17,17,'{\"email\": {\"to\": \"bpo_usi_mech_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_mech_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 116-36-26\", \"from\": null}, \"fullName\": {\"to\": \"Романов Сергей Викторович\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:45.320'),(17,1,'user.create','User',18,18,'{\"email\": {\"to\": \"bpo_usi_mech_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_mech_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 118-38-28\", \"from\": null}, \"fullName\": {\"to\": \"Тихонов Евгений Олегович\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:45.654'),(18,1,'user.create','User',19,19,'{\"email\": {\"to\": \"bpo_nur_mech_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_mech_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 122-42-32\", \"from\": null}, \"fullName\": {\"to\": \"Цветков Иван Сергеевич\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:45.972'),(19,1,'user.create','User',20,20,'{\"email\": {\"to\": \"bpo_nur_mech_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_mech_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 124-44-34\", \"from\": null}, \"fullName\": {\"to\": \"Шестаков Павел Ильич\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:46.294'),(20,1,'user.create','User',21,21,'{\"email\": {\"to\": \"bpo_ysh_mech_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_mech_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 128-48-38\", \"from\": null}, \"fullName\": {\"to\": \"Абрамов Роман Денисович\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:46.609'),(21,1,'user.create','User',22,22,'{\"email\": {\"to\": \"bpo_ysh_mech_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_mech_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 130-50-40\", \"from\": null}, \"fullName\": {\"to\": \"Власов Тимур Олегович\", \"from\": null}, \"position\": {\"to\": \"Механик\", \"from\": null}}','2026-11-13 08:32:46.934'),(22,1,'user.create','User',23,23,'{\"email\": {\"to\": \"bpo_nzv_master_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_master_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 105-25-15\", \"from\": null}, \"fullName\": {\"to\": \"Данилов Артём Олегович\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:47.258'),(23,1,'user.create','User',24,24,'{\"email\": {\"to\": \"bpo_nzv_master_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_master_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 107-27-17\", \"from\": null}, \"fullName\": {\"to\": \"Жуков Павел Дмитриевич\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:47.597'),(24,1,'user.create','User',25,25,'{\"email\": {\"to\": \"bpo_astr_master_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_master_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 111-31-21\", \"from\": null}, \"fullName\": {\"to\": \"Лебедев Арсений Евгеньевич\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:47.921'),(25,1,'user.create','User',26,26,'{\"email\": {\"to\": \"bpo_astr_master_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_master_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 113-33-23\", \"from\": null}, \"fullName\": {\"to\": \"Николаев Владислав Денисович\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:48.240'),(26,1,'user.create','User',27,27,'{\"email\": {\"to\": \"bpo_usi_master_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_master_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 117-37-27\", \"from\": null}, \"fullName\": {\"to\": \"Семёнов Алексей Борисович\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:48.543'),(27,1,'user.create','User',28,28,'{\"email\": {\"to\": \"bpo_usi_master_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_master_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 119-39-29\", \"from\": null}, \"fullName\": {\"to\": \"Ушаков Дмитрий Алексеевич\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:48.873'),(28,1,'user.create','User',29,29,'{\"email\": {\"to\": \"bpo_nur_master_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_master_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 123-43-33\", \"from\": null}, \"fullName\": {\"to\": \"Чернов Максим Андреевич\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:49.200'),(29,1,'user.create','User',30,30,'{\"email\": {\"to\": \"bpo_nur_master_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_master_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 125-45-35\", \"from\": null}, \"fullName\": {\"to\": \"Щербаков Никита Романович\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:49.519'),(30,1,'user.create','User',31,31,'{\"email\": {\"to\": \"bpo_ysh_master_1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_master_1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 129-49-39\", \"from\": null}, \"fullName\": {\"to\": \"Борисов Арсений Павлович\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:49.910'),(31,1,'user.create','User',32,32,'{\"email\": {\"to\": \"bpo_ysh_master_2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_master_2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 131-51-41\", \"from\": null}, \"fullName\": {\"to\": \"Голубев Аркадий Максимович\", \"from\": null}, \"position\": {\"to\": \"Мастер цеха\", \"from\": null}}','2026-11-13 08:32:50.250'),(32,1,'user.create','User',33,33,'{\"email\": {\"to\": \"bpo_nzv_tech1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_tech1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 132-52-42\", \"from\": null}, \"fullName\": {\"to\": \"Демидов Олег Сергеевич\", \"from\": null}, \"position\": {\"to\": \"Техник по бурению, категория 1\", \"from\": null}}','2026-11-13 08:32:50.628'),(33,1,'user.create','User',34,34,'{\"email\": {\"to\": \"bpo_nzv_eng1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_eng1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 133-53-43\", \"from\": null}, \"fullName\": {\"to\": \"Ершов Вадим Николаевич\", \"from\": null}, \"position\": {\"to\": \"Инженер по бурению, категория 1\", \"from\": null}}','2026-11-13 08:32:51.001'),(34,1,'user.create','User',35,35,'{\"email\": {\"to\": \"bpo_nzv_lead@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_lead\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 134-54-44\", \"from\": null}, \"fullName\": {\"to\": \"Жданов Игорь Алексеевич\", \"from\": null}, \"position\": {\"to\": \"Руководитель группы\", \"from\": null}}','2026-11-13 08:32:51.363'),(35,1,'user.create','User',36,36,'{\"email\": {\"to\": \"bpo_nzv_fit1@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nzv_fit1\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 135-55-45\", \"from\": null}, \"fullName\": {\"to\": \"Зуев Станислав Петрович\", \"from\": null}, \"position\": {\"to\": \"Слесарь, категория 1\", \"from\": null}}','2026-11-13 08:32:51.725'),(36,1,'user.create','User',37,37,'{\"email\": {\"to\": \"bpo_astr_tech2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_tech2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 136-56-46\", \"from\": null}, \"fullName\": {\"to\": \"Карпов Антон Викторович\", \"from\": null}, \"position\": {\"to\": \"Техник по бурению, категория 2\", \"from\": null}}','2026-11-13 08:32:52.051'),(37,1,'user.create','User',38,38,'{\"email\": {\"to\": \"bpo_astr_eng2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_eng2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 137-57-47\", \"from\": null}, \"fullName\": {\"to\": \"Лазарев Юрий Дмитриевич\", \"from\": null}, \"position\": {\"to\": \"Инженер по бурению, категория 2\", \"from\": null}}','2026-11-13 08:32:52.367'),(38,1,'user.create','User',39,39,'{\"email\": {\"to\": \"bpo_astr_sreng@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_sreng\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 138-58-48\", \"from\": null}, \"fullName\": {\"to\": \"Миронов Глеб Игоревич\", \"from\": null}, \"position\": {\"to\": \"Старший инженер по бурению\", \"from\": null}}','2026-11-13 08:32:52.697'),(39,1,'user.create','User',40,40,'{\"email\": {\"to\": \"bpo_astr_fit2@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_astr_fit2\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 139-59-49\", \"from\": null}, \"fullName\": {\"to\": \"Носов Руслан Олегович\", \"from\": null}, \"position\": {\"to\": \"Слесарь, категория 2\", \"from\": null}}','2026-11-13 08:32:53.027'),(40,1,'user.create','User',41,41,'{\"email\": {\"to\": \"bpo_usi_tech3@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_tech3\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 140-60-50\", \"from\": null}, \"fullName\": {\"to\": \"Осипов Валерий Павлович\", \"from\": null}, \"position\": {\"to\": \"Техник по бурению, категория 3\", \"from\": null}}','2026-11-13 08:32:53.402'),(41,1,'user.create','User',42,42,'{\"email\": {\"to\": \"bpo_usi_eng3@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_eng3\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 141-61-51\", \"from\": null}, \"fullName\": {\"to\": \"Поляков Степан Андреевич\", \"from\": null}, \"position\": {\"to\": \"Инженер по бурению, категория 3\", \"from\": null}}','2026-11-13 08:32:53.716'),(42,1,'user.create','User',43,43,'{\"email\": {\"to\": \"bpo_usi_eng0@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_eng0\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 142-62-52\", \"from\": null}, \"fullName\": {\"to\": \"Рубцов Константин Ильич\", \"from\": null}, \"position\": {\"to\": \"Инженер по бурению, без категории\", \"from\": null}}','2026-11-13 08:32:54.035'),(43,1,'user.create','User',44,44,'{\"email\": {\"to\": \"bpo_usi_fit3@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_usi_fit3\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 143-63-53\", \"from\": null}, \"fullName\": {\"to\": \"Савельев Денис Романович\", \"from\": null}, \"position\": {\"to\": \"Слесарь, категория 3\", \"from\": null}}','2026-11-13 08:32:54.368'),(44,1,'user.create','User',45,45,'{\"email\": {\"to\": \"bpo_nur_tech1b@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_tech1b\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 144-64-54\", \"from\": null}, \"fullName\": {\"to\": \"Трофимов Артём Евгеньевич\", \"from\": null}, \"position\": {\"to\": \"Техник по бурению, категория 1\", \"from\": null}}','2026-11-13 08:32:54.703'),(45,1,'user.create','User',46,46,'{\"email\": {\"to\": \"bpo_nur_eng1b@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_eng1b\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 145-65-55\", \"from\": null}, \"fullName\": {\"to\": \"Ульянов Пётр Максимович\", \"from\": null}, \"position\": {\"to\": \"Инженер по бурению, категория 1\", \"from\": null}}','2026-11-13 08:32:55.078'),(46,1,'user.create','User',47,47,'{\"email\": {\"to\": \"bpo_nur_leadb@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_leadb\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 146-66-56\", \"from\": null}, \"fullName\": {\"to\": \"Фёдоров Илья Сергеевич\", \"from\": null}, \"position\": {\"to\": \"Руководитель группы\", \"from\": null}}','2026-11-13 08:32:55.434'),(47,1,'user.create','User',48,48,'{\"email\": {\"to\": \"bpo_nur_fit1b@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_nur_fit1b\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 147-67-57\", \"from\": null}, \"fullName\": {\"to\": \"Хохлов Андрей Никитич\", \"from\": null}, \"position\": {\"to\": \"Слесарь, категория 1\", \"from\": null}}','2026-11-13 08:32:55.758'),(48,1,'user.create','User',49,49,'{\"email\": {\"to\": \"bpo_ysh_tech2b@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_tech2b\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 148-68-58\", \"from\": null}, \"fullName\": {\"to\": \"Цыганов Максим Олегович\", \"from\": null}, \"position\": {\"to\": \"Техник по бурению, категория 2\", \"from\": null}}','2026-11-13 08:32:56.074'),(49,1,'user.create','User',50,50,'{\"email\": {\"to\": \"bpo_ysh_eng0b@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_eng0b\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 149-69-59\", \"from\": null}, \"fullName\": {\"to\": \"Шubin Виктор Павлович\", \"from\": null}, \"position\": {\"to\": \"Инженер по бурению, без категории\", \"from\": null}}','2026-11-13 08:32:56.387'),(50,1,'user.create','User',51,51,'{\"email\": {\"to\": \"bpo_ysh_srengb@trs-demo.example\", \"from\": null}, \"login\": {\"to\": \"bpo_ysh_srengb\", \"from\": null}, \"phone\": {\"to\": \"+7 (900) 150-70-60\", \"from\": null}, \"fullName\": {\"to\": \"Яшин Алексей Дмитриевич\", \"from\": null}, \"position\": {\"to\": \"Старший инженер по бурению\", \"from\": null}}','2026-11-13 08:32:56.737'),(51,1,'organization.employee.assign','EmployeeAssignment',2,2,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": null, \"managerId\": null, \"positionId\": 11, \"supervisorEmployeeId\": null}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 11, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:57.285'),(52,1,'organization.employee.assign','EmployeeAssignment',3,3,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 1, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:57.505'),(53,1,'organization.employee.assign','EmployeeAssignment',4,4,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 2, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:57.740'),(54,1,'organization.employee.assign','EmployeeAssignment',5,5,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 3, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:57.972'),(55,1,'organization.employee.assign','EmployeeAssignment',6,6,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 4, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:58.240'),(56,1,'organization.employee.assign','EmployeeAssignment',7,7,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 5, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:58.512'),(57,1,'organization.employee.assign','EmployeeAssignment',8,8,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 17, \"supervisorEmployeeId\": 4}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:58.858'),(58,1,'organization.employee.assign','EmployeeAssignment',9,9,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 17, \"supervisorEmployeeId\": 5}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:59.181'),(59,1,'organization.employee.assign','EmployeeAssignment',10,10,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 17, \"supervisorEmployeeId\": 6}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:59.491'),(60,1,'organization.employee.assign','EmployeeAssignment',11,11,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 17, \"supervisorEmployeeId\": 7}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}}}','2026-11-13 08:32:59.825'),(61,1,'organization.employee.assign','EmployeeAssignment',12,12,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 17, \"supervisorEmployeeId\": 8}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:00.188'),(62,1,'organization.employee.assign','EmployeeAssignment',13,13,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:00.497'),(63,1,'organization.employee.assign','EmployeeAssignment',14,14,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:00.804'),(64,1,'organization.employee.assign','EmployeeAssignment',15,15,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:01.116'),(65,1,'organization.employee.assign','EmployeeAssignment',16,16,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:01.425'),(66,1,'organization.employee.assign','EmployeeAssignment',17,17,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:01.786'),(67,1,'organization.employee.assign','EmployeeAssignment',18,18,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:02.105'),(68,1,'organization.employee.assign','EmployeeAssignment',19,19,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:02.424'),(69,1,'organization.employee.assign','EmployeeAssignment',20,20,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:02.746'),(70,1,'organization.employee.assign','EmployeeAssignment',21,21,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:03.094'),(71,1,'organization.employee.assign','EmployeeAssignment',22,22,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 12, \"supervisorEmployeeId\": 3}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:03.401'),(72,1,'organization.employee.assign','EmployeeAssignment',23,23,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 13, \"supervisorEmployeeId\": 14}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:03.716'),(73,1,'organization.employee.assign','EmployeeAssignment',24,24,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 13, \"supervisorEmployeeId\": 15}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:04.082'),(74,1,'organization.employee.assign','EmployeeAssignment',25,25,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 13, \"supervisorEmployeeId\": 16}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:04.392'),(75,1,'organization.employee.assign','EmployeeAssignment',26,26,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 13, \"supervisorEmployeeId\": 17}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:04.749'),(76,1,'organization.employee.assign','EmployeeAssignment',27,27,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 13, \"supervisorEmployeeId\": 18}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:05.089'),(77,1,'organization.employee.assign','EmployeeAssignment',28,28,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 13, \"supervisorEmployeeId\": 19}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:05.425'),(78,1,'organization.employee.assign','EmployeeAssignment',29,29,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 13, \"supervisorEmployeeId\": 20}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:05.767'),(79,1,'organization.employee.assign','EmployeeAssignment',30,30,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 13, \"supervisorEmployeeId\": 21}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:06.099'),(80,1,'organization.employee.assign','EmployeeAssignment',31,31,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 13, \"supervisorEmployeeId\": 22}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:06.434'),(81,1,'organization.employee.assign','EmployeeAssignment',32,32,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 13, \"supervisorEmployeeId\": 23}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:06.761'),(82,1,'organization.employee.assign','EmployeeAssignment',33,33,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 18, \"supervisorEmployeeId\": 9}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 18, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:07.058'),(83,1,'organization.employee.assign','EmployeeAssignment',34,34,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 21, \"supervisorEmployeeId\": 9}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 21, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:07.380'),(84,1,'organization.employee.assign','EmployeeAssignment',35,35,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 9, \"supervisorEmployeeId\": 9}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 9, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:07.715'),(85,1,'organization.employee.assign','EmployeeAssignment',36,36,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 25, \"supervisorEmployeeId\": 24}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 25, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:08.024'),(86,1,'organization.employee.assign','EmployeeAssignment',37,37,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 19, \"supervisorEmployeeId\": 10}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 19, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:08.326'),(87,1,'organization.employee.assign','EmployeeAssignment',38,38,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 22, \"supervisorEmployeeId\": 10}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 22, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:08.662'),(88,1,'organization.employee.assign','EmployeeAssignment',39,39,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 10, \"supervisorEmployeeId\": 10}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 10, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:09.007'),(89,1,'organization.employee.assign','EmployeeAssignment',40,40,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 26, \"supervisorEmployeeId\": 26}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 26, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:09.309'),(90,1,'organization.employee.assign','EmployeeAssignment',41,41,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 20, \"supervisorEmployeeId\": 11}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 20, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:09.612'),(91,1,'organization.employee.assign','EmployeeAssignment',42,42,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 23, \"supervisorEmployeeId\": 11}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 23, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:09.920'),(92,1,'organization.employee.assign','EmployeeAssignment',43,43,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 24, \"supervisorEmployeeId\": 11}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 24, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:10.241'),(93,1,'organization.employee.assign','EmployeeAssignment',44,44,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 27, \"supervisorEmployeeId\": 29}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 27, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:10.538'),(94,1,'organization.employee.assign','EmployeeAssignment',45,45,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 18, \"supervisorEmployeeId\": 12}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 18, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:10.874'),(95,1,'organization.employee.assign','EmployeeAssignment',46,46,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 21, \"supervisorEmployeeId\": 12}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 21, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:11.166'),(96,1,'organization.employee.assign','EmployeeAssignment',47,47,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 9, \"supervisorEmployeeId\": 12}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 9, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:11.500'),(97,1,'organization.employee.assign','EmployeeAssignment',48,48,'{\"next\": {\"to\": {\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 25, \"supervisorEmployeeId\": 31}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 25, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:11.802'),(98,1,'organization.employee.assign','EmployeeAssignment',49,49,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 19, \"supervisorEmployeeId\": 13}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 19, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:12.100'),(99,1,'organization.employee.assign','EmployeeAssignment',50,50,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 24, \"supervisorEmployeeId\": 13}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 24, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:12.386'),(100,1,'organization.employee.assign','EmployeeAssignment',51,51,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 10, \"supervisorEmployeeId\": 13}, \"from\": null}, \"reason\": {\"to\": \"Демо-назначение TRS Core\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 10, \"supervisorEmployeeId\": null}}}','2026-11-13 08:33:12.671'),(101,1,'organization.customer.create','Customer',1,NULL,'{\"code\": {\"to\": \"DEMO_CUST_01\", \"from\": null}, \"name\": {\"to\": \"ООО «СеверНефтеСервис»\", \"from\": null}, \"address\": {\"to\": \"г. Нижневартовск, ул. Индустриальная, 12\", \"from\": null}, \"comments\": {\"to\": null, \"from\": null}}','2026-11-13 08:33:14.078'),(102,1,'organization.contract.create','Contract',1,NULL,NULL,'2026-11-13 08:33:14.181'),(103,1,'organization.addendum.create','ContractAddendum',1,NULL,NULL,'2026-11-13 08:33:14.271'),(104,1,'organization.contract.create','Contract',2,NULL,NULL,'2026-11-13 08:33:14.334'),(105,1,'organization.contract.create','Contract',3,NULL,NULL,'2026-11-13 08:33:14.398'),(106,1,'organization.customer.create','Customer',2,NULL,'{\"code\": {\"to\": \"DEMO_CUST_02\", \"from\": null}, \"name\": {\"to\": \"АО «ЮграБурСервис»\", \"from\": null}, \"address\": {\"to\": \"г. Нижневартовск, пр. Мира, 45\", \"from\": null}, \"comments\": {\"to\": null, \"from\": null}}','2026-11-13 08:33:14.438'),(107,1,'organization.contract.create','Contract',4,NULL,NULL,'2026-11-13 08:33:14.527'),(108,1,'organization.addendum.create','ContractAddendum',2,NULL,NULL,'2026-11-13 08:33:14.595'),(109,1,'organization.contract.create','Contract',5,NULL,NULL,'2026-11-13 08:33:14.655'),(110,1,'organization.contract.create','Contract',6,NULL,NULL,'2026-11-13 08:33:14.722'),(111,1,'organization.customer.create','Customer',3,NULL,'{\"code\": {\"to\": \"DEMO_CUST_03\", \"from\": null}, \"name\": {\"to\": \"ООО «КаспийДриллинг»\", \"from\": null}, \"address\": {\"to\": \"г. Астрахань, ул. Адмиралтейская, 8\", \"from\": null}, \"comments\": {\"to\": null, \"from\": null}}','2026-11-13 08:33:14.766'),(112,1,'organization.contract.create','Contract',7,NULL,NULL,'2026-11-13 08:33:14.858'),(113,1,'organization.addendum.create','ContractAddendum',3,NULL,NULL,'2026-11-13 08:33:14.930'),(114,1,'organization.contract.create','Contract',8,NULL,NULL,'2026-11-13 08:33:15.000'),(115,1,'organization.contract.create','Contract',9,NULL,NULL,'2026-11-13 08:33:15.078'),(116,1,'organization.customer.create','Customer',4,NULL,'{\"code\": {\"to\": \"DEMO_CUST_04\", \"from\": null}, \"name\": {\"to\": \"ООО «ПечораОйлТех»\", \"from\": null}, \"address\": {\"to\": \"г. Усинск, ул. Нефтяников, 3\", \"from\": null}, \"comments\": {\"to\": null, \"from\": null}}','2026-11-13 08:33:15.135'),(117,1,'organization.contract.create','Contract',10,NULL,NULL,'2026-11-13 08:33:15.256'),(118,1,'organization.addendum.create','ContractAddendum',4,NULL,NULL,'2026-11-13 08:33:15.333'),(119,1,'organization.contract.create','Contract',11,NULL,NULL,'2026-11-13 08:33:15.403'),(120,1,'organization.contract.create','Contract',12,NULL,NULL,'2026-11-13 08:33:15.469'),(121,1,'organization.customer.create','Customer',5,NULL,'{\"code\": {\"to\": \"DEMO_CUST_05\", \"from\": null}, \"name\": {\"to\": \"АО «ЯмалБурТех»\", \"from\": null}, \"address\": {\"to\": \"г. Новый Уренгой, ул. Таёжная, 17\", \"from\": null}, \"comments\": {\"to\": null, \"from\": null}}','2026-11-13 08:33:15.519'),(122,1,'organization.contract.create','Contract',13,NULL,NULL,'2026-11-13 08:33:15.610'),(123,1,'organization.addendum.create','ContractAddendum',5,NULL,NULL,'2026-11-13 08:33:15.677'),(124,1,'organization.contract.create','Contract',14,NULL,NULL,'2026-11-13 08:33:15.742'),(125,1,'organization.contract.create','Contract',15,NULL,NULL,'2026-11-13 08:33:15.810'),(126,1,'organization.customer.create','Customer',6,NULL,'{\"code\": {\"to\": \"DEMO_CUST_06\", \"from\": null}, \"name\": {\"to\": \"ООО «СахалинМаринСервис»\", \"from\": null}, \"address\": {\"to\": \"г. Южно-Сахалинск, ул. Ленина, 220\", \"from\": null}, \"comments\": {\"to\": null, \"from\": null}}','2026-11-13 08:33:15.855'),(127,1,'organization.contract.create','Contract',16,NULL,NULL,'2026-11-13 08:33:15.947'),(128,1,'organization.addendum.create','ContractAddendum',6,NULL,NULL,'2026-11-13 08:33:16.020'),(129,1,'organization.contract.create','Contract',17,NULL,NULL,'2026-11-13 08:33:16.088'),(130,1,'organization.contract.create','Contract',18,NULL,NULL,'2026-11-13 08:33:16.154'),(131,2,'credential.update','UserCredential',1,2,'{\"issueDate\": {\"to\": \"2023-12-13\", \"from\": null}, \"expiryDate\": {\"to\": \"2026-12-13\", \"from\": null}}','2026-11-13 08:33:16.241'),(132,1,'credential.update','UserCredential',1,2,'{\"number\": {\"to\": \"УД-2026-1000\", \"from\": null}}','2026-11-13 08:33:16.395'),(133,3,'credential.update','UserCredential',7,3,'{\"issueDate\": {\"to\": \"2025-12-30\", \"from\": null}, \"expiryDate\": {\"to\": \"2026-12-30\", \"from\": null}}','2026-11-13 08:33:16.497'),(134,1,'credential.update','UserCredential',7,3,'{\"number\": {\"to\": \"УД-2026-1001\", \"from\": null}}','2026-11-13 08:33:16.636'),(135,4,'credential.update','UserCredential',13,4,'{\"issueDate\": {\"to\": \"2024-01-16\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-01-16\", \"from\": null}}','2026-11-13 08:33:16.737'),(136,1,'credential.update','UserCredential',13,4,'{\"number\": {\"to\": \"УД-2026-1002\", \"from\": null}}','2026-11-13 08:33:16.893'),(137,5,'credential.update','UserCredential',19,5,'{\"issueDate\": {\"to\": \"2026-02-02\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-02-02\", \"from\": null}}','2026-11-13 08:33:16.999'),(138,1,'credential.update','UserCredential',19,5,'{\"number\": {\"to\": \"УД-2026-1003\", \"from\": null}}','2026-11-13 08:33:17.138'),(139,6,'credential.update','UserCredential',25,6,'{\"issueDate\": {\"to\": \"2026-02-19\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-02-19\", \"from\": null}}','2026-11-13 08:33:17.247'),(140,1,'credential.update','UserCredential',25,6,'{\"number\": {\"to\": \"УД-2026-1004\", \"from\": null}}','2026-11-13 08:33:17.365'),(141,7,'credential.update','UserCredential',26,7,'{\"issueDate\": {\"to\": \"2024-03-08\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-03-08\", \"from\": null}}','2026-11-13 08:33:17.453'),(142,1,'credential.update','UserCredential',26,7,'{\"number\": {\"to\": \"УД-2026-1005\", \"from\": null}}','2026-11-13 08:33:17.562'),(143,8,'credential.update','UserCredential',32,8,'{\"issueDate\": {\"to\": \"2026-03-25\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-03-25\", \"from\": null}}','2026-11-13 08:33:17.660'),(144,1,'credential.update','UserCredential',32,8,'{\"number\": {\"to\": \"УД-2026-1006\", \"from\": null}}','2026-11-13 08:33:17.776'),(145,9,'credential.update','UserCredential',38,9,'{\"issueDate\": {\"to\": \"2024-04-11\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-04-11\", \"from\": null}}','2026-11-13 08:33:17.863'),(146,1,'credential.update','UserCredential',38,9,'{\"number\": {\"to\": \"УД-2026-1007\", \"from\": null}}','2026-11-13 08:33:17.979'),(147,10,'credential.update','UserCredential',44,10,'{\"issueDate\": {\"to\": \"2026-04-28\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-04-28\", \"from\": null}}','2026-11-13 08:33:18.073'),(148,1,'credential.update','UserCredential',44,10,'{\"number\": {\"to\": \"УД-2026-1008\", \"from\": null}}','2026-11-13 08:33:18.187'),(149,11,'credential.update','UserCredential',50,11,'{\"issueDate\": {\"to\": \"2026-05-15\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-05-15\", \"from\": null}}','2026-11-13 08:33:18.274'),(150,1,'credential.update','UserCredential',50,11,'{\"number\": {\"to\": \"УД-2026-1009\", \"from\": null}}','2026-11-13 08:33:18.389'),(151,3,'mine.create','Mine',1,NULL,NULL,'2026-11-13 12:43:36.061'),(152,3,'mine.create','Mine',2,NULL,NULL,'2026-11-13 12:43:50.025'),(153,3,'organization.pad.create','WellPad',1,NULL,NULL,'2026-11-13 12:44:02.665'),(154,3,'organization.pad.create','WellPad',2,NULL,NULL,'2026-11-13 12:44:09.056'),(155,3,'organization.pad.create','WellPad',3,NULL,NULL,'2026-11-13 12:44:12.414'),(156,3,'organization.pad.create','WellPad',4,NULL,NULL,'2026-11-13 12:44:15.396'),(157,3,'organization.mine.coordinator','MineCoordinatorAssignment',1,8,'{\"reason\": {\"to\": null, \"from\": null}, \"coordinatorEmployeeId\": {\"to\": 9, \"from\": null}}','2026-11-13 12:44:38.257'),(158,3,'organization.mine.coordinator','MineCoordinatorAssignment',2,8,'{\"reason\": {\"to\": null, \"from\": null}, \"coordinatorEmployeeId\": {\"to\": 9, \"from\": null}}','2026-11-13 12:44:53.605'),(159,3,'organization.pad.create','WellPad',5,NULL,NULL,'2026-11-13 12:49:22.614'),(160,3,'organization.pad.create','WellPad',6,NULL,NULL,'2026-11-13 12:49:29.565'),(161,3,'organization.pad.update','WellPad',4,NULL,'{\"isActive\": {\"to\": false, \"from\": true}}','2026-11-13 12:50:11.913'),(162,3,'organization.customer.object.create','CustomerObject',1,NULL,NULL,'2026-11-13 12:53:59.259'),(163,34,'credential.update','UserCredential',161,34,'{\"issueDate\": {\"to\": \"2026-11-04\", \"from\": null}, \"expiryDate\": {\"to\": \"2029-11-04\", \"from\": null}}','2026-11-13 18:12:28.983'),(164,34,'credential.update','UserCredential',162,34,'{\"issueDate\": {\"to\": \"2026-11-10\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-11-10\", \"from\": null}}','2026-11-13 18:12:35.903'),(165,34,'credential.update','UserCredential',163,34,'{\"issueDate\": {\"to\": \"2026-11-05\", \"from\": null}, \"expiryDate\": {\"to\": \"2029-11-05\", \"from\": null}}','2026-11-13 18:12:56.246'),(166,34,'credential.update','UserCredential',164,34,'{\"issueDate\": {\"to\": \"2022-07-07\", \"from\": null}, \"expiryDate\": {\"to\": \"2023-07-07\", \"from\": null}}','2026-11-13 18:13:06.751'),(167,34,'credential.update','UserCredential',165,34,'{\"issueDate\": {\"to\": \"2026-11-04\", \"from\": null}, \"expiryDate\": {\"to\": \"2027-11-04\", \"from\": null}}','2026-11-13 18:13:13.598'),(168,1,'message.send','Message',1,34,'{\"subject\": {\"to\": \"Оповещение: истекает или истёк срок действия удостоверения\", \"from\": null}, \"recipient\": {\"to\": \"Ершов Вадим Николаевич\", \"from\": null}}','2026-11-13 18:17:39.872'),(169,3,'organization.employee.transfer','EmployeeAssignment',53,3,'{\"next\": {\"to\": {\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 15, \"supervisorEmployeeId\": null}, \"from\": null}, \"reason\": {\"to\": \"fglffksg;lsfkg;lskfd\", \"from\": null}, \"previous\": {\"to\": null, \"from\": {\"track\": \"TRS\", \"baseId\": 1, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}}}','2026-11-21 18:26:42.920');
/*!40000 ALTER TABLE `AuditLog` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Base`
--

DROP TABLE IF EXISTS `Base`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Base` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Base_name_key` (`name`),
  UNIQUE KEY `Base_code_key` (`code`),
  KEY `Base_isActive_name_idx` (`isActive`,`name`),
  KEY `Base_createdById_fkey` (`createdById`),
  CONSTRAINT `Base_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Base`
--

LOCK TABLES `Base` WRITE;
/*!40000 ALTER TABLE `Base` DISABLE KEYS */;
INSERT INTO `Base` VALUES (1,'Нижневартовск','NZV_BPO',1,NULL,'2026-11-13 11:12:37.397','2026-11-13 08:32:30.980'),(2,'Астрахань','ASTR_BPO',1,NULL,'2026-11-13 11:12:37.397','2026-11-13 08:32:30.985'),(3,'Усинск','USI_BPO',1,NULL,'2026-11-13 08:12:45.725','2026-11-13 08:32:30.991'),(4,'Новый Уренгой','NUR_BPO',1,NULL,'2026-11-13 08:12:45.731','2026-11-13 08:32:30.993'),(5,'Южно-Сахалинск','YSH_BPO',1,NULL,'2026-11-13 08:12:45.733','2026-11-13 08:32:30.999');
/*!40000 ALTER TABLE `Base` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Contract`
--

DROP TABLE IF EXISTS `Contract`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Contract` (
  `id` int NOT NULL AUTO_INCREMENT,
  `customerId` int NOT NULL,
  `baseId` int NOT NULL,
  `statusId` int NOT NULL,
  `number` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `startsAt` date NOT NULL,
  `endsAt` date NOT NULL,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Contract_baseId_number_key` (`baseId`,`number`),
  KEY `Contract_customerId_statusId_idx` (`customerId`,`statusId`),
  KEY `Contract_baseId_startsAt_endsAt_idx` (`baseId`,`startsAt`,`endsAt`),
  KEY `Contract_statusId_startsAt_endsAt_idx` (`statusId`,`startsAt`,`endsAt`),
  KEY `Contract_createdById_fkey` (`createdById`),
  CONSTRAINT `Contract_baseId_fkey` FOREIGN KEY (`baseId`) REFERENCES `Base` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `Contract_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `Contract_customerId_fkey` FOREIGN KEY (`customerId`) REFERENCES `Customer` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `Contract_statusId_fkey` FOREIGN KEY (`statusId`) REFERENCES `ContractStatus` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Contract`
--

LOCK TABLES `Contract` WRITE;
/*!40000 ALTER TABLE `Contract` DISABLE KEYS */;
INSERT INTO `Contract` VALUES (1,1,1,2,'DEMO_CUST_01-C01','2026-01-01','2027-12-31',1,'2026-11-13 08:33:14.160','2026-11-13 08:33:14.160'),(2,1,1,2,'DEMO_CUST_01-C02','2026-01-01','2027-12-31',1,'2026-11-13 08:33:14.319','2026-11-13 08:33:14.319'),(3,1,1,2,'DEMO_CUST_01-C03','2026-01-01','2027-12-31',1,'2026-11-13 08:33:14.381','2026-11-13 08:33:14.381'),(4,2,1,2,'DEMO_CUST_02-C01','2026-01-01','2027-12-31',1,'2026-11-13 08:33:14.514','2026-11-13 08:33:14.514'),(5,2,1,2,'DEMO_CUST_02-C02','2026-01-01','2027-12-31',1,'2026-11-13 08:33:14.639','2026-11-13 08:33:14.639'),(6,2,1,2,'DEMO_CUST_02-C03','2026-01-01','2027-12-31',1,'2026-11-13 08:33:14.708','2026-11-13 08:33:14.708'),(7,3,2,2,'DEMO_CUST_03-C01','2026-01-01','2027-12-31',1,'2026-11-13 08:33:14.841','2026-11-13 08:33:14.841'),(8,3,2,2,'DEMO_CUST_03-C02','2026-01-01','2027-12-31',1,'2026-11-13 08:33:14.982','2026-11-13 08:33:14.982'),(9,3,2,2,'DEMO_CUST_03-C03','2026-01-01','2027-12-31',1,'2026-11-13 08:33:15.059','2026-11-13 08:33:15.059'),(10,4,3,2,'DEMO_CUST_04-C01','2026-01-01','2027-12-31',1,'2026-11-13 08:33:15.237','2026-11-13 08:33:15.237'),(11,4,3,2,'DEMO_CUST_04-C02','2026-01-01','2027-12-31',1,'2026-11-13 08:33:15.385','2026-11-13 08:33:15.385'),(12,4,3,2,'DEMO_CUST_04-C03','2026-01-01','2027-12-31',1,'2026-11-13 08:33:15.453','2026-11-13 08:33:15.453'),(13,5,4,2,'DEMO_CUST_05-C01','2026-01-01','2027-12-31',1,'2026-11-13 08:33:15.592','2026-11-13 08:33:15.592'),(14,5,4,2,'DEMO_CUST_05-C02','2026-01-01','2027-12-31',1,'2026-11-13 08:33:15.727','2026-11-13 08:33:15.727'),(15,5,4,2,'DEMO_CUST_05-C03','2026-01-01','2027-12-31',1,'2026-11-13 08:33:15.794','2026-11-13 08:33:15.794'),(16,6,5,2,'DEMO_CUST_06-C01','2026-01-01','2027-12-31',1,'2026-11-13 08:33:15.931','2026-11-13 08:33:15.931'),(17,6,5,2,'DEMO_CUST_06-C02','2026-01-01','2027-12-31',1,'2026-11-13 08:33:16.069','2026-11-13 08:33:16.069'),(18,6,5,2,'DEMO_CUST_06-C03','2026-01-01','2027-12-31',1,'2026-11-13 08:33:16.138','2026-11-13 08:33:16.138');
/*!40000 ALTER TABLE `Contract` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ContractAddendum`
--

DROP TABLE IF EXISTS `ContractAddendum`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ContractAddendum` (
  `id` int NOT NULL AUTO_INCREMENT,
  `contractId` int NOT NULL,
  `statusId` int NOT NULL,
  `number` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `startsAt` date NOT NULL,
  `endsAt` date NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ContractAddendum_contractId_number_key` (`contractId`,`number`),
  KEY `ContractAddendum_contractId_startsAt_endsAt_idx` (`contractId`,`startsAt`,`endsAt`),
  KEY `ContractAddendum_statusId_startsAt_endsAt_idx` (`statusId`,`startsAt`,`endsAt`),
  KEY `ContractAddendum_createdById_fkey` (`createdById`),
  CONSTRAINT `ContractAddendum_contractId_fkey` FOREIGN KEY (`contractId`) REFERENCES `Contract` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ContractAddendum_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `ContractAddendum_statusId_fkey` FOREIGN KEY (`statusId`) REFERENCES `AddendumStatus` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ContractAddendum`
--

LOCK TABLES `ContractAddendum` WRITE;
/*!40000 ALTER TABLE `ContractAddendum` DISABLE KEYS */;
INSERT INTO `ContractAddendum` VALUES (1,1,2,'DEMO_CUST_01-C01-A01','2026-02-01','2027-06-30','Дополнительное соглашение к договору DEMO_CUST_01-C01 для ООО «СеверНефтеСервис»',1,'2026-11-13 08:33:14.237','2026-11-13 08:33:14.237'),(2,4,2,'DEMO_CUST_02-C01-A01','2026-02-01','2027-06-30','Дополнительное соглашение к договору DEMO_CUST_02-C01 для АО «ЮграБурСервис»',1,'2026-11-13 08:33:14.578','2026-11-13 08:33:14.578'),(3,7,2,'DEMO_CUST_03-C01-A01','2026-02-01','2027-06-30','Дополнительное соглашение к договору DEMO_CUST_03-C01 для ООО «КаспийДриллинг»',1,'2026-11-13 08:33:14.915','2026-11-13 08:33:14.915'),(4,10,2,'DEMO_CUST_04-C01-A01','2026-02-01','2027-06-30','Дополнительное соглашение к договору DEMO_CUST_04-C01 для ООО «ПечораОйлТех»',1,'2026-11-13 08:33:15.317','2026-11-13 08:33:15.317'),(5,13,2,'DEMO_CUST_05-C01-A01','2026-02-01','2027-06-30','Дополнительное соглашение к договору DEMO_CUST_05-C01 для АО «ЯмалБурТех»',1,'2026-11-13 08:33:15.660','2026-11-13 08:33:15.660'),(6,16,2,'DEMO_CUST_06-C01-A01','2026-02-01','2027-06-30','Дополнительное соглашение к договору DEMO_CUST_06-C01 для ООО «СахалинМаринСервис»',1,'2026-11-13 08:33:16.005','2026-11-13 08:33:16.005');
/*!40000 ALTER TABLE `ContractAddendum` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ContractDocument`
--

DROP TABLE IF EXISTS `ContractDocument`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ContractDocument` (
  `id` int NOT NULL AUTO_INCREMENT,
  `contractId` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `storedFile` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mime` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `ContractDocument_storedFile_key` (`storedFile`),
  KEY `ContractDocument_contractId_createdAt_idx` (`contractId`,`createdAt`),
  KEY `ContractDocument_createdById_fkey` (`createdById`),
  CONSTRAINT `ContractDocument_contractId_fkey` FOREIGN KEY (`contractId`) REFERENCES `Contract` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ContractDocument_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ContractDocument`
--

LOCK TABLES `ContractDocument` WRITE;
/*!40000 ALTER TABLE `ContractDocument` DISABLE KEYS */;
/*!40000 ALTER TABLE `ContractDocument` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ContractStatus`
--

DROP TABLE IF EXISTS `ContractStatus`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ContractStatus` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `allowsWork` tinyint(1) NOT NULL DEFAULT '0',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `sortOrder` int NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ContractStatus_code_key` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ContractStatus`
--

LOCK TABLES `ContractStatus` WRITE;
/*!40000 ALTER TABLE `ContractStatus` DISABLE KEYS */;
INSERT INTO `ContractStatus` VALUES (1,'DRAFT','Черновик',0,1,1,'2026-11-13 11:12:37.376','2026-11-13 11:12:37.376'),(2,'ACTIVE','Действует',1,1,2,'2026-11-13 11:12:37.376','2026-11-13 11:12:37.376'),(3,'CLOSED','Закрыт',0,1,3,'2026-11-13 11:12:37.376','2026-11-13 11:12:37.376'),(4,'ARCHIVED','В архиве',0,1,4,'2026-11-13 08:12:45.672','2026-11-13 08:12:45.672');
/*!40000 ALTER TABLE `ContractStatus` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ContractWorkPermission`
--

DROP TABLE IF EXISTS `ContractWorkPermission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ContractWorkPermission` (
  `id` int NOT NULL AUTO_INCREMENT,
  `contractId` int NOT NULL,
  `workTypeId` int NOT NULL,
  `isAllowed` tinyint(1) NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ContractWorkPermission_contractId_workTypeId_key` (`contractId`,`workTypeId`),
  KEY `ContractWorkPermission_workTypeId_isAllowed_idx` (`workTypeId`,`isAllowed`),
  CONSTRAINT `ContractWorkPermission_contractId_fkey` FOREIGN KEY (`contractId`) REFERENCES `Contract` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ContractWorkPermission_workTypeId_fkey` FOREIGN KEY (`workTypeId`) REFERENCES `WorkType` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ContractWorkPermission`
--

LOCK TABLES `ContractWorkPermission` WRITE;
/*!40000 ALTER TABLE `ContractWorkPermission` DISABLE KEYS */;
/*!40000 ALTER TABLE `ContractWorkPermission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Credential`
--

DROP TABLE IF EXISTS `Credential`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Credential` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `validityMonths` int NOT NULL,
  `sortOrder` int NOT NULL DEFAULT '0',
  `isArchived` tinyint(1) NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Credential`
--

LOCK TABLES `Credential` WRITE;
/*!40000 ALTER TABLE `Credential` DISABLE KEYS */;
INSERT INTO `Credential` VALUES (1,'Удостоверение по охране труда',36,1,0,'2026-11-13 08:32:31.439','2026-11-13 08:32:31.439'),(2,'Удостоверение по электробезопасности',12,2,0,'2026-11-13 08:32:31.469','2026-11-13 08:32:31.469'),(3,'Удостоверение по пожарной безопасности',36,3,0,'2026-11-13 08:32:31.495','2026-11-13 08:32:31.495'),(4,'Медицинское заключение',12,4,0,'2026-11-13 08:32:31.522','2026-11-13 08:32:31.522'),(5,'Допуск к работам на высоте',12,5,0,'2026-11-13 08:32:31.553','2026-11-13 08:32:31.553');
/*!40000 ALTER TABLE `Credential` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Customer`
--

DROP TABLE IF EXISTS `Customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Customer` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `address` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `comments` text COLLATE utf8mb4_unicode_ci,
  `baseId` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Customer_code_key` (`code`),
  KEY `Customer_name_isActive_idx` (`name`,`isActive`),
  KEY `Customer_baseId_isActive_idx` (`baseId`,`isActive`),
  CONSTRAINT `Customer_baseId_fkey` FOREIGN KEY (`baseId`) REFERENCES `Base` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Customer`
--

LOCK TABLES `Customer` WRITE;
/*!40000 ALTER TABLE `Customer` DISABLE KEYS */;
INSERT INTO `Customer` VALUES (1,'ООО «СеверНефтеСервис»','DEMO_CUST_01',1,'2026-11-13 08:33:14.066','2026-11-13 08:33:14.106','г. Нижневартовск, ул. Индустриальная, 12',NULL,1),(2,'АО «ЮграБурСервис»','DEMO_CUST_02',1,'2026-11-13 08:33:14.429','2026-11-13 08:33:14.464','г. Нижневартовск, пр. Мира, 45',NULL,1),(3,'ООО «КаспийДриллинг»','DEMO_CUST_03',1,'2026-11-13 08:33:14.755','2026-11-13 08:33:14.793','г. Астрахань, ул. Адмиралтейская, 8',NULL,2),(4,'ООО «ПечораОйлТех»','DEMO_CUST_04',1,'2026-11-13 08:33:15.123','2026-11-13 08:33:15.171','г. Усинск, ул. Нефтяников, 3',NULL,3),(5,'АО «ЯмалБурТех»','DEMO_CUST_05',1,'2026-11-13 08:33:15.508','2026-11-13 08:33:15.542','г. Новый Уренгой, ул. Таёжная, 17',NULL,4),(6,'ООО «СахалинМаринСервис»','DEMO_CUST_06',1,'2026-11-13 08:33:15.844','2026-11-13 08:33:15.883','г. Южно-Сахалинск, ул. Ленина, 220',NULL,5);
/*!40000 ALTER TABLE `Customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CustomerObject`
--

DROP TABLE IF EXISTS `CustomerObject`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CustomerObject` (
  `id` int NOT NULL AUTO_INCREMENT,
  `customerId` int NOT NULL,
  `baseId` int NOT NULL,
  `contractId` int DEFAULT NULL,
  `name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `relationship` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `comments` text COLLATE utf8mb4_unicode_ci,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVE',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `CustomerObject_customerId_baseId_name_key` (`customerId`,`baseId`,`name`),
  KEY `CustomerObject_baseId_status_isActive_idx` (`baseId`,`status`,`isActive`),
  KEY `CustomerObject_contractId_idx` (`contractId`),
  CONSTRAINT `CustomerObject_baseId_fkey` FOREIGN KEY (`baseId`) REFERENCES `Base` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `CustomerObject_contractId_fkey` FOREIGN KEY (`contractId`) REFERENCES `Contract` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `CustomerObject_customerId_fkey` FOREIGN KEY (`customerId`) REFERENCES `Customer` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CustomerObject`
--

LOCK TABLES `CustomerObject` WRITE;
/*!40000 ALTER TABLE `CustomerObject` DISABLE KEYS */;
INSERT INTO `CustomerObject` VALUES (1,2,1,4,'Арктигаз','месторождение',NULL,'ACTIVE',1,'2026-11-13 12:53:59.245','2026-11-13 12:53:59.245');
/*!40000 ALTER TABLE `CustomerObject` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CustomerObjectCoordinatorAssignment`
--

DROP TABLE IF EXISTS `CustomerObjectCoordinatorAssignment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CustomerObjectCoordinatorAssignment` (
  `id` int NOT NULL AUTO_INCREMENT,
  `customerObjectId` int NOT NULL,
  `coordinatorId` int NOT NULL,
  `startsAt` date NOT NULL,
  `endsAt` date DEFAULT NULL,
  `comment` text COLLATE utf8mb4_unicode_ci,
  `operationId` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `currentCustomerObjectId` int DEFAULT NULL,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `cust_obj_coord_cur_obj_uq` (`currentCustomerObjectId`),
  KEY `cust_obj_coord_obj_dates_idx` (`customerObjectId`,`startsAt`,`endsAt`),
  KEY `cust_obj_coord_emp_dates_idx` (`coordinatorId`,`startsAt`,`endsAt`),
  KEY `cust_obj_coord_op_idx` (`operationId`),
  KEY `cust_obj_coord_user_fk` (`createdById`),
  CONSTRAINT `cust_obj_coord_emp_fk` FOREIGN KEY (`coordinatorId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `cust_obj_coord_obj_fk` FOREIGN KEY (`customerObjectId`) REFERENCES `CustomerObject` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `cust_obj_coord_user_fk` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CustomerObjectCoordinatorAssignment`
--

LOCK TABLES `CustomerObjectCoordinatorAssignment` WRITE;
/*!40000 ALTER TABLE `CustomerObjectCoordinatorAssignment` DISABLE KEYS */;
/*!40000 ALTER TABLE `CustomerObjectCoordinatorAssignment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CustomerRepresentative`
--

DROP TABLE IF EXISTS `CustomerRepresentative`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CustomerRepresentative` (
  `id` int NOT NULL AUTO_INCREMENT,
  `customerId` int NOT NULL,
  `fullName` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `relationship` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `comments` text COLLATE utf8mb4_unicode_ci,
  `dedupKey` varchar(400) COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `CustomerRepresentative_customerId_dedupKey_key` (`customerId`,`dedupKey`),
  KEY `CustomerRepresentative_customerId_fullName_idx` (`customerId`,`fullName`),
  CONSTRAINT `CustomerRepresentative_customerId_fkey` FOREIGN KEY (`customerId`) REFERENCES `Customer` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CustomerRepresentative`
--

LOCK TABLES `CustomerRepresentative` WRITE;
/*!40000 ALTER TABLE `CustomerRepresentative` DISABLE KEYS */;
/*!40000 ALTER TABLE `CustomerRepresentative` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CustomerSiteWork`
--

DROP TABLE IF EXISTS `CustomerSiteWork`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CustomerSiteWork` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `customerId` int NOT NULL,
  `mineId` int NOT NULL,
  `clusterNumber` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `wellId` int NOT NULL,
  `startsAt` date NOT NULL,
  `expectedEndAt` date NOT NULL,
  `supervisorEmployeeId` int NOT NULL,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `CustomerSiteWork_mineId_startsAt_expectedEndAt_idx` (`mineId`,`startsAt`,`expectedEndAt`),
  KEY `CustomerSiteWork_wellId_startsAt_expectedEndAt_idx` (`wellId`,`startsAt`,`expectedEndAt`),
  KEY `CustomerSiteWork_supervisorEmployeeId_startsAt_expectedEndAt_idx` (`supervisorEmployeeId`,`startsAt`,`expectedEndAt`),
  KEY `CustomerSiteWork_customerId_idx` (`customerId`),
  KEY `CustomerSiteWork_createdById_fkey` (`createdById`),
  CONSTRAINT `CustomerSiteWork_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `CustomerSiteWork_customerId_fkey` FOREIGN KEY (`customerId`) REFERENCES `Customer` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `CustomerSiteWork_mineId_fkey` FOREIGN KEY (`mineId`) REFERENCES `Mine` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `CustomerSiteWork_supervisorEmployeeId_fkey` FOREIGN KEY (`supervisorEmployeeId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `CustomerSiteWork_wellId_fkey` FOREIGN KEY (`wellId`) REFERENCES `Well` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CustomerSiteWork`
--

LOCK TABLES `CustomerSiteWork` WRITE;
/*!40000 ALTER TABLE `CustomerSiteWork` DISABLE KEYS */;
/*!40000 ALTER TABLE `CustomerSiteWork` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Employee`
--

DROP TABLE IF EXISTS `Employee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Employee` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `employeeNumber` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Employee_userId_key` (`userId`),
  UNIQUE KEY `Employee_employeeNumber_key` (`employeeNumber`),
  KEY `Employee_userId_idx` (`userId`),
  CONSTRAINT `Employee_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Employee`
--

LOCK TABLES `Employee` WRITE;
/*!40000 ALTER TABLE `Employee` DISABLE KEYS */;
INSERT INTO `Employee` VALUES (2,1,NULL,'2026-11-13 08:32:31.279','2026-11-13 08:32:31.279'),(3,2,NULL,'2026-11-13 08:32:40.054','2026-11-13 08:32:40.054'),(4,3,NULL,'2026-11-13 08:32:40.490','2026-11-13 08:32:40.490'),(5,4,NULL,'2026-11-13 08:32:40.835','2026-11-13 08:32:40.835'),(6,5,NULL,'2026-11-13 08:32:41.190','2026-11-13 08:32:41.190'),(7,6,NULL,'2026-11-13 08:32:41.522','2026-11-13 08:32:41.522'),(8,7,NULL,'2026-11-13 08:32:41.847','2026-11-13 08:32:41.847'),(9,8,NULL,'2026-11-13 08:32:42.182','2026-11-13 08:32:42.182'),(10,9,NULL,'2026-11-13 08:32:42.522','2026-11-13 08:32:42.522'),(11,10,NULL,'2026-11-13 08:32:42.871','2026-11-13 08:32:42.871'),(12,11,NULL,'2026-11-13 08:32:43.203','2026-11-13 08:32:43.203'),(13,12,NULL,'2026-11-13 08:32:43.560','2026-11-13 08:32:43.560'),(14,13,NULL,'2026-11-13 08:32:43.892','2026-11-13 08:32:43.892'),(15,14,NULL,'2026-11-13 08:32:44.220','2026-11-13 08:32:44.220'),(16,15,NULL,'2026-11-13 08:32:44.556','2026-11-13 08:32:44.556'),(17,16,NULL,'2026-11-13 08:32:44.908','2026-11-13 08:32:44.908'),(18,17,NULL,'2026-11-13 08:32:45.239','2026-11-13 08:32:45.239'),(19,18,NULL,'2026-11-13 08:32:45.574','2026-11-13 08:32:45.574'),(20,19,NULL,'2026-11-13 08:32:45.894','2026-11-13 08:32:45.894'),(21,20,NULL,'2026-11-13 08:32:46.214','2026-11-13 08:32:46.214'),(22,21,NULL,'2026-11-13 08:32:46.528','2026-11-13 08:32:46.528'),(23,22,NULL,'2026-11-13 08:32:46.850','2026-11-13 08:32:46.850'),(24,23,NULL,'2026-11-13 08:32:47.174','2026-11-13 08:32:47.174'),(25,24,NULL,'2026-11-13 08:32:47.520','2026-11-13 08:32:47.520'),(26,25,NULL,'2026-11-13 08:32:47.840','2026-11-13 08:32:47.840'),(27,26,NULL,'2026-11-13 08:32:48.159','2026-11-13 08:32:48.159'),(28,27,NULL,'2026-11-13 08:32:48.464','2026-11-13 08:32:48.464'),(29,28,NULL,'2026-11-13 08:32:48.795','2026-11-13 08:32:48.795'),(30,29,NULL,'2026-11-13 08:32:49.120','2026-11-13 08:32:49.120'),(31,30,NULL,'2026-11-13 08:32:49.438','2026-11-13 08:32:49.438'),(32,31,NULL,'2026-11-13 08:32:49.821','2026-11-13 08:32:49.821'),(33,32,NULL,'2026-11-13 08:32:50.162','2026-11-13 08:32:50.162'),(34,33,NULL,'2026-11-13 08:32:50.545','2026-11-13 08:32:50.545'),(35,34,NULL,'2026-11-13 08:32:50.921','2026-11-13 08:32:50.921'),(36,35,NULL,'2026-11-13 08:32:51.273','2026-11-13 08:32:51.273'),(37,36,NULL,'2026-11-13 08:32:51.620','2026-11-13 08:32:51.620'),(38,37,NULL,'2026-11-13 08:32:51.966','2026-11-13 08:32:51.966'),(39,38,NULL,'2026-11-13 08:32:52.288','2026-11-13 08:32:52.288'),(40,39,NULL,'2026-11-13 08:32:52.618','2026-11-13 08:32:52.618'),(41,40,NULL,'2026-11-13 08:32:52.942','2026-11-13 08:32:52.942'),(42,41,NULL,'2026-11-13 08:32:53.320','2026-11-13 08:32:53.320'),(43,42,NULL,'2026-11-13 08:32:53.640','2026-11-13 08:32:53.640'),(44,43,NULL,'2026-11-13 08:32:53.955','2026-11-13 08:32:53.955'),(45,44,NULL,'2026-11-13 08:32:54.280','2026-11-13 08:32:54.280'),(46,45,NULL,'2026-11-13 08:32:54.619','2026-11-13 08:32:54.619'),(47,46,NULL,'2026-11-13 08:32:54.998','2026-11-13 08:32:54.998'),(48,47,NULL,'2026-11-13 08:32:55.354','2026-11-13 08:32:55.354'),(49,48,NULL,'2026-11-13 08:32:55.678','2026-11-13 08:32:55.678'),(50,49,NULL,'2026-11-13 08:32:55.993','2026-11-13 08:32:55.993'),(51,50,NULL,'2026-11-13 08:32:56.309','2026-11-13 08:32:56.309'),(52,51,NULL,'2026-11-13 08:32:56.657','2026-11-13 08:32:56.657');
/*!40000 ALTER TABLE `Employee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeeAssignment`
--

DROP TABLE IF EXISTS `EmployeeAssignment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeeAssignment` (
  `id` int NOT NULL AUTO_INCREMENT,
  `employeeId` int NOT NULL,
  `positionId` int DEFAULT NULL,
  `baseId` int DEFAULT NULL,
  `supervisorEmployeeId` int DEFAULT NULL,
  `statusId` int NOT NULL,
  `track` enum('TRS','R_AND_M','UNASSIGNED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UNASSIGNED',
  `startsAt` date NOT NULL,
  `endsAt` date DEFAULT NULL,
  `activeEmployeeId` int DEFAULT NULL,
  `reason` text COLLATE utf8mb4_unicode_ci,
  `operationId` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `managerId` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `EmployeeAssignment_activeEmployeeId_key` (`activeEmployeeId`),
  KEY `EmployeeAssignment_employeeId_startsAt_endsAt_idx` (`employeeId`,`startsAt`,`endsAt`),
  KEY `EmployeeAssignment_baseId_track_startsAt_endsAt_idx` (`baseId`,`track`,`startsAt`,`endsAt`),
  KEY `EmployeeAssignment_supervisorEmployeeId_startsAt_endsAt_idx` (`supervisorEmployeeId`,`startsAt`,`endsAt`),
  KEY `EmployeeAssignment_positionId_idx` (`positionId`),
  KEY `EmployeeAssignment_statusId_idx` (`statusId`),
  KEY `EmployeeAssignment_operationId_idx` (`operationId`),
  KEY `EmployeeAssignment_createdById_fkey` (`createdById`),
  KEY `EmployeeAssignment_managerId_startsAt_endsAt_idx` (`managerId`,`startsAt`,`endsAt`),
  CONSTRAINT `EmployeeAssignment_baseId_fkey` FOREIGN KEY (`baseId`) REFERENCES `Base` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `EmployeeAssignment_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `EmployeeAssignment_employeeId_fkey` FOREIGN KEY (`employeeId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `EmployeeAssignment_managerId_fkey` FOREIGN KEY (`managerId`) REFERENCES `Employee` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `EmployeeAssignment_positionId_fkey` FOREIGN KEY (`positionId`) REFERENCES `Position` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `EmployeeAssignment_statusId_fkey` FOREIGN KEY (`statusId`) REFERENCES `AssignmentStatus` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `EmployeeAssignment_supervisorEmployeeId_fkey` FOREIGN KEY (`supervisorEmployeeId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `EmployeeAssignment_dates_check` CHECK (((`endsAt` is null) or (`endsAt` >= `startsAt`)))
) ENGINE=InnoDB AUTO_INCREMENT=54 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeeAssignment`
--

LOCK TABLES `EmployeeAssignment` WRITE;
/*!40000 ALTER TABLE `EmployeeAssignment` DISABLE KEYS */;
INSERT INTO `EmployeeAssignment` VALUES (1,2,16,NULL,NULL,1,'UNASSIGNED','2026-11-13',NULL,2,'Создано вместе с учётной записью; оргструктура требует назначения','617227c8-b523-43a2-97fb-cb4cba19adc2',NULL,'2026-11-13 08:32:31.356',NULL),(2,3,11,NULL,NULL,1,'R_AND_M','2026-11-13',NULL,3,'Демо-назначение TRS Core','477b4f12-c24c-4640-ade5-1fb4a19846ae',1,'2026-11-13 08:32:40.089',NULL),(3,4,15,1,NULL,3,'TRS','2026-11-13','2026-11-18',NULL,'Демо-назначение TRS Core','1f03f74a-126a-47f2-a144-0320bbf6e73b',1,'2026-11-13 08:32:40.515',NULL),(4,5,15,2,NULL,1,'TRS','2026-11-13',NULL,5,'Демо-назначение TRS Core','256c9a27-ea05-48a4-b6f1-8fe24f7b5ee6',1,'2026-11-13 08:32:40.859',NULL),(5,6,15,3,NULL,1,'TRS','2026-11-13',NULL,6,'Демо-назначение TRS Core','e4b60ef9-ae35-4bc0-9ea2-186d641b0704',1,'2026-11-13 08:32:41.214',NULL),(6,7,15,4,NULL,1,'TRS','2026-11-13',NULL,7,'Демо-назначение TRS Core','ab501076-1e66-40a5-8151-d716e64f979d',1,'2026-11-13 08:32:41.541',NULL),(7,8,15,5,NULL,1,'TRS','2026-11-13',NULL,8,'Демо-назначение TRS Core','8da55a30-5479-4979-8a58-5030d51583db',1,'2026-11-13 08:32:41.872',NULL),(8,9,17,1,4,1,'TRS','2026-11-13',NULL,9,'Демо-назначение TRS Core','f7b06d4d-1e5e-473d-b20d-688751b0fe90',1,'2026-11-13 08:32:42.207',4),(9,10,17,2,5,1,'TRS','2026-11-13',NULL,10,'Демо-назначение TRS Core','4650ca77-1738-4c0c-a0cf-8ccb04849751',1,'2026-11-13 08:32:42.544',5),(10,11,17,3,6,1,'TRS','2026-11-13',NULL,11,'Демо-назначение TRS Core','eb5b20ff-d95f-4575-a0f7-25dfd12f90af',1,'2026-11-13 08:32:42.895',6),(11,12,17,4,7,1,'TRS','2026-11-13',NULL,12,'Демо-назначение TRS Core','6117d8bc-037c-418e-a977-79ca8d3d8ca7',1,'2026-11-13 08:32:43.225',7),(12,13,17,5,8,1,'TRS','2026-11-13',NULL,13,'Демо-назначение TRS Core','487cd18d-077b-46ec-b9d3-5995c3891874',1,'2026-11-13 08:32:43.587',8),(13,14,12,1,3,1,'R_AND_M','2026-11-13',NULL,14,'Демо-назначение TRS Core','56f808ce-fdfe-4cb0-8b6c-26202a2ae1ec',1,'2026-11-13 08:32:43.917',4),(14,15,12,1,3,1,'R_AND_M','2026-11-13',NULL,15,'Демо-назначение TRS Core','dd0e4dad-a307-4ee6-b31d-8e7990d8225d',1,'2026-11-13 08:32:44.240',4),(15,16,12,2,3,1,'R_AND_M','2026-11-13',NULL,16,'Демо-назначение TRS Core','b9db7fc3-40ba-4b93-a212-1435af44b234',1,'2026-11-13 08:32:44.579',5),(16,17,12,2,3,1,'R_AND_M','2026-11-13',NULL,17,'Демо-назначение TRS Core','e7631e62-c474-4850-8b37-944fe7b82b75',1,'2026-11-13 08:32:44.932',5),(17,18,12,3,3,1,'R_AND_M','2026-11-13',NULL,18,'Демо-назначение TRS Core','52d1c780-64bd-46ed-9b8e-5df1913d1fd3',1,'2026-11-13 08:32:45.258',6),(18,19,12,3,3,1,'R_AND_M','2026-11-13',NULL,19,'Демо-назначение TRS Core','82d188d1-f06c-47f3-ae31-cc9faa85ab8c',1,'2026-11-13 08:32:45.597',6),(19,20,12,4,3,1,'R_AND_M','2026-11-13',NULL,20,'Демо-назначение TRS Core','876f1afa-ed8a-4d74-b0a9-91395ce9cd68',1,'2026-11-13 08:32:45.918',7),(20,21,12,4,3,1,'R_AND_M','2026-11-13',NULL,21,'Демо-назначение TRS Core','a5d36cb5-c1eb-413c-a238-441c02c07ddb',1,'2026-11-13 08:32:46.237',7),(21,22,12,5,3,1,'R_AND_M','2026-11-13',NULL,22,'Демо-назначение TRS Core','ee1bb712-d236-4bb7-b85f-363cc1bc6eb9',1,'2026-11-13 08:32:46.547',8),(22,23,12,5,3,1,'R_AND_M','2026-11-13',NULL,23,'Демо-назначение TRS Core','74500a43-710d-41a0-babb-e6215bf219cd',1,'2026-11-13 08:32:46.871',8),(23,24,13,1,14,1,'R_AND_M','2026-11-13',NULL,24,'Демо-назначение TRS Core','ab0f876a-817c-440a-a73b-e22c8cd8ca6d',1,'2026-11-13 08:32:47.199',4),(24,25,13,1,15,1,'R_AND_M','2026-11-13',NULL,25,'Демо-назначение TRS Core','993748b9-0ed2-4f60-b23b-5a3f451a358a',1,'2026-11-13 08:32:47.540',4),(25,26,13,2,16,1,'R_AND_M','2026-11-13',NULL,26,'Демо-назначение TRS Core','141ce8fa-e881-46a9-bed4-32858baf3309',1,'2026-11-13 08:32:47.859',5),(26,27,13,2,17,1,'R_AND_M','2026-11-13',NULL,27,'Демо-назначение TRS Core','a0425448-0d23-46d8-aeec-8bd1119e4dd8',1,'2026-11-13 08:32:48.180',5),(27,28,13,3,18,1,'R_AND_M','2026-11-13',NULL,28,'Демо-назначение TRS Core','ca1e8733-8acf-494e-af5c-b30b783c134d',1,'2026-11-13 08:32:48.485',6),(28,29,13,3,19,1,'R_AND_M','2026-11-13',NULL,29,'Демо-назначение TRS Core','63d4aeb6-8c44-4363-84ef-9f5f57c918ec',1,'2026-11-13 08:32:48.818',6),(29,30,13,4,20,1,'R_AND_M','2026-11-13',NULL,30,'Демо-назначение TRS Core','e188c699-943c-4679-ae57-79d726dfeb6e',1,'2026-11-13 08:32:49.143',7),(30,31,13,4,21,1,'R_AND_M','2026-11-13',NULL,31,'Демо-назначение TRS Core','e14a8967-0d05-4c8b-a57e-68fb6ed499ff',1,'2026-11-13 08:32:49.457',7),(31,32,13,5,22,1,'R_AND_M','2026-11-13',NULL,32,'Демо-назначение TRS Core','c2101572-657c-480a-abc1-519891b8e832',1,'2026-11-13 08:32:49.845',8),(32,33,13,5,23,1,'R_AND_M','2026-11-13',NULL,33,'Демо-назначение TRS Core','b87db790-3e95-438e-8976-6815ead50d84',1,'2026-11-13 08:32:50.185',8),(33,34,18,1,9,1,'TRS','2026-11-13',NULL,34,'Демо-назначение TRS Core','74797d04-e0e1-47eb-bd32-1438885dd20c',1,'2026-11-13 08:32:50.564',4),(34,35,21,1,9,1,'TRS','2026-11-13',NULL,35,'Демо-назначение TRS Core','8767b005-c331-4385-a084-c671a90de5aa',1,'2026-11-13 08:32:50.942',4),(35,36,9,1,9,1,'TRS','2026-11-13',NULL,36,'Демо-назначение TRS Core','a4ee5cef-8cf9-4106-bb66-2474ecbd42cb',1,'2026-11-13 08:32:51.298',4),(36,37,25,1,24,1,'R_AND_M','2026-11-13',NULL,37,'Демо-назначение TRS Core','5de7495f-b335-4863-b1c1-a7616ba8f621',1,'2026-11-13 08:32:51.644',4),(37,38,19,2,10,1,'TRS','2026-11-13',NULL,38,'Демо-назначение TRS Core','d6b3aaf3-d362-4668-a24b-b2984f6867dd',1,'2026-11-13 08:32:51.988',5),(38,39,22,2,10,1,'TRS','2026-11-13',NULL,39,'Демо-назначение TRS Core','98b58230-faa5-4ea8-a8be-ad321370a4ce',1,'2026-11-13 08:32:52.310',5),(39,40,10,2,10,1,'TRS','2026-11-13',NULL,40,'Демо-назначение TRS Core','31cd0e16-e05b-4d35-af4f-b44c8ba9a88e',1,'2026-11-13 08:32:52.642',5),(40,41,26,2,26,1,'R_AND_M','2026-11-13',NULL,41,'Демо-назначение TRS Core','89ef6756-14c4-4678-abc3-d601306184eb',1,'2026-11-13 08:32:52.963',5),(41,42,20,3,11,1,'TRS','2026-11-13',NULL,42,'Демо-назначение TRS Core','1579af19-8ae3-40e9-9b15-c9b4eaec613e',1,'2026-11-13 08:32:53.347',6),(42,43,23,3,11,1,'TRS','2026-11-13',NULL,43,'Демо-назначение TRS Core','441ad87f-d9e7-4203-bba4-e9eae7e12c69',1,'2026-11-13 08:32:53.660',6),(43,44,24,3,11,1,'TRS','2026-11-13',NULL,44,'Демо-назначение TRS Core','f104a8db-eb9e-42da-b338-976bd304427e',1,'2026-11-13 08:32:53.974',6),(44,45,27,3,29,1,'R_AND_M','2026-11-13',NULL,45,'Демо-назначение TRS Core','2b69eeb3-33ff-4a10-99a0-effe2f61213f',1,'2026-11-13 08:32:54.303',6),(45,46,18,4,12,1,'TRS','2026-11-13',NULL,46,'Демо-назначение TRS Core','03cfc22e-b104-43eb-b961-55f954083af7',1,'2026-11-13 08:32:54.645',7),(46,47,21,4,12,1,'TRS','2026-11-13',NULL,47,'Демо-назначение TRS Core','63720a28-6cdb-4230-a92a-7b4edc1eaf3c',1,'2026-11-13 08:32:55.022',7),(47,48,9,4,12,1,'TRS','2026-11-13',NULL,48,'Демо-назначение TRS Core','fc841b30-4733-41b1-8bee-a75fb3601ad0',1,'2026-11-13 08:32:55.374',7),(48,49,25,4,31,1,'R_AND_M','2026-11-13',NULL,49,'Демо-назначение TRS Core','73a70426-3875-4dd4-829d-1a93e28fe2ba',1,'2026-11-13 08:32:55.699',7),(49,50,19,5,13,1,'TRS','2026-11-13',NULL,50,'Демо-назначение TRS Core','875fc5c1-5449-41ac-abc3-f72df3552ccf',1,'2026-11-13 08:32:56.016',8),(50,51,24,5,13,1,'TRS','2026-11-13',NULL,51,'Демо-назначение TRS Core','6ab51af8-caf4-49ff-913b-3eca045fa0e3',1,'2026-11-13 08:32:56.333',8),(51,52,10,5,13,1,'TRS','2026-11-13',NULL,52,'Демо-назначение TRS Core','991ffe34-2984-47de-9d50-ad99a74ffce8',1,'2026-11-13 08:32:56.676',8),(53,4,15,1,NULL,1,'TRS','2026-11-19',NULL,4,'fglffksg;lsfkg;lskfd','58de3d34-8c10-49b4-833d-e6803c026fce',3,'2026-11-21 18:26:42.894',4);
/*!40000 ALTER TABLE `EmployeeAssignment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `IfoProposal`
--

DROP TABLE IF EXISTS `IfoProposal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `IfoProposal` (
  `id` int NOT NULL AUTO_INCREMENT,
  `proposerId` int NOT NULL,
  `title` varchar(300) COLLATE utf8mb4_unicode_ci NOT NULL,
  `problem` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `proposal` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `expectedBenefit` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IfoProposal_createdAt_idx` (`createdAt`),
  KEY `IfoProposal_proposerId_createdAt_idx` (`proposerId`,`createdAt`),
  CONSTRAINT `IfoProposal_proposerId_fkey` FOREIGN KEY (`proposerId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `IfoProposal`
--

LOCK TABLES `IfoProposal` WRITE;
/*!40000 ALTER TABLE `IfoProposal` DISABLE KEYS */;
/*!40000 ALTER TABLE `IfoProposal` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Message`
--

DROP TABLE IF EXISTS `Message`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Message` (
  `id` int NOT NULL AUTO_INCREMENT,
  `senderId` int NOT NULL,
  `subject` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `isBroadcast` tinyint(1) NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `Message_senderId_fkey` (`senderId`),
  CONSTRAINT `Message_senderId_fkey` FOREIGN KEY (`senderId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Message`
--

LOCK TABLES `Message` WRITE;
/*!40000 ALTER TABLE `Message` DISABLE KEYS */;
INSERT INTO `Message` VALUES (1,1,'Оповещение: истекает или истёк срок действия удостоверения','Уважаемый(ая) Ершов Вадим Николаевич!\n\nУ вас истекает или уже закончился срок действия удостоверений:\n— Медицинское заключение: действительно до 07.07.2023 (истекло 1225 дней назад)\n\nПожалуйста, своевременно продлите удостоверения и внесите новые даты в системе учёта.',0,'2026-11-13 18:17:39.840');
/*!40000 ALTER TABLE `Message` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Mine`
--

DROP TABLE IF EXISTS `Mine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Mine` (
  `id` int NOT NULL AUTO_INCREMENT,
  `baseId` int NOT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Mine_baseId_name_key` (`baseId`,`name`),
  KEY `Mine_baseId_isActive_idx` (`baseId`,`isActive`),
  KEY `Mine_createdById_fkey` (`createdById`),
  CONSTRAINT `Mine_baseId_fkey` FOREIGN KEY (`baseId`) REFERENCES `Base` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `Mine_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Mine`
--

LOCK TABLES `Mine` WRITE;
/*!40000 ALTER TABLE `Mine` DISABLE KEYS */;
INSERT INTO `Mine` VALUES (1,1,'Фиск',1,3,'2026-11-13 12:43:36.046','2026-11-13 12:43:36.046'),(2,1,'ываыва',1,3,'2026-11-13 12:43:50.013','2026-11-13 12:43:50.013');
/*!40000 ALTER TABLE `Mine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `MineCoordinatorAssignment`
--

DROP TABLE IF EXISTS `MineCoordinatorAssignment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `MineCoordinatorAssignment` (
  `id` int NOT NULL AUTO_INCREMENT,
  `mineId` int NOT NULL,
  `coordinatorId` int NOT NULL,
  `currentMineId` int DEFAULT NULL,
  `startsAt` date NOT NULL,
  `endsAt` date DEFAULT NULL,
  `operationId` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `MineCoordinatorAssignment_currentMineId_key` (`currentMineId`),
  KEY `MineCoordinatorAssignment_mineId_startsAt_endsAt_idx` (`mineId`,`startsAt`,`endsAt`),
  KEY `MineCoordinatorAssignment_coordinatorId_startsAt_endsAt_idx` (`coordinatorId`,`startsAt`,`endsAt`),
  KEY `MineCoordinatorAssignment_operationId_idx` (`operationId`),
  KEY `MineCoordinatorAssignment_createdById_fkey` (`createdById`),
  CONSTRAINT `MineCoordinatorAssignment_coordinatorId_fkey` FOREIGN KEY (`coordinatorId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `MineCoordinatorAssignment_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `MineCoordinatorAssignment_mineId_fkey` FOREIGN KEY (`mineId`) REFERENCES `Mine` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `MineCoordinatorAssignment_dates_check` CHECK (((`endsAt` is null) or (`endsAt` >= `startsAt`)))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `MineCoordinatorAssignment`
--

LOCK TABLES `MineCoordinatorAssignment` WRITE;
/*!40000 ALTER TABLE `MineCoordinatorAssignment` DISABLE KEYS */;
INSERT INTO `MineCoordinatorAssignment` VALUES (1,1,9,1,'2026-11-13',NULL,'b97dc428-f9e8-4b63-b501-fd8807145a2f',3,'2026-11-13 12:44:38.219'),(2,2,9,2,'2026-11-13',NULL,'62f11403-6963-464e-8f31-4c397e63e677',3,'2026-11-13 12:44:53.578');
/*!40000 ALTER TABLE `MineCoordinatorAssignment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Notification`
--

DROP TABLE IF EXISTS `Notification`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Notification` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `kind` enum('EXPIRY','MESSAGE','DIGEST','ORGANIZATION') COLLATE utf8mb4_unicode_ci NOT NULL,
  `level` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(300) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `link` varchar(300) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `messageId` int DEFAULT NULL,
  `dedupKey` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `readAt` datetime(3) DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `dismissedAt` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Notification_dedupKey_key` (`dedupKey`),
  KEY `Notification_userId_readAt_idx` (`userId`,`readAt`),
  KEY `Notification_messageId_fkey` (`messageId`),
  CONSTRAINT `Notification_messageId_fkey` FOREIGN KEY (`messageId`) REFERENCES `Message` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `Notification_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=150 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Notification`
--

LOCK TABLES `Notification` WRITE;
/*!40000 ALTER TABLE `Notification` DISABLE KEYS */;
INSERT INTO `Notification` VALUES (1,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Андреев Максим Игоревич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:477b4f12-c24c-4640-ade5-1fb4a19846ae:2',NULL,'2026-11-13 08:32:57.295',NULL),(2,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Беляев Роман Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:1f03f74a-126a-47f2-a144-0320bbf6e73b:3','2026-11-13 12:45:30.390','2026-11-13 08:32:57.532','2026-11-19 15:26:32.755'),(3,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Зайцев Никита Алексеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:256c9a27-ea05-48a4-b6f1-8fe24f7b5ee6:4',NULL,'2026-11-13 08:32:57.762',NULL),(4,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Орлов Матвей Константинович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e4b60ef9-ae35-4bc0-9ea2-186d641b0704:5',NULL,'2026-11-13 08:32:57.994',NULL),(5,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Фомин Артём Валерьевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ab501076-1e66-40a5-8151-d716e64f979d:6',NULL,'2026-11-13 08:32:58.268',NULL),(6,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Юдин Михаил Евгеньевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:8da55a30-5479-4979-8a58-5030d51583db:7',NULL,'2026-11-13 08:32:58.545',NULL),(7,8,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Воробьёв Кирилл Андреевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:f7b06d4d-1e5e-473d-b20d-688751b0fe90:8',NULL,'2026-11-13 08:32:58.883',NULL),(8,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Воробьёв Кирилл Андреевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:f7b06d4d-1e5e-473d-b20d-688751b0fe90:3','2026-11-13 12:45:30.390','2026-11-13 08:32:58.892','2026-11-19 15:26:32.755'),(9,9,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ильин Михаил Романович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:4650ca77-1738-4c0c-a0cf-8ccb04849751:9',NULL,'2026-11-13 08:32:59.201',NULL),(10,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ильин Михаил Романович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:4650ca77-1738-4c0c-a0cf-8ccb04849751:4',NULL,'2026-11-13 08:32:59.212',NULL),(11,10,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Павлов Андрей Аркадьевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:eb5b20ff-d95f-4575-a0f7-25dfd12f90af:10',NULL,'2026-11-13 08:32:59.513',NULL),(12,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Павлов Андрей Аркадьевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:eb5b20ff-d95f-4575-a0f7-25dfd12f90af:5',NULL,'2026-11-13 08:32:59.525',NULL),(13,11,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Харитонов Игорь Петрович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:6117d8bc-037c-418e-a977-79ca8d3d8ca7:11',NULL,'2026-11-13 08:32:59.851',NULL),(14,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Харитонов Игорь Петрович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:6117d8bc-037c-418e-a977-79ca8d3d8ca7:6',NULL,'2026-11-13 08:32:59.864',NULL),(15,12,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Яковлев Кирилл Владимирович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:487cd18d-077b-46ec-b9d3-5995c3891874:12',NULL,'2026-11-13 08:33:00.209',NULL),(16,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Яковлев Кирилл Владимирович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:487cd18d-077b-46ec-b9d3-5995c3891874:7',NULL,'2026-11-13 08:33:00.222',NULL),(17,13,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Гаврилов Денис Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:56f808ce-fdfe-4cb0-8b6c-26202a2ae1ec:13',NULL,'2026-11-13 08:33:00.518',NULL),(18,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Гаврилов Денис Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:56f808ce-fdfe-4cb0-8b6c-26202a2ae1ec:2',NULL,'2026-11-13 08:33:00.529',NULL),(19,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Гаврилов Денис Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:56f808ce-fdfe-4cb0-8b6c-26202a2ae1ec:3','2026-11-13 12:45:30.390','2026-11-13 08:33:00.541','2026-11-19 15:26:32.755'),(20,14,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Егоров Илья Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:dd0e4dad-a307-4ee6-b31d-8e7990d8225d:14',NULL,'2026-11-13 08:33:00.828',NULL),(21,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Егоров Илья Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:dd0e4dad-a307-4ee6-b31d-8e7990d8225d:2',NULL,'2026-11-13 08:33:00.840',NULL),(22,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Егоров Илья Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:dd0e4dad-a307-4ee6-b31d-8e7990d8225d:3','2026-11-13 12:45:30.390','2026-11-13 08:33:00.851','2026-11-19 15:26:32.755'),(23,15,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Козлов Егор Владимирович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:b9db7fc3-40ba-4b93-a212-1435af44b234:15',NULL,'2026-11-13 08:33:01.140',NULL),(24,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Козлов Егор Владимирович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:b9db7fc3-40ba-4b93-a212-1435af44b234:2',NULL,'2026-11-13 08:33:01.152',NULL),(25,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Козлов Егор Владимирович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:b9db7fc3-40ba-4b93-a212-1435af44b234:4',NULL,'2026-11-13 08:33:01.163',NULL),(26,16,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Макаров Тимофей Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e7631e62-c474-4850-8b37-944fe7b82b75:16',NULL,'2026-11-13 08:33:01.448',NULL),(27,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Макаров Тимофей Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e7631e62-c474-4850-8b37-944fe7b82b75:2',NULL,'2026-11-13 08:33:01.461',NULL),(28,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Макаров Тимофей Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e7631e62-c474-4850-8b37-944fe7b82b75:4',NULL,'2026-11-13 08:33:01.472',NULL),(29,17,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Романов Сергей Викторович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:52d1c780-64bd-46ed-9b8e-5df1913d1fd3:17',NULL,'2026-11-13 08:33:01.806',NULL),(30,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Романов Сергей Викторович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:52d1c780-64bd-46ed-9b8e-5df1913d1fd3:2',NULL,'2026-11-13 08:33:01.816',NULL),(31,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Романов Сергей Викторович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:52d1c780-64bd-46ed-9b8e-5df1913d1fd3:5',NULL,'2026-11-13 08:33:01.828',NULL),(32,18,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Тихонов Евгений Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:82d188d1-f06c-47f3-ae31-cc9faa85ab8c:18',NULL,'2026-11-13 08:33:02.128',NULL),(33,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Тихонов Евгений Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:82d188d1-f06c-47f3-ae31-cc9faa85ab8c:2',NULL,'2026-11-13 08:33:02.141',NULL),(34,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Тихонов Евгений Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:82d188d1-f06c-47f3-ae31-cc9faa85ab8c:5',NULL,'2026-11-13 08:33:02.154',NULL),(35,19,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Цветков Иван Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:876f1afa-ed8a-4d74-b0a9-91395ce9cd68:19',NULL,'2026-11-13 08:33:02.450',NULL),(36,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Цветков Иван Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:876f1afa-ed8a-4d74-b0a9-91395ce9cd68:2',NULL,'2026-11-13 08:33:02.463',NULL),(37,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Цветков Иван Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:876f1afa-ed8a-4d74-b0a9-91395ce9cd68:6',NULL,'2026-11-13 08:33:02.476',NULL),(38,20,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Шестаков Павел Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a5d36cb5-c1eb-413c-a238-441c02c07ddb:20',NULL,'2026-11-13 08:33:02.770',NULL),(39,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Шестаков Павел Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a5d36cb5-c1eb-413c-a238-441c02c07ddb:2',NULL,'2026-11-13 08:33:02.782',NULL),(40,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Шестаков Павел Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a5d36cb5-c1eb-413c-a238-441c02c07ddb:6',NULL,'2026-11-13 08:33:02.796',NULL),(41,21,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Абрамов Роман Денисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ee1bb712-d236-4bb7-b85f-363cc1bc6eb9:21',NULL,'2026-11-13 08:33:03.112',NULL),(42,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Абрамов Роман Денисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ee1bb712-d236-4bb7-b85f-363cc1bc6eb9:2',NULL,'2026-11-13 08:33:03.122',NULL),(43,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Абрамов Роман Денисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ee1bb712-d236-4bb7-b85f-363cc1bc6eb9:7',NULL,'2026-11-13 08:33:03.134',NULL),(44,22,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Власов Тимур Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:74500a43-710d-41a0-babb-e6215bf219cd:22',NULL,'2026-11-13 08:33:03.421',NULL),(45,2,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Власов Тимур Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:74500a43-710d-41a0-babb-e6215bf219cd:2',NULL,'2026-11-13 08:33:03.432',NULL),(46,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Власов Тимур Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:74500a43-710d-41a0-babb-e6215bf219cd:7',NULL,'2026-11-13 08:33:03.443',NULL),(47,23,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Данилов Артём Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ab0f876a-817c-440a-a73b-e22c8cd8ca6d:23',NULL,'2026-11-13 08:33:03.738',NULL),(48,13,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Данилов Артём Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ab0f876a-817c-440a-a73b-e22c8cd8ca6d:13',NULL,'2026-11-13 08:33:03.750',NULL),(49,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Данилов Артём Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ab0f876a-817c-440a-a73b-e22c8cd8ca6d:3','2026-11-13 12:45:30.390','2026-11-13 08:33:03.762','2026-11-19 15:26:32.755'),(50,24,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Жуков Павел Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:993748b9-0ed2-4f60-b23b-5a3f451a358a:24',NULL,'2026-11-13 08:33:04.102',NULL),(51,14,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Жуков Павел Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:993748b9-0ed2-4f60-b23b-5a3f451a358a:14',NULL,'2026-11-13 08:33:04.111',NULL),(52,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Жуков Павел Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:993748b9-0ed2-4f60-b23b-5a3f451a358a:3','2026-11-13 12:45:30.390','2026-11-13 08:33:04.121','2026-11-19 15:26:32.755'),(53,25,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Лебедев Арсений Евгеньевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:141ce8fa-e881-46a9-bed4-32858baf3309:25',NULL,'2026-11-13 08:33:04.410',NULL),(54,15,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Лебедев Арсений Евгеньевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:141ce8fa-e881-46a9-bed4-32858baf3309:15',NULL,'2026-11-13 08:33:04.420',NULL),(55,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Лебедев Арсений Евгеньевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:141ce8fa-e881-46a9-bed4-32858baf3309:4',NULL,'2026-11-13 08:33:04.430',NULL),(56,26,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Николаев Владислав Денисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a0425448-0d23-46d8-aeec-8bd1119e4dd8:26',NULL,'2026-11-13 08:33:04.774',NULL),(57,16,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Николаев Владислав Денисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a0425448-0d23-46d8-aeec-8bd1119e4dd8:16',NULL,'2026-11-13 08:33:04.785',NULL),(58,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Николаев Владислав Денисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a0425448-0d23-46d8-aeec-8bd1119e4dd8:4',NULL,'2026-11-13 08:33:04.795',NULL),(59,27,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Семёнов Алексей Борисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ca1e8733-8acf-494e-af5c-b30b783c134d:27',NULL,'2026-11-13 08:33:05.113',NULL),(60,17,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Семёнов Алексей Борисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ca1e8733-8acf-494e-af5c-b30b783c134d:17',NULL,'2026-11-13 08:33:05.123',NULL),(61,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Семёнов Алексей Борисович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:ca1e8733-8acf-494e-af5c-b30b783c134d:5',NULL,'2026-11-13 08:33:05.134',NULL),(62,28,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ушаков Дмитрий Алексеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:63d4aeb6-8c44-4363-84ef-9f5f57c918ec:28',NULL,'2026-11-13 08:33:05.451',NULL),(63,18,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ушаков Дмитрий Алексеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:63d4aeb6-8c44-4363-84ef-9f5f57c918ec:18',NULL,'2026-11-13 08:33:05.463',NULL),(64,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ушаков Дмитрий Алексеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:63d4aeb6-8c44-4363-84ef-9f5f57c918ec:5',NULL,'2026-11-13 08:33:05.475',NULL),(65,29,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Чернов Максим Андреевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e188c699-943c-4679-ae57-79d726dfeb6e:29',NULL,'2026-11-13 08:33:05.792',NULL),(66,19,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Чернов Максим Андреевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e188c699-943c-4679-ae57-79d726dfeb6e:19',NULL,'2026-11-13 08:33:05.803',NULL),(67,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Чернов Максим Андреевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e188c699-943c-4679-ae57-79d726dfeb6e:6',NULL,'2026-11-13 08:33:05.815',NULL),(68,30,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Щербаков Никита Романович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e14a8967-0d05-4c8b-a57e-68fb6ed499ff:30',NULL,'2026-11-13 08:33:06.119',NULL),(69,20,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Щербаков Никита Романович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e14a8967-0d05-4c8b-a57e-68fb6ed499ff:20',NULL,'2026-11-13 08:33:06.129',NULL),(70,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Щербаков Никита Романович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:e14a8967-0d05-4c8b-a57e-68fb6ed499ff:6',NULL,'2026-11-13 08:33:06.141',NULL),(71,31,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Борисов Арсений Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:c2101572-657c-480a-abc1-519891b8e832:31',NULL,'2026-11-13 08:33:06.462',NULL),(72,21,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Борисов Арсений Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:c2101572-657c-480a-abc1-519891b8e832:21',NULL,'2026-11-13 08:33:06.474',NULL),(73,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Борисов Арсений Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:c2101572-657c-480a-abc1-519891b8e832:7',NULL,'2026-11-13 08:33:06.485',NULL),(74,32,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Голубев Аркадий Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:b87db790-3e95-438e-8976-6815ead50d84:32',NULL,'2026-11-13 08:33:06.783',NULL),(75,22,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Голубев Аркадий Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:b87db790-3e95-438e-8976-6815ead50d84:22',NULL,'2026-11-13 08:33:06.793',NULL),(76,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Голубев Аркадий Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:b87db790-3e95-438e-8976-6815ead50d84:7',NULL,'2026-11-13 08:33:06.802',NULL),(77,33,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Демидов Олег Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:74797d04-e0e1-47eb-bd32-1438885dd20c:33',NULL,'2026-11-13 08:33:07.081',NULL),(78,8,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Демидов Олег Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:74797d04-e0e1-47eb-bd32-1438885dd20c:8',NULL,'2026-11-13 08:33:07.092',NULL),(79,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Демидов Олег Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:74797d04-e0e1-47eb-bd32-1438885dd20c:3','2026-11-13 12:45:30.390','2026-11-13 08:33:07.102','2026-11-19 15:26:32.755'),(80,34,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ершов Вадим Николаевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:8767b005-c331-4385-a084-c671a90de5aa:34',NULL,'2026-11-13 08:33:07.409',NULL),(81,8,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ершов Вадим Николаевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:8767b005-c331-4385-a084-c671a90de5aa:8',NULL,'2026-11-13 08:33:07.420',NULL),(82,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ершов Вадим Николаевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:8767b005-c331-4385-a084-c671a90de5aa:3','2026-11-13 08:45:15.101','2026-11-13 08:33:07.430','2026-11-19 15:26:32.755'),(83,35,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Жданов Игорь Алексеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a4ee5cef-8cf9-4106-bb66-2474ecbd42cb:35',NULL,'2026-11-13 08:33:07.736',NULL),(84,8,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Жданов Игорь Алексеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a4ee5cef-8cf9-4106-bb66-2474ecbd42cb:8','2026-11-13 08:55:06.660','2026-11-13 08:33:07.747',NULL),(85,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Жданов Игорь Алексеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:a4ee5cef-8cf9-4106-bb66-2474ecbd42cb:3','2026-11-13 08:45:14.133','2026-11-13 08:33:07.758','2026-11-19 15:26:32.755'),(86,36,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Зуев Станислав Петрович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:5de7495f-b335-4863-b1c1-a7616ba8f621:36',NULL,'2026-11-13 08:33:08.046',NULL),(87,23,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Зуев Станислав Петрович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:5de7495f-b335-4863-b1c1-a7616ba8f621:23',NULL,'2026-11-13 08:33:08.057',NULL),(88,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Зуев Станислав Петрович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:5de7495f-b335-4863-b1c1-a7616ba8f621:3','2026-11-13 08:45:12.173','2026-11-13 08:33:08.067','2026-11-19 15:26:32.755'),(89,37,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Карпов Антон Викторович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:d6b3aaf3-d362-4668-a24b-b2984f6867dd:37',NULL,'2026-11-13 08:33:08.348',NULL),(90,9,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Карпов Антон Викторович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:d6b3aaf3-d362-4668-a24b-b2984f6867dd:9',NULL,'2026-11-13 08:33:08.359',NULL),(91,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Карпов Антон Викторович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:d6b3aaf3-d362-4668-a24b-b2984f6867dd:4',NULL,'2026-11-13 08:33:08.370',NULL),(92,38,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Лазарев Юрий Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:98b58230-faa5-4ea8-a8be-ad321370a4ce:38',NULL,'2026-11-13 08:33:08.684',NULL),(93,9,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Лазарев Юрий Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:98b58230-faa5-4ea8-a8be-ad321370a4ce:9',NULL,'2026-11-13 08:33:08.694',NULL),(94,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Лазарев Юрий Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:98b58230-faa5-4ea8-a8be-ad321370a4ce:4',NULL,'2026-11-13 08:33:08.704',NULL),(95,39,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Миронов Глеб Игоревич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:31cd0e16-e05b-4d35-af4f-b44c8ba9a88e:39',NULL,'2026-11-13 08:33:09.025',NULL),(96,9,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Миронов Глеб Игоревич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:31cd0e16-e05b-4d35-af4f-b44c8ba9a88e:9',NULL,'2026-11-13 08:33:09.035',NULL),(97,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Миронов Глеб Игоревич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:31cd0e16-e05b-4d35-af4f-b44c8ba9a88e:4',NULL,'2026-11-13 08:33:09.046',NULL),(98,40,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Носов Руслан Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:89ef6756-14c4-4678-abc3-d601306184eb:40',NULL,'2026-11-13 08:33:09.327',NULL),(99,25,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Носов Руслан Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:89ef6756-14c4-4678-abc3-d601306184eb:25',NULL,'2026-11-13 08:33:09.337',NULL),(100,4,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Носов Руслан Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:89ef6756-14c4-4678-abc3-d601306184eb:4',NULL,'2026-11-13 08:33:09.348',NULL),(101,41,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Осипов Валерий Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:1579af19-8ae3-40e9-9b15-c9b4eaec613e:41',NULL,'2026-11-13 08:33:09.630',NULL),(102,10,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Осипов Валерий Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:1579af19-8ae3-40e9-9b15-c9b4eaec613e:10',NULL,'2026-11-13 08:33:09.641',NULL),(103,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Осипов Валерий Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:1579af19-8ae3-40e9-9b15-c9b4eaec613e:5',NULL,'2026-11-13 08:33:09.653',NULL),(104,42,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Поляков Степан Андреевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:441ad87f-d9e7-4203-bba4-e9eae7e12c69:42',NULL,'2026-11-13 08:33:09.948',NULL),(105,10,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Поляков Степан Андреевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:441ad87f-d9e7-4203-bba4-e9eae7e12c69:10',NULL,'2026-11-13 08:33:09.959',NULL),(106,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Поляков Степан Андреевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:441ad87f-d9e7-4203-bba4-e9eae7e12c69:5',NULL,'2026-11-13 08:33:09.971',NULL),(107,43,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Рубцов Константин Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:f104a8db-eb9e-42da-b338-976bd304427e:43',NULL,'2026-11-13 08:33:10.264',NULL),(108,10,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Рубцов Константин Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:f104a8db-eb9e-42da-b338-976bd304427e:10',NULL,'2026-11-13 08:33:10.275',NULL),(109,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Рубцов Константин Ильич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:f104a8db-eb9e-42da-b338-976bd304427e:5',NULL,'2026-11-13 08:33:10.286',NULL),(110,44,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Савельев Денис Романович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:2b69eeb3-33ff-4a10-99a0-effe2f61213f:44',NULL,'2026-11-13 08:33:10.560',NULL),(111,28,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Савельев Денис Романович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:2b69eeb3-33ff-4a10-99a0-effe2f61213f:28',NULL,'2026-11-13 08:33:10.570',NULL),(112,5,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Савельев Денис Романович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:2b69eeb3-33ff-4a10-99a0-effe2f61213f:5',NULL,'2026-11-13 08:33:10.581',NULL),(113,45,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Трофимов Артём Евгеньевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:03cfc22e-b104-43eb-b961-55f954083af7:45',NULL,'2026-11-13 08:33:10.895',NULL),(114,11,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Трофимов Артём Евгеньевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:03cfc22e-b104-43eb-b961-55f954083af7:11',NULL,'2026-11-13 08:33:10.904',NULL),(115,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Трофимов Артём Евгеньевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:03cfc22e-b104-43eb-b961-55f954083af7:6',NULL,'2026-11-13 08:33:10.913',NULL),(116,46,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ульянов Пётр Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:63720a28-6cdb-4230-a92a-7b4edc1eaf3c:46',NULL,'2026-11-13 08:33:11.188',NULL),(117,11,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ульянов Пётр Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:63720a28-6cdb-4230-a92a-7b4edc1eaf3c:11',NULL,'2026-11-13 08:33:11.198',NULL),(118,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Ульянов Пётр Максимович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:63720a28-6cdb-4230-a92a-7b4edc1eaf3c:6',NULL,'2026-11-13 08:33:11.207',NULL),(119,47,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Фёдоров Илья Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:fc841b30-4733-41b1-8bee-a75fb3601ad0:47',NULL,'2026-11-13 08:33:11.518',NULL),(120,11,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Фёдоров Илья Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:fc841b30-4733-41b1-8bee-a75fb3601ad0:11',NULL,'2026-11-13 08:33:11.526',NULL),(121,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Фёдоров Илья Сергеевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:fc841b30-4733-41b1-8bee-a75fb3601ad0:6',NULL,'2026-11-13 08:33:11.535',NULL),(122,48,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Хохлов Андрей Никитич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:73a70426-3875-4dd4-829d-1a93e28fe2ba:48',NULL,'2026-11-13 08:33:11.820',NULL),(123,30,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Хохлов Андрей Никитич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:73a70426-3875-4dd4-829d-1a93e28fe2ba:30',NULL,'2026-11-13 08:33:11.829',NULL),(124,6,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Хохлов Андрей Никитич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:73a70426-3875-4dd4-829d-1a93e28fe2ba:6',NULL,'2026-11-13 08:33:11.837',NULL),(125,49,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Цыганов Максим Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:875fc5c1-5449-41ac-abc3-f72df3552ccf:49',NULL,'2026-11-13 08:33:12.119',NULL),(126,12,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Цыганов Максим Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:875fc5c1-5449-41ac-abc3-f72df3552ccf:12',NULL,'2026-11-13 08:33:12.128',NULL),(127,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Цыганов Максим Олегович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:875fc5c1-5449-41ac-abc3-f72df3552ccf:7',NULL,'2026-11-13 08:33:12.136',NULL),(128,50,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Шubin Виктор Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:6ab51af8-caf4-49ff-913b-3eca045fa0e3:50',NULL,'2026-11-13 08:33:12.407',NULL),(129,12,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Шubin Виктор Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:6ab51af8-caf4-49ff-913b-3eca045fa0e3:12',NULL,'2026-11-13 08:33:12.415',NULL),(130,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Шubin Виктор Павлович создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:6ab51af8-caf4-49ff-913b-3eca045fa0e3:7',NULL,'2026-11-13 08:33:12.423',NULL),(131,51,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Яшин Алексей Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:991ffe34-2984-47de-9d50-ad99a74ffce8:51',NULL,'2026-11-13 08:33:12.693',NULL),(132,12,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Яшин Алексей Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:991ffe34-2984-47de-9d50-ad99a74ffce8:12',NULL,'2026-11-13 08:33:12.704',NULL),(133,7,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Яшин Алексей Дмитриевич создано новое назначение: Демо-назначение TRS Core',NULL,NULL,'org:991ffe34-2984-47de-9d50-ad99a74ffce8:7',NULL,'2026-11-13 08:33:12.713',NULL),(134,2,'EXPIRY','YELLOW','«Удостоверение по охране труда» заканчивается через 30 дн.','Действительно до 13.12.2026. Обновите данные удостоверения.','/user/credentials',NULL,'exp:1:2026-12-13:30',NULL,'2026-11-13 08:33:16.300',NULL),(135,1,'EXPIRY','YELLOW','Андреев Максим Игоревич: «Удостоверение по охране труда» заканчивается через 30 дн.','Действительно до 13.12.2026.','/admin/users/2',NULL,'exp:1:2026-12-13:30:a1','2026-11-19 03:12:35.250','2026-11-13 08:33:16.300',NULL),(136,3,'EXPIRY','YELLOW','«Удостоверение по электробезопасности» заканчивается через 47 дн.','Действительно до 30.12.2026. Обновите данные удостоверения.','/user/credentials',NULL,'exp:7:2026-12-30:90','2026-11-13 12:45:30.390','2026-11-13 08:33:16.545','2026-11-19 15:26:32.755'),(137,1,'EXPIRY','YELLOW','Беляев Роман Сергеевич: «Удостоверение по электробезопасности» заканчивается через 47 дн.','Действительно до 30.12.2026.','/admin/users/3',NULL,'exp:7:2026-12-30:90:a1','2026-11-19 03:12:35.250','2026-11-13 08:33:16.545',NULL),(138,4,'EXPIRY','YELLOW','«Удостоверение по пожарной безопасности» заканчивается через 64 дн.','Действительно до 16.01.2027. Обновите данные удостоверения.','/user/credentials',NULL,'exp:13:2027-01-16:90',NULL,'2026-11-13 08:33:16.790',NULL),(139,1,'EXPIRY','YELLOW','Зайцев Никита Алексеевич: «Удостоверение по пожарной безопасности» заканчивается через 64 дн.','Действительно до 16.01.2027.','/admin/users/4',NULL,'exp:13:2027-01-16:90:a1','2026-11-19 03:12:35.250','2026-11-13 08:33:16.790',NULL),(140,5,'EXPIRY','YELLOW','«Медицинское заключение» заканчивается через 81 дн.','Действительно до 02.02.2027. Обновите данные удостоверения.','/user/credentials',NULL,'exp:19:2027-02-02:90',NULL,'2026-11-13 08:33:17.048',NULL),(141,1,'EXPIRY','YELLOW','Орлов Матвей Константинович: «Медицинское заключение» заканчивается через 81 дн.','Действительно до 02.02.2027.','/admin/users/5',NULL,'exp:19:2027-02-02:90:a1','2026-11-13 08:50:46.514','2026-11-13 08:33:17.048',NULL),(142,8,'ORGANIZATION',NULL,'Назначен координатор месторождения','Месторождение «Фиск» закреплено за вами.',NULL,NULL,'org:b97dc428-f9e8-4b63-b501-fd8807145a2f:8',NULL,'2026-11-13 12:44:38.247',NULL),(143,8,'ORGANIZATION',NULL,'Назначен координатор месторождения','Месторождение «ываыва» закреплено за вами.',NULL,NULL,'org:62f11403-6963-464e-8f31-4c397e63e677:8',NULL,'2026-11-13 12:44:53.595',NULL),(144,34,'EXPIRY','RED','«Медицинское заключение»: срок действия истекло 1225 дней назад','Действительно до 07.07.2023. Обновите данные удостоверения.','/user/credentials',NULL,'exp:164:2023-07-07:0',NULL,'2026-11-13 18:13:06.809',NULL),(145,1,'EXPIRY','RED','Ершов Вадим Николаевич: «Медицинское заключение»: срок действия истекло 1225 дней назад','Действительно до 07.07.2023.','/admin/users/34',NULL,'exp:164:2023-07-07:0:a1','2026-11-13 18:17:20.959','2026-11-13 18:13:06.809',NULL),(146,34,'MESSAGE',NULL,'Сообщение от Administrator: Оповещение: истекает или истёк срок действия удостоверения','Уважаемый(ая) Ершов Вадим Николаевич!\n\nУ вас истекает или уже закончился срок действия удостоверений:\n— Медицинское заключение: действительно до 07.07.2023 (истекло 1225 дней назад)\n\nПожалуйста, своевременно продлите удостоверения и внесите новые даты в системе учёта.','/me/messages',1,NULL,NULL,'2026-11-13 18:17:39.851',NULL),(147,6,'EXPIRY','YELLOW','«Допуск к работам на высоте» заканчивается через 90 дн.','Действительно до 19.02.2027. Обновите данные удостоверения.','/user/credentials',NULL,'exp:25:2027-02-19:90',NULL,'2026-11-21 18:23:18.578',NULL),(148,1,'EXPIRY','YELLOW','Фомин Артём Валерьевич: «Допуск к работам на высоте» заканчивается через 90 дн.','Действительно до 19.02.2027.','/admin/users/6',NULL,'exp:25:2027-02-19:90:a1',NULL,'2026-11-21 18:23:18.578',NULL),(149,3,'ORGANIZATION',NULL,'Изменение назначения','Для сотрудника Беляев Роман Сергеевич создано новое назначение: fglffksg;lsfkg;lskfd',NULL,NULL,'org:58de3d34-8c10-49b4-833d-e6803c026fce:3',NULL,'2026-11-21 18:26:42.946',NULL);
/*!40000 ALTER TABLE `Notification` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `OrganizationChange`
--

DROP TABLE IF EXISTS `OrganizationChange`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `OrganizationChange` (
  `id` int NOT NULL AUTO_INCREMENT,
  `employeeId` int NOT NULL,
  `actorId` int DEFAULT NULL,
  `action` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `previous` json DEFAULT NULL,
  `next` json DEFAULT NULL,
  `reason` text COLLATE utf8mb4_unicode_ci,
  `operationId` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `OrganizationChange_employeeId_createdAt_idx` (`employeeId`,`createdAt`),
  KEY `OrganizationChange_actorId_createdAt_idx` (`actorId`,`createdAt`),
  KEY `OrganizationChange_operationId_idx` (`operationId`),
  CONSTRAINT `OrganizationChange_actorId_fkey` FOREIGN KEY (`actorId`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `OrganizationChange_employeeId_fkey` FOREIGN KEY (`employeeId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `OrganizationChange`
--

LOCK TABLES `OrganizationChange` WRITE;
/*!40000 ALTER TABLE `OrganizationChange` DISABLE KEYS */;
INSERT INTO `OrganizationChange` VALUES (1,3,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 11, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": null, \"managerId\": null, \"positionId\": 11, \"supervisorEmployeeId\": null}','Демо-назначение TRS Core','477b4f12-c24c-4640-ade5-1fb4a19846ae','2026-11-13 08:32:57.272'),(2,4,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 1, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','Демо-назначение TRS Core','1f03f74a-126a-47f2-a144-0320bbf6e73b','2026-11-13 08:32:57.494'),(3,5,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 2, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','Демо-назначение TRS Core','256c9a27-ea05-48a4-b6f1-8fe24f7b5ee6','2026-11-13 08:32:57.728'),(4,6,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 3, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','Демо-назначение TRS Core','e4b60ef9-ae35-4bc0-9ea2-186d641b0704','2026-11-13 08:32:57.961'),(5,7,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 4, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','Демо-назначение TRS Core','ab501076-1e66-40a5-8151-d716e64f979d','2026-11-13 08:32:58.226'),(6,8,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 5, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','Демо-назначение TRS Core','8da55a30-5479-4979-8a58-5030d51583db','2026-11-13 08:32:58.499'),(7,9,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 17, \"supervisorEmployeeId\": 4}','Демо-назначение TRS Core','f7b06d4d-1e5e-473d-b20d-688751b0fe90','2026-11-13 08:32:58.846'),(8,10,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 17, \"supervisorEmployeeId\": 5}','Демо-назначение TRS Core','4650ca77-1738-4c0c-a0cf-8ccb04849751','2026-11-13 08:32:59.171'),(9,11,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 17, \"supervisorEmployeeId\": 6}','Демо-назначение TRS Core','eb5b20ff-d95f-4575-a0f7-25dfd12f90af','2026-11-13 08:32:59.481'),(10,12,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 17, \"supervisorEmployeeId\": 7}','Демо-назначение TRS Core','6117d8bc-037c-418e-a977-79ca8d3d8ca7','2026-11-13 08:32:59.813'),(11,13,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 17, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 17, \"supervisorEmployeeId\": 8}','Демо-назначение TRS Core','487cd18d-077b-46ec-b9d3-5995c3891874','2026-11-13 08:33:00.177'),(12,14,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','56f808ce-fdfe-4cb0-8b6c-26202a2ae1ec','2026-11-13 08:33:00.487'),(13,15,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','dd0e4dad-a307-4ee6-b31d-8e7990d8225d','2026-11-13 08:33:00.795'),(14,16,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','b9db7fc3-40ba-4b93-a212-1435af44b234','2026-11-13 08:33:01.106'),(15,17,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','e7631e62-c474-4850-8b37-944fe7b82b75','2026-11-13 08:33:01.413'),(16,18,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','52d1c780-64bd-46ed-9b8e-5df1913d1fd3','2026-11-13 08:33:01.776'),(17,19,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','82d188d1-f06c-47f3-ae31-cc9faa85ab8c','2026-11-13 08:33:02.095'),(18,20,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','876f1afa-ed8a-4d74-b0a9-91395ce9cd68','2026-11-13 08:33:02.411'),(19,21,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','a5d36cb5-c1eb-413c-a238-441c02c07ddb','2026-11-13 08:33:02.734'),(20,22,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','ee1bb712-d236-4bb7-b85f-363cc1bc6eb9','2026-11-13 08:33:03.084'),(21,23,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 12, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 12, \"supervisorEmployeeId\": 3}','Демо-назначение TRS Core','74500a43-710d-41a0-babb-e6215bf219cd','2026-11-13 08:33:03.392'),(22,24,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 13, \"supervisorEmployeeId\": 14}','Демо-назначение TRS Core','ab0f876a-817c-440a-a73b-e22c8cd8ca6d','2026-11-13 08:33:03.706'),(23,25,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 13, \"supervisorEmployeeId\": 15}','Демо-назначение TRS Core','993748b9-0ed2-4f60-b23b-5a3f451a358a','2026-11-13 08:33:04.071'),(24,26,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 13, \"supervisorEmployeeId\": 16}','Демо-назначение TRS Core','141ce8fa-e881-46a9-bed4-32858baf3309','2026-11-13 08:33:04.382'),(25,27,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 13, \"supervisorEmployeeId\": 17}','Демо-назначение TRS Core','a0425448-0d23-46d8-aeec-8bd1119e4dd8','2026-11-13 08:33:04.738'),(26,28,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 13, \"supervisorEmployeeId\": 18}','Демо-назначение TRS Core','ca1e8733-8acf-494e-af5c-b30b783c134d','2026-11-13 08:33:05.077'),(27,29,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 13, \"supervisorEmployeeId\": 19}','Демо-назначение TRS Core','63d4aeb6-8c44-4363-84ef-9f5f57c918ec','2026-11-13 08:33:05.414'),(28,30,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 13, \"supervisorEmployeeId\": 20}','Демо-назначение TRS Core','e188c699-943c-4679-ae57-79d726dfeb6e','2026-11-13 08:33:05.754'),(29,31,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 13, \"supervisorEmployeeId\": 21}','Демо-назначение TRS Core','e14a8967-0d05-4c8b-a57e-68fb6ed499ff','2026-11-13 08:33:06.089'),(30,32,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 13, \"supervisorEmployeeId\": 22}','Демо-назначение TRS Core','c2101572-657c-480a-abc1-519891b8e832','2026-11-13 08:33:06.421'),(31,33,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 13, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 13, \"supervisorEmployeeId\": 23}','Демо-назначение TRS Core','b87db790-3e95-438e-8976-6815ead50d84','2026-11-13 08:33:06.749'),(32,34,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 18, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 18, \"supervisorEmployeeId\": 9}','Демо-назначение TRS Core','74797d04-e0e1-47eb-bd32-1438885dd20c','2026-11-13 08:33:07.047'),(33,35,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 21, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 21, \"supervisorEmployeeId\": 9}','Демо-назначение TRS Core','8767b005-c331-4385-a084-c671a90de5aa','2026-11-13 08:33:07.351'),(34,36,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 9, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 9, \"supervisorEmployeeId\": 9}','Демо-назначение TRS Core','a4ee5cef-8cf9-4106-bb66-2474ecbd42cb','2026-11-13 08:33:07.706'),(35,37,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 25, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 25, \"supervisorEmployeeId\": 24}','Демо-назначение TRS Core','5de7495f-b335-4863-b1c1-a7616ba8f621','2026-11-13 08:33:08.015'),(36,38,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 19, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 19, \"supervisorEmployeeId\": 10}','Демо-назначение TRS Core','d6b3aaf3-d362-4668-a24b-b2984f6867dd','2026-11-13 08:33:08.317'),(37,39,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 22, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 22, \"supervisorEmployeeId\": 10}','Демо-назначение TRS Core','98b58230-faa5-4ea8-a8be-ad321370a4ce','2026-11-13 08:33:08.651'),(38,40,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 10, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 10, \"supervisorEmployeeId\": 10}','Демо-назначение TRS Core','31cd0e16-e05b-4d35-af4f-b44c8ba9a88e','2026-11-13 08:33:08.997'),(39,41,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 26, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 2, \"managerId\": 5, \"positionId\": 26, \"supervisorEmployeeId\": 26}','Демо-назначение TRS Core','89ef6756-14c4-4678-abc3-d601306184eb','2026-11-13 08:33:09.300'),(40,42,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 20, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 20, \"supervisorEmployeeId\": 11}','Демо-назначение TRS Core','1579af19-8ae3-40e9-9b15-c9b4eaec613e','2026-11-13 08:33:09.602'),(41,43,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 23, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 23, \"supervisorEmployeeId\": 11}','Демо-назначение TRS Core','441ad87f-d9e7-4203-bba4-e9eae7e12c69','2026-11-13 08:33:09.910'),(42,44,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 24, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 24, \"supervisorEmployeeId\": 11}','Демо-назначение TRS Core','f104a8db-eb9e-42da-b338-976bd304427e','2026-11-13 08:33:10.230'),(43,45,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 27, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 3, \"managerId\": 6, \"positionId\": 27, \"supervisorEmployeeId\": 29}','Демо-назначение TRS Core','2b69eeb3-33ff-4a10-99a0-effe2f61213f','2026-11-13 08:33:10.528'),(44,46,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 18, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 18, \"supervisorEmployeeId\": 12}','Демо-назначение TRS Core','03cfc22e-b104-43eb-b961-55f954083af7','2026-11-13 08:33:10.863'),(45,47,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 21, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 21, \"supervisorEmployeeId\": 12}','Демо-назначение TRS Core','63720a28-6cdb-4230-a92a-7b4edc1eaf3c','2026-11-13 08:33:11.154'),(46,48,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 9, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 9, \"supervisorEmployeeId\": 12}','Демо-назначение TRS Core','fc841b30-4733-41b1-8bee-a75fb3601ad0','2026-11-13 08:33:11.490'),(47,49,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 25, \"supervisorEmployeeId\": null}','{\"track\": \"R_AND_M\", \"baseId\": 4, \"managerId\": 7, \"positionId\": 25, \"supervisorEmployeeId\": 31}','Демо-назначение TRS Core','73a70426-3875-4dd4-829d-1a93e28fe2ba','2026-11-13 08:33:11.787'),(48,50,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 19, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 19, \"supervisorEmployeeId\": 13}','Демо-назначение TRS Core','875fc5c1-5449-41ac-abc3-f72df3552ccf','2026-11-13 08:33:12.089'),(49,51,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 24, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 24, \"supervisorEmployeeId\": 13}','Демо-назначение TRS Core','6ab51af8-caf4-49ff-913b-3eca045fa0e3','2026-11-13 08:33:12.376'),(50,52,1,'employee.assign','{\"track\": \"UNASSIGNED\", \"baseId\": null, \"managerId\": null, \"positionId\": 10, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 5, \"managerId\": 8, \"positionId\": 10, \"supervisorEmployeeId\": 13}','Демо-назначение TRS Core','991ffe34-2984-47de-9d50-ad99a74ffce8','2026-11-13 08:33:12.660'),(51,9,3,'mine.coordinator.transfer','null','{\"mineId\": 1, \"coordinatorEmployeeId\": 9}',NULL,'b97dc428-f9e8-4b63-b501-fd8807145a2f','2026-11-13 12:44:38.232'),(52,9,3,'mine.coordinator.transfer','null','{\"mineId\": 2, \"coordinatorEmployeeId\": 9}',NULL,'62f11403-6963-464e-8f31-4c397e63e677','2026-11-13 12:44:53.587'),(54,4,3,'employee.transfer','{\"track\": \"TRS\", \"baseId\": 1, \"managerId\": null, \"positionId\": 15, \"supervisorEmployeeId\": null}','{\"track\": \"TRS\", \"baseId\": 1, \"managerId\": 4, \"positionId\": 15, \"supervisorEmployeeId\": null}','fglffksg;lsfkg;lskfd','58de3d34-8c10-49b4-833d-e6803c026fce','2026-11-21 18:26:42.910');
/*!40000 ALTER TABLE `OrganizationChange` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `PlannedWork`
--

DROP TABLE IF EXISTS `PlannedWork`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `PlannedWork` (
  `id` int NOT NULL AUTO_INCREMENT,
  `baseId` int NOT NULL,
  `mineId` int DEFAULT NULL,
  `clusterNumber` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `wellId` int DEFAULT NULL,
  `name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `startsAt` date NOT NULL,
  `endsAt` date NOT NULL,
  `coordinatorEmployeeId` int NOT NULL,
  `supervisorEmployeeId` int NOT NULL,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `locationType` enum('BASE','CLUSTER','WELL') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'WELL',
  `workTypeId` int DEFAULT NULL,
  `statusId` int NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  KEY `PlannedWork_baseId_startsAt_endsAt_idx` (`baseId`,`startsAt`,`endsAt`),
  KEY `PlannedWork_baseId_clusterNumber_startsAt_idx` (`baseId`,`clusterNumber`,`startsAt`),
  KEY `PlannedWork_mineId_startsAt_endsAt_idx` (`mineId`,`startsAt`,`endsAt`),
  KEY `PlannedWork_wellId_idx` (`wellId`),
  KEY `PlannedWork_coordinatorEmployeeId_idx` (`coordinatorEmployeeId`),
  KEY `PlannedWork_supervisorEmployeeId_idx` (`supervisorEmployeeId`),
  KEY `PlannedWork_createdById_fkey` (`createdById`),
  KEY `PlannedWork_workTypeId_startsAt_idx` (`workTypeId`,`startsAt`),
  KEY `PlannedWork_statusId_startsAt_idx` (`statusId`,`startsAt`),
  CONSTRAINT `PlannedWork_baseId_fkey` FOREIGN KEY (`baseId`) REFERENCES `Base` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `PlannedWork_coordinatorEmployeeId_fkey` FOREIGN KEY (`coordinatorEmployeeId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `PlannedWork_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `PlannedWork_mineId_fkey` FOREIGN KEY (`mineId`) REFERENCES `Mine` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `PlannedWork_statusId_fkey` FOREIGN KEY (`statusId`) REFERENCES `WorkStatus` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `PlannedWork_supervisorEmployeeId_fkey` FOREIGN KEY (`supervisorEmployeeId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `PlannedWork_wellId_fkey` FOREIGN KEY (`wellId`) REFERENCES `Well` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `PlannedWork_workTypeId_fkey` FOREIGN KEY (`workTypeId`) REFERENCES `WorkType` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `PlannedWork`
--

LOCK TABLES `PlannedWork` WRITE;
/*!40000 ALTER TABLE `PlannedWork` DISABLE KEYS */;
/*!40000 ALTER TABLE `PlannedWork` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `PlannedWorkEmployee`
--

DROP TABLE IF EXISTS `PlannedWorkEmployee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `PlannedWorkEmployee` (
  `plannedWorkId` int NOT NULL,
  `employeeId` int NOT NULL,
  PRIMARY KEY (`plannedWorkId`,`employeeId`),
  KEY `PlannedWorkEmployee_employeeId_plannedWorkId_idx` (`employeeId`,`plannedWorkId`),
  CONSTRAINT `PlannedWorkEmployee_employeeId_fkey` FOREIGN KEY (`employeeId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `PlannedWorkEmployee_plannedWorkId_fkey` FOREIGN KEY (`plannedWorkId`) REFERENCES `PlannedWork` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `PlannedWorkEmployee`
--

LOCK TABLES `PlannedWorkEmployee` WRITE;
/*!40000 ALTER TABLE `PlannedWorkEmployee` DISABLE KEYS */;
/*!40000 ALTER TABLE `PlannedWorkEmployee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Position`
--

DROP TABLE IF EXISTS `Position`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Position` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sortOrder` int NOT NULL DEFAULT '0',
  `isArchived` tinyint(1) NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `systemRoleId` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Position_name_key` (`name`),
  KEY `Position_systemRoleId_idx` (`systemRoleId`),
  CONSTRAINT `Position_systemRoleId_fkey` FOREIGN KEY (`systemRoleId`) REFERENCES `SystemRole` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Position`
--

LOCK TABLES `Position` WRITE;
/*!40000 ALTER TABLE `Position` DISABLE KEYS */;
INSERT INTO `Position` VALUES (1,'Координатор',1,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',3),(2,'Техник по бурению 3 категории',2,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',8),(3,'Техник по бурению 2 категории',3,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',8),(4,'Техник по бурению 1 категории',4,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',8),(5,'Инженер по бурению 3 категории',5,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',8),(6,'Инженер по бурению 2 категории',6,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',8),(7,'Инженер по бурению 1 категории',7,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',8),(8,'Инженер по бурению',8,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',8),(9,'Руководитель группы',10,0,'2026-11-13 11:12:37.404','2026-11-13 08:33:11.249',8),(10,'Старший инженер по бурению',11,0,'2026-11-13 11:12:37.404','2026-11-13 08:33:12.467',8),(11,'Старший механик',12,0,'2026-11-13 11:12:37.404','2026-11-13 08:32:57.126',4),(12,'Механик',13,0,'2026-11-13 11:12:37.404','2026-11-13 08:33:03.185',5),(13,'Мастер цеха',14,0,'2026-11-13 11:12:37.404','2026-11-13 08:33:06.535',6),(14,'Слесарь',14,0,'2026-11-13 11:12:37.404','2026-11-13 11:12:37.404',7),(15,'Менеджер БПО',1,0,'2026-11-13 11:12:37.404','2026-11-13 08:32:58.317',2),(16,'Administrator',0,0,'2026-11-13 11:12:42.033','2026-11-13 08:32:31.213',1),(17,'Координатор проекта',2,0,'2026-11-13 08:12:45.759','2026-11-13 08:32:59.918',3),(18,'Техник по бурению, категория 1',3,0,'2026-11-13 08:12:45.761','2026-11-13 08:33:10.622',8),(19,'Техник по бурению, категория 2',4,0,'2026-11-13 08:12:45.766','2026-11-13 08:33:11.887',8),(20,'Техник по бурению, категория 3',5,0,'2026-11-13 08:12:45.778','2026-11-13 08:33:09.395',8),(21,'Инженер по бурению, категория 1',6,0,'2026-11-13 08:12:45.794','2026-11-13 08:33:10.958',8),(22,'Инженер по бурению, категория 2',7,0,'2026-11-13 08:12:45.801','2026-11-13 08:33:08.413',8),(23,'Инженер по бурению, категория 3',8,0,'2026-11-13 08:12:45.804','2026-11-13 08:33:09.700',8),(24,'Инженер по бурению, без категории',9,0,'2026-11-13 08:12:45.817','2026-11-13 08:33:12.182',8),(25,'Слесарь, категория 1',15,0,'2026-11-13 08:12:45.859','2026-11-13 08:33:11.583',7),(26,'Слесарь, категория 2',16,0,'2026-11-13 08:12:45.877','2026-11-13 08:33:09.094',7),(27,'Слесарь, категория 3',17,0,'2026-11-13 08:12:45.881','2026-11-13 08:33:10.327',7);
/*!40000 ALTER TABLE `Position` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `RadarCard`
--

DROP TABLE IF EXISTS `RadarCard`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `RadarCard` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `mainInfo` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `event` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `actionsTaken` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `incidentDate` date NOT NULL,
  `requiredActions` text COLLATE utf8mb4_unicode_ci,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `customerName` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `stoppedWork` tinyint(1) NOT NULL DEFAULT '0',
  `customerId` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `RadarCard_incidentDate_idx` (`incidentDate`),
  KEY `RadarCard_userId_incidentDate_idx` (`userId`,`incidentDate`),
  KEY `RadarCard_customerId_idx` (`customerId`),
  CONSTRAINT `RadarCard_customerId_fkey` FOREIGN KEY (`customerId`) REFERENCES `Customer` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `RadarCard_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `RadarCard`
--

LOCK TABLES `RadarCard` WRITE;
/*!40000 ALTER TABLE `RadarCard` DISABLE KEYS */;
/*!40000 ALTER TABLE `RadarCard` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `SchedulePeriod`
--

DROP TABLE IF EXISTS `SchedulePeriod`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `SchedulePeriod` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `type` enum('WORK','REST','VACATION','SICK_LEAVE','ABSENCE','UNDETERMINED') COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('PLANNED','IN_PROGRESS','COMPLETED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PLANNED',
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  `note` text COLLATE utf8mb4_unicode_ci,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `SchedulePeriod_userId_startDate_endDate_idx` (`userId`,`startDate`,`endDate`),
  CONSTRAINT `SchedulePeriod_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `SchedulePeriod`
--

LOCK TABLES `SchedulePeriod` WRITE;
/*!40000 ALTER TABLE `SchedulePeriod` DISABLE KEYS */;
/*!40000 ALTER TABLE `SchedulePeriod` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ScheduleTemplate`
--

DROP TABLE IF EXISTS `ScheduleTemplate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ScheduleTemplate` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `workDays` int NOT NULL,
  `restDays` int NOT NULL,
  `cycleStart` date NOT NULL,
  `validFrom` date NOT NULL,
  `validTo` date DEFAULT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `version` int NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `ScheduleTemplate_userId_validFrom_idx` (`userId`,`validFrom`),
  CONSTRAINT `ScheduleTemplate_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ScheduleTemplate`
--

LOCK TABLES `ScheduleTemplate` WRITE;
/*!40000 ALTER TABLE `ScheduleTemplate` DISABLE KEYS */;
INSERT INTO `ScheduleTemplate` VALUES (1,2,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.742','2026-11-13 08:33:12.742'),(2,3,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.775','2026-11-13 08:33:12.775'),(3,4,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.804','2026-11-13 08:33:12.804'),(4,5,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.826','2026-11-13 08:33:12.826'),(5,6,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.850','2026-11-13 08:33:12.850'),(6,7,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.876','2026-11-13 08:33:12.876'),(7,8,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.904','2026-11-13 08:33:12.904'),(8,9,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.925','2026-11-13 08:33:12.925'),(9,10,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.947','2026-11-13 08:33:12.947'),(10,11,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.972','2026-11-13 08:33:12.972'),(11,12,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:12.999','2026-11-13 08:33:12.999'),(12,13,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.023','2026-11-13 08:33:13.023'),(13,14,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.045','2026-11-13 08:33:13.045'),(14,15,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.072','2026-11-13 08:33:13.072'),(15,16,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.098','2026-11-13 08:33:13.098'),(16,17,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.121','2026-11-13 08:33:13.121'),(17,18,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.187','2026-11-13 08:33:13.187'),(18,19,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.214','2026-11-13 08:33:13.214'),(19,20,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.236','2026-11-13 08:33:13.236'),(20,21,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.260','2026-11-13 08:33:13.260'),(21,22,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.288','2026-11-13 08:33:13.288'),(22,23,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.321','2026-11-13 08:33:13.321'),(23,24,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.343','2026-11-13 08:33:13.343'),(24,25,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.368','2026-11-13 08:33:13.368'),(25,26,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.395','2026-11-13 08:33:13.395'),(26,27,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.418','2026-11-13 08:33:13.418'),(27,28,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.440','2026-11-13 08:33:13.440'),(28,29,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.465','2026-11-13 08:33:13.465'),(29,30,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.492','2026-11-13 08:33:13.492'),(30,31,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.516','2026-11-13 08:33:13.516'),(31,32,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.538','2026-11-13 08:33:13.538'),(32,33,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.562','2026-11-13 08:33:13.562'),(33,34,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.588','2026-11-13 08:33:13.588'),(34,35,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.613','2026-11-13 08:33:13.613'),(35,36,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.634','2026-11-13 08:33:13.634'),(36,37,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.658','2026-11-13 08:33:13.658'),(37,38,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.685','2026-11-13 08:33:13.685'),(38,39,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.711','2026-11-13 08:33:13.711'),(39,40,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.733','2026-11-13 08:33:13.733'),(40,41,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.757','2026-11-13 08:33:13.757'),(41,42,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.782','2026-11-13 08:33:13.782'),(42,43,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.808','2026-11-13 08:33:13.808'),(43,44,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.829','2026-11-13 08:33:13.829'),(44,45,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.853','2026-11-13 08:33:13.853'),(45,46,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.879','2026-11-13 08:33:13.879'),(46,47,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.905','2026-11-13 08:33:13.905'),(47,48,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.929','2026-11-13 08:33:13.929'),(48,49,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.955','2026-11-13 08:33:13.955'),(49,50,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:13.984','2026-11-13 08:33:13.984'),(50,51,'Вахта 14/14',14,14,'2026-11-13','2026-11-13',NULL,1,1,'2026-11-13 08:33:14.010','2026-11-13 08:33:14.010');
/*!40000 ALTER TABLE `ScheduleTemplate` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Setting`
--

DROP TABLE IF EXISTS `Setting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Setting` (
  `key` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Setting`
--

LOCK TABLES `Setting` WRITE;
/*!40000 ALTER TABLE `Setting` DISABLE KEYS */;
INSERT INTO `Setting` VALUES ('adminDigestDate','2026-11-21');
/*!40000 ALTER TABLE `Setting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `SystemRole`
--

DROP TABLE IF EXISTS `SystemRole`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `SystemRole` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `SystemRole_code_key` (`code`),
  KEY `SystemRole_isActive_code_idx` (`isActive`,`code`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `SystemRole`
--

LOCK TABLES `SystemRole` WRITE;
/*!40000 ALTER TABLE `SystemRole` DISABLE KEYS */;
INSERT INTO `SystemRole` VALUES (1,'ADMIN','Администратор',1,'2026-11-13 11:12:37.361','2026-11-13 08:32:30.798','Полный административный доступ.'),(2,'MANAGER','Менеджер',1,'2026-11-13 11:12:37.361','2026-11-13 08:32:30.792','Управление назначениями и работами в своей базе.'),(3,'COORDINATOR','Координатор',1,'2026-11-13 11:12:37.361','2026-11-13 08:32:30.795','Координация назначенных месторождений и команды.'),(4,'SENIOR_MECHANIC','Старший механик',1,'2026-11-13 11:12:37.361','2026-11-13 08:32:30.817','Межбазовое руководство механиками.'),(5,'MECHANIC','Механик',1,'2026-11-13 11:12:37.361','2026-11-13 08:32:30.842','Работа в техническом подразделении.'),(6,'SHOP_FOREMAN','Мастер цеха',1,'2026-11-13 11:12:37.361','2026-11-13 08:32:30.866','Руководство цеховой командой.'),(7,'SHOP_EMPLOYEE','Сотрудник цеха',1,'2026-11-13 11:12:37.361','2026-11-13 08:32:30.869','Работа в цеховом подразделении.'),(8,'EMPLOYEE','Сотрудник',1,'2026-11-13 11:12:37.361','2026-11-13 08:32:30.876','Базовый доступ сотрудника без управленческих разрешений.');
/*!40000 ALTER TABLE `SystemRole` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `User`
--

DROP TABLE IF EXISTS `User`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `User` (
  `id` int NOT NULL AUTO_INCREMENT,
  `fullName` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `login` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `passwordHash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `isDeleted` tinyint(1) NOT NULL DEFAULT '0',
  `mustChangePassword` tinyint(1) NOT NULL DEFAULT '1',
  `tokenVersion` int NOT NULL DEFAULT '0',
  `uiSettings` json DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `positionId` int DEFAULT NULL,
  `photoFile` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `photoMime` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `User_login_key` (`login`),
  KEY `User_positionId_fkey` (`positionId`),
  CONSTRAINT `User_positionId_fkey` FOREIGN KEY (`positionId`) REFERENCES `Position` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `User`
--

LOCK TABLES `User` WRITE;
/*!40000 ALTER TABLE `User` DISABLE KEYS */;
INSERT INTO `User` VALUES (1,'Administrator','admin','scrypt$16384$8$1$pcGXdxVgtUjxlzfIU52OIQ==$6EWow5X/7LXTUA3m5smqfsoAcdSTZ0smpcM7fGe0I3mbuXuENT6qbMi4GLmzdoEfA3jlXJ3jHTTkzLeDlmPHVw==','+7 (900) 100-00-01','admin@trs-core.local',1,0,0,1,'{\"credentialsView\": \"table\"}','2026-11-13 08:12:46.042','2026-11-19 15:24:31.383',16,NULL,NULL),(2,'Андреев Максим Игоревич','bpo_senior_mech','scrypt$16384$8$1$2pfPrD42V1GE/ScIp8jXyg==$4jdvqDP9IODgvYgAws6Qzwqc3USP+vfOgDYsJ3kV4CQ7h7Ht5rAZq2uzr7w+8TcHWWPPfEIc2TkDoWCj7bEIUg==','+7 (900) 101-21-11','bpo_senior_mech@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:40.019','2026-11-13 08:32:40.256',11,NULL,NULL),(3,'Беляев Роман Сергеевич','bpo_nzv_mgr','scrypt$16384$8$1$kilrStS1vZsytQ5w2gQpEQ==$akpbz8fsYjs2m3MCjN3ytTE10AemiUyjEhGUS0MV+3S43iEFfSrLbKH7GGKCYrm1NQkr7GRnnU1vSESheRABrQ==','+7 (900) 102-22-12','bpo_nzv_mgr@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:40.457','2026-11-13 08:32:40.632',15,NULL,NULL),(4,'Зайцев Никита Алексеевич','bpo_astr_mgr','scrypt$16384$8$1$b1EBmg+kgJqd5tzVSiJ4cA==$i8CMVjDvlpG4XbhJ9rt/xkX2AItJzBbgDfVj1wnm2xEp5Q0Y8rCgBIEj7g16hOpzN3oaQwqrC+58lNQ/bz2ioA==','+7 (900) 108-28-18','bpo_astr_mgr@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:40.810','2026-11-13 08:32:40.982',15,NULL,NULL),(5,'Орлов Матвей Константинович','bpo_usi_mgr','scrypt$16384$8$1$0ADUcsHar4dT0rnyREDKiA==$tw72fERU2n3s2pn22jQerl7K27eo30t4SGzbPHFz0Cwh42idL1uo6qjZVX1DSLFekbEpjxGehYFbMeJksXY0Zw==','+7 (900) 114-34-24','bpo_usi_mgr@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:41.159','2026-11-13 08:32:41.324',15,NULL,NULL),(6,'Фомин Артём Валерьевич','bpo_nur_mgr','scrypt$16384$8$1$c/a8uociwjzPAI0YEdd0CQ==$t4eEcjU1PY5orYFNPIwynNgl2HtG9qndr1WYjhG4oG4VXlo8Sp/Invzwlay7WcmsnHC43a7WfLUhICq7m1aYgg==','+7 (900) 120-40-30','bpo_nur_mgr@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:41.493','2026-11-13 08:32:41.655',15,NULL,NULL),(7,'Юдин Михаил Евгеньевич','bpo_ysh_mgr','scrypt$16384$8$1$6QaziqBFrnh2W1ELQVOS3A==$dY718w0DPFZCDyX2jMYVatHnjxHmRpwlp9nY8+HNS/e31HGtrZVoaRzIZz0bgyDY1BAYwNkL3WE8JGhyHgeJtQ==','+7 (900) 126-46-36','bpo_ysh_mgr@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:41.824','2026-11-13 08:32:41.983',15,NULL,NULL),(8,'Воробьёв Кирилл Андреевич','bpo_nzv_coord','scrypt$16384$8$1$v9IBZWniVyLNpVdvC2hlTA==$+kXHXIt+760NqWANgukrhQHRsuPbkeu2MpziTj1qQjYVALfJyls0siRkPmxJpEpqoVm63goIHj0IOFvUM2AxFw==','+7 (900) 103-23-13','bpo_nzv_coord@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:42.153','2026-11-13 08:32:42.318',17,NULL,NULL),(9,'Ильин Михаил Романович','bpo_astr_coord','scrypt$16384$8$1$o2+LCH0zzbwENxCHsdY2cQ==$p6wNGH9Xa7OhCeHDuCTFfPzeM8q8BAluId7DfuZEq499O0E4d/AjnwkZhvT4pDNrBd8wqbor4Z0Ts70cbnDvPA==','+7 (900) 109-29-19','bpo_astr_coord@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:42.491','2026-11-13 08:32:42.667',17,NULL,NULL),(10,'Павлов Андрей Аркадьевич','bpo_usi_coord','scrypt$16384$8$1$UZ9GLG8Fozjabwdc+L6I8g==$SNEYrkP/z4WHd+zx33EnuDGoJeVTVgumyrGTOGWKfDegeqf1C2bxJHwGisITLV8ALgzGhMiVi+SiJdZHBkYL/w==','+7 (900) 115-35-25','bpo_usi_coord@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:42.844','2026-11-13 08:32:43.006',17,NULL,NULL),(11,'Харитонов Игорь Петрович','bpo_nur_coord','scrypt$16384$8$1$pD3C9efjjva0ZoylwD4z3w==$Yd6VuGEXxSavK/ZyaJ47zJhZJYeRAx1Co8WEEpyPPNYBOo3voUMH4J+GdruoGA9sBRum4L7ZYWyZumBMxqJzQA==','+7 (900) 121-41-31','bpo_nur_coord@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:43.175','2026-11-13 08:32:43.371',17,NULL,NULL),(12,'Яковлев Кирилл Владимирович','bpo_ysh_coord','scrypt$16384$8$1$0hv0wUytsxY+kkzvTSxchA==$nbnkX1+tuzEVLS8cDRyyEZz/g6gfymPmIFqnB+FLdGV9LI6PXAKKEMaGFLE84oDxWtda8UI9ZDHbEXl9O9LhDA==','+7 (900) 127-47-37','bpo_ysh_coord@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:43.537','2026-11-13 08:32:43.700',17,NULL,NULL),(13,'Гаврилов Денис Павлович','bpo_nzv_mech_1','scrypt$16384$8$1$B6BCxtlCsPhDICWHnsYBqQ==$2brcx09JX7n/Brl2jfUxu8E8vujbCtx/B7Qm6/sGI0y/XT1apDM+w5FZZHEbzkJFA8FnT/AwX9mYK5rV5RBOCg==','+7 (900) 104-24-14','bpo_nzv_mech_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:43.864','2026-11-13 08:32:44.023',12,NULL,NULL),(14,'Егоров Илья Максимович','bpo_nzv_mech_2','scrypt$16384$8$1$pGzup7K5ZjgVJHTXaUv2Uw==$SFNXOWId5+Q5fqI0sz255HFNxokGwITyHrmeTmT3Yh5Tqh3EBhIR9KhUnfMpl+4y0vUaZSNgHABixKPMlUW0sg==','+7 (900) 106-26-16','bpo_nzv_mech_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:44.191','2026-11-13 08:32:44.347',12,NULL,NULL),(15,'Козлов Егор Владимирович','bpo_astr_mech_1','scrypt$16384$8$1$NObW3skJGBQ4J5bViSbDPA==$THUKiFxPU0QAWyUcmqvxUaJEtwi9pnXb/l/03XKoGzLwHEUDU8Dz2C88163z65Kl7qJOxDurXNU1OiLVwE7/dQ==','+7 (900) 110-30-20','bpo_astr_mech_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:44.532','2026-11-13 08:32:44.696',12,NULL,NULL),(16,'Макаров Тимофей Ильич','bpo_astr_mech_2','scrypt$16384$8$1$0PavzmiQbGdUefQOJnQcaQ==$i2GBjDqn57Y5CDPgaf/LKQp/ECi1zaqMUdeMJ2yG6i3CI+9Yd9Rh7jZRuiruNFm62D1M24adv8N+7U/cmhnsHA==','+7 (900) 112-32-22','bpo_astr_mech_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:44.880','2026-11-13 08:32:45.047',12,NULL,NULL),(17,'Романов Сергей Викторович','bpo_usi_mech_1','scrypt$16384$8$1$l3gMwRigRU52emZCI0WYSw==$oIt6Fh+y+KiMGMi53oQx2KR7Ho5VWLoMi/wxw8m1iQXLjflqZ/52vgM8pnSSljKvU67IM1C2AKGzOmNpJLkHNw==','+7 (900) 116-36-26','bpo_usi_mech_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:45.216','2026-11-13 08:32:45.362',12,NULL,NULL),(18,'Тихонов Евгений Олегович','bpo_usi_mech_2','scrypt$16384$8$1$0RgdzU/L+EfX1NGsSaSmbg==$svNsUICA+0yeGydePFl0Ga2IDXVrMjDONFnPqIVnXU0yq+WRUDswf6fCJxpK67tOB0+8BTbD6w8yC5grzne3MQ==','+7 (900) 118-38-28','bpo_usi_mech_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:45.549','2026-11-13 08:32:45.702',12,NULL,NULL),(19,'Цветков Иван Сергеевич','bpo_nur_mech_1','scrypt$16384$8$1$hHBmS+EpRq3E/71jsfDJ6Q==$J7rX6kYX1HSxp0lsvps6zBj4BvRNdQ8ZxGirdT5Torig7Ho+Qim8g/0DCdLCXcPnIj3aHit4rrWmfuPHizkUAQ==','+7 (900) 122-42-32','bpo_nur_mech_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:45.867','2026-11-13 08:32:46.023',12,NULL,NULL),(20,'Шестаков Павел Ильич','bpo_nur_mech_2','scrypt$16384$8$1$LWQyjg/AoSYuZ+z3lwTQIQ==$fRbK3tCz7zpLz0ONTbOlu2t7XA2UCLYYnPWA1AtuToqw2p+qsYD13SbHedC7366d8TAZ+/eGms2rQi6dfaAALA==','+7 (900) 124-44-34','bpo_nur_mech_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:46.186','2026-11-13 08:32:46.342',12,NULL,NULL),(21,'Абрамов Роман Денисович','bpo_ysh_mech_1','scrypt$16384$8$1$VVibcMECFoDEoDKZb4BcFw==$Thha1waOmlD1Q0eR0DRQeB5CMFWrHbx/e1jxG3tENBopdvpz1+2LAU9KoCHnAuKi9GouZWY1l4YEdlg/5MS/UA==','+7 (900) 128-48-38','bpo_ysh_mech_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:46.501','2026-11-13 08:32:46.655',12,NULL,NULL),(22,'Власов Тимур Олегович','bpo_ysh_mech_2','scrypt$16384$8$1$yiBLI0P1wq3n5JSVrwb8kg==$uqEr0+2vjCL+ifCSPociFSPwln2hFo2fJLYLG11YjtnS/FifPbX4GDA61YxOo8+lTrJ13jPG/6ujTXlEo03nbA==','+7 (900) 130-50-40','bpo_ysh_mech_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:46.824','2026-11-13 08:32:46.977',12,NULL,NULL),(23,'Данилов Артём Олегович','bpo_nzv_master_1','scrypt$16384$8$1$0ryh49kTo1r1L3/E4OIyog==$N1ZuPmT5dtErJUq4sgxVRQ4QjMu+ebKNuH9fARUdSHNHXEGtygIS3xlWadMz1ulqI7CrOA40qL/AkRbodsVOHA==','+7 (900) 105-25-15','bpo_nzv_master_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:47.148','2026-11-13 08:32:47.311',13,NULL,NULL),(24,'Жуков Павел Дмитриевич','bpo_nzv_master_2','scrypt$16384$8$1$RAoTlQEvhZF+p/6aFKgJEA==$3phqZdauF/XHP+NEwuJCpuio+6SK41hSP0MBPDhpFFvfhpEafv9IoyVsXhHhkGVgFdFb3zJo2958clig9h47vw==','+7 (900) 107-27-17','bpo_nzv_master_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:47.492','2026-11-13 08:32:47.645',13,NULL,NULL),(25,'Лебедев Арсений Евгеньевич','bpo_astr_master_1','scrypt$16384$8$1$ihQVXFF7B8zlb3HpGBgeOg==$FYCoaSaJQhiFSg4EL/bCwVq/MUwSIXqeBuvuVJjVSEfx1EjhBgH214CyZjHPFRst675MfbSerQGM6UcFhkLucA==','+7 (900) 111-31-21','bpo_astr_master_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:47.817','2026-11-13 08:32:47.963',13,NULL,NULL),(26,'Николаев Владислав Денисович','bpo_astr_master_2','scrypt$16384$8$1$OCPj+x6OxQuyTpMwM1rpuA==$z2m3616Fttd/7NMjh/OrKQItve+j0KZ4s8h5eWKcSJABLqGh1O4ruZqn5dQScIXZuGDwh8AlxthXCSLxQtxehQ==','+7 (900) 113-33-23','bpo_astr_master_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:48.129','2026-11-13 08:32:48.283',13,NULL,NULL),(27,'Семёнов Алексей Борисович','bpo_usi_master_1','scrypt$16384$8$1$V6rwdYmazXonpnz9X5eZWA==$srKum3+v1xGzTvTllOYLCwysuzbhuRJ8WvXpThujmapSYHVLByeFxsrNGGOl8pbrcpWNsku0iHitbMBK4D5o0Q==','+7 (900) 117-37-27','bpo_usi_master_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:48.442','2026-11-13 08:32:48.586',13,NULL,NULL),(28,'Ушаков Дмитрий Алексеевич','bpo_usi_master_2','scrypt$16384$8$1$HAx//0sBjNzzEcFNNRwxtQ==$IRIHvJ1G2vpCMduqkxbtDP2SkP63r3F8eMKcSfq7AVmjB/FScfVuaalxbPZEeI15S5P62AP0smq6BS4BfACADQ==','+7 (900) 119-39-29','bpo_usi_master_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:48.768','2026-11-13 08:32:48.923',13,NULL,NULL),(29,'Чернов Максим Андреевич','bpo_nur_master_1','scrypt$16384$8$1$p7rraW5i5GFSp2Hp4n7AYw==$PKec0aIywoaNRrpT/H5n80LnF20lfrFIlOLtjLrfjVVqu+7yXCz1R08KVGiX4OvcclJumlhIsTbO7+cwewsa0Q==','+7 (900) 123-43-33','bpo_nur_master_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:49.089','2026-11-13 08:32:49.248',13,NULL,NULL),(30,'Щербаков Никита Романович','bpo_nur_master_2','scrypt$16384$8$1$T4hJXBbe0O1nzX2bXGJ+pw==$SgwI1pf9aTxh3OonHiXVc5fFBicQBbTzkaExIUaRgBPkINLufox2dJuonNWC/kflyAPUhGavzSd5CXQQYCjczQ==','+7 (900) 125-45-35','bpo_nur_master_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:49.412','2026-11-13 08:32:49.568',13,NULL,NULL),(31,'Борисов Арсений Павлович','bpo_ysh_master_1','scrypt$16384$8$1$rMNW6TrW09KCtdYCoUzCLg==$hA/OYVRBJqAwk/attD5dm2HgStVXEd4OPv3Ii3/AP5/kjFyHG1JHn4G6Z1ZGKQ8OsUlcwohWReRJ8HFoJeM13w==','+7 (900) 129-49-39','bpo_ysh_master_1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:49.791','2026-11-13 08:32:49.957',13,NULL,NULL),(32,'Голубев Аркадий Максимович','bpo_ysh_master_2','scrypt$16384$8$1$X5+mb2k87q448NyngsvoEg==$6uAfSRiPvXm2xRqvHabz3WMH8vWVdzlWC6LHiPkEr7JChpr1g6/NN3/r5vV0mKg7WnM9x6QwwpBeNo/2VrBDwQ==','+7 (900) 131-51-41','bpo_ysh_master_2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:50.138','2026-11-13 08:32:50.305',13,NULL,NULL),(33,'Демидов Олег Сергеевич','bpo_nzv_tech1','scrypt$16384$8$1$NdJJN1wtP1kdi7NWHWi2wQ==$2j/Uc7i2R1B2ZDm0XfDYRHlksAYwJLXhJJLcVKXWWp8kooZ+ACItsHvGtMQ3ybhZagrUI0m5LbsGKD9HajWY8Q==','+7 (900) 132-52-42','bpo_nzv_tech1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:50.519','2026-11-13 08:32:50.671',18,NULL,NULL),(34,'Ершов Вадим Николаевич','bpo_nzv_eng1','scrypt$16384$8$1$sePuM/kMO+2OuD7HPTAF9A==$ZfWyZtRuBb0VBaFhao8MZWNxkgu1iVfzTLmo5b2ZLISoAI4FMP+uGz+9b+pXQ63zxJkfkOIF6EWTv9lfVH9IbA==','+7 (900) 133-53-43','bpo_nzv_eng1@trs-demo.example',0,0,0,1,'{\"credentialsView\": \"cards\"}','2026-11-13 08:32:50.859','2026-11-13 18:19:29.197',21,NULL,NULL),(35,'Жданов Игорь Алексеевич','bpo_nzv_lead','scrypt$16384$8$1$OGiASxO7Zt9RgPCjiFH+5Q==$9WnC2h3oyNLabr6m3n0zWrh7EyzjqqEs756/UYXIorIhaRyn1rNSu6geKtkTP/vmkVdiySE34PedhJgs5HEGOg==','+7 (900) 134-54-44','bpo_nzv_lead@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:51.249','2026-11-13 08:32:51.414',9,NULL,NULL),(36,'Зуев Станислав Петрович','bpo_nzv_fit1','scrypt$16384$8$1$zkihUHC9TntJUfzEvFJvTA==$P5NQmgltbaDFH4nYFYyv1BDwnHlIUgU5T2po6GCH2M+kUdhiml6hbZt+0iDPM3bX+6/+j42r7NBEG2ygvaqtuA==','+7 (900) 135-55-45','bpo_nzv_fit1@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:51.593','2026-11-13 08:32:51.769',25,NULL,NULL),(37,'Карпов Антон Викторович','bpo_astr_tech2','scrypt$16384$8$1$5GXylHgMntltaQT7VKaf2g==$RldZHeAC3fXKvKVyJsNvINt4E4cHieONwDsxAKj07f3TPc5k/FnKr7rev/tsVyuzV2Bm8kehrL6320cE13OGmQ==','+7 (900) 136-56-46','bpo_astr_tech2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:51.943','2026-11-13 08:32:52.096',19,NULL,NULL),(38,'Лазарев Юрий Дмитриевич','bpo_astr_eng2','scrypt$16384$8$1$74bUDUYDtCaPa6fNjgQy6g==$s/w9lw4pA0R0cGulhuOUTKlJheFLvlaQAOQSxr9huDy/zPPrj+REwu2jWQNUbj7enyZehBR10i8BITUARUAA5g==','+7 (900) 137-57-47','bpo_astr_eng2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:52.265','2026-11-13 08:32:52.414',22,NULL,NULL),(39,'Миронов Глеб Игоревич','bpo_astr_sreng','scrypt$16384$8$1$ZymLSl+euMIGwnlDRC7/Sg==$ME0gxWkJOM5mq2Kc+JuwfbmfnCmTOsQvEnxEUutukp8zjFp9dJeW24JS7eZRefIZhdJVuZJVE+kaCg2eE49SAw==','+7 (900) 138-58-48','bpo_astr_sreng@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:52.591','2026-11-13 08:32:52.748',10,NULL,NULL),(40,'Носов Руслан Олегович','bpo_astr_fit2','scrypt$16384$8$1$p+U24xAu/wbxXfUAStx0Xg==$Uk0hiaC9DEyQEdCqko8bzTugseJnttN9eYqTVOBsyXHi/zplj4DECDRfr6q6vj4cY5wne6szgbybnNof0zUH7w==','+7 (900) 139-59-49','bpo_astr_fit2@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:52.915','2026-11-13 08:32:53.084',26,NULL,NULL),(41,'Осипов Валерий Павлович','bpo_usi_tech3','scrypt$16384$8$1$230EHOrYzkY1fAB+PY4WvQ==$cvCU23L1ltOeMmRE3XL6nKHEfOFgBQ/PQ476JsVffZ3LdcQ4J2cKouVWg3X5McsDInQsUfQ7IbKOV07lbl8g6A==','+7 (900) 140-60-50','bpo_usi_tech3@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:53.292','2026-11-13 08:32:53.450',20,NULL,NULL),(42,'Поляков Степан Андреевич','bpo_usi_eng3','scrypt$16384$8$1$x09kg9TItgSoRRVBI0hUkg==$tN5FAxxNAG0gFWgKjFPVsh9IlaQkuhNnxwtA8yfdOGhIcPeYj+IewKxn9/7IOkJbERj4lWKkc+c/Eu5vvDUxGg==','+7 (900) 141-61-51','bpo_usi_eng3@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:53.612','2026-11-13 08:32:53.760',23,NULL,NULL),(43,'Рубцов Константин Ильич','bpo_usi_eng0','scrypt$16384$8$1$2vymrxIL4PZOd4lCHgiiAA==$HpPQVV6VPWrCYfSjy18braqMUY3L+O3s9ujPr8Up2I8AgyZUjyyP6IKAKKn2rMjRQDyoRgp87dAW3J+4+yz9HQ==','+7 (900) 142-62-52','bpo_usi_eng0@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:53.921','2026-11-13 08:32:54.079',24,NULL,NULL),(44,'Савельев Денис Романович','bpo_usi_fit3','scrypt$16384$8$1$/XRUXeDfOQngaFGznXjviQ==$DGCiYQz3isdZ6I8HML5IuDKPqmUU8f6BWLr4uUvjwF2b+x2hFN8PxGE0dvK+ubltbJcc2HF3UhLIxC53Jg+yCw==','+7 (900) 143-63-53','bpo_usi_fit3@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:54.256','2026-11-13 08:32:54.417',27,NULL,NULL),(45,'Трофимов Артём Евгеньевич','bpo_nur_tech1b','scrypt$16384$8$1$4ubUcM1K8WHU7NN8oRjy6Q==$IeLYwmya0Qcjo1cK9Cci1iI8KmHZEhrwuiNzYLgw0wkOs8N+WKF8YPsPbEzhmvD9DrJGQXAGZ/BOPgUQOOIdUg==','+7 (900) 144-64-54','bpo_nur_tech1b@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:54.590','2026-11-13 08:32:54.754',18,NULL,NULL),(46,'Ульянов Пётр Максимович','bpo_nur_eng1b','scrypt$16384$8$1$/WPUJuKvj5Y9JRcXwoacxA==$SBPSppY7kFZ8xZWP6D4vTqMm5XTunCz1t51fYo+57Uh/UgaZWn58dlWL3jTSIy+em8QNH3HKxbJD/WZPkflVKw==','+7 (900) 145-65-55','bpo_nur_eng1b@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:54.974','2026-11-13 08:32:55.127',21,NULL,NULL),(47,'Фёдоров Илья Сергеевич','bpo_nur_leadb','scrypt$16384$8$1$66e8zprAj7yPZCDWUZZTGA==$309XwKUgzBhYdAvqojKvxKH5HpYsyHC0kGPayYFOtJHY7XH+sbxCFU+G9gBNsPm3s9Fu+W6ozfDbk2mVQUuUQg==','+7 (900) 146-66-56','bpo_nur_leadb@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:55.293','2026-11-13 08:32:55.479',9,NULL,NULL),(48,'Хохлов Андрей Никитич','bpo_nur_fit1b','scrypt$16384$8$1$KkXuhMUj+qTsvJmMQ3fh1Q==$4c4jmIUjTfAAU6tsM2RB8AcWwJOpfvydRFGSIwqcJ+NK0pS850PlbtJyawOGj+aG5wHSDvJdILfVm+RkLXDAXQ==','+7 (900) 147-67-57','bpo_nur_fit1b@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:55.657','2026-11-13 08:32:55.801',25,NULL,NULL),(49,'Цыганов Максим Олегович','bpo_ysh_tech2b','scrypt$16384$8$1$Pd3VwEZCc0W3Tldj1qmBzw==$rQoRjeESWZvwqp4qaB3OfKpdqo33jaGcUWhoJUARymINhN11z4XaggYtFo5X21/9T8jCkkPfZJlkVxbyaM55Kw==','+7 (900) 148-68-58','bpo_ysh_tech2b@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:55.968','2026-11-13 08:32:56.121',19,NULL,NULL),(50,'Шubin Виктор Павлович','bpo_ysh_eng0b','scrypt$16384$8$1$2ttCU4VJuhBgyaGJlP8BHw==$aMfFsX30rrzb3PP7rMS7oJGIPE352jnm5kNd/BoL42k+rnVvwDUpUAgHoX8EobxdrjUVnqLNjIkO22D+3JBUNA==','+7 (900) 149-69-59','bpo_ysh_eng0b@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:56.283','2026-11-13 08:32:56.435',24,NULL,NULL),(51,'Яшин Алексей Дмитриевич','bpo_ysh_srengb','scrypt$16384$8$1$72UfhKXSV9HFH3Pkqx4+Tw==$OT2qUi8oms3NKjwVOTyGr4dUGgSnAm1zw9/4lBxwCq4Ck64lKP1IOyYJn0F7RU1nBxp0wrKUCVWGxBjBm8JB6g==','+7 (900) 150-70-60','bpo_ysh_srengb@trs-demo.example',1,0,0,0,NULL,'2026-11-13 08:32:56.633','2026-11-13 08:32:56.780',10,NULL,NULL);
/*!40000 ALTER TABLE `User` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `UserCredential`
--

DROP TABLE IF EXISTS `UserCredential`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `UserCredential` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `credentialId` int NOT NULL,
  `number` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issueDate` date DEFAULT NULL,
  `expiryDate` date DEFAULT NULL,
  `comment` text COLLATE utf8mb4_unicode_ci,
  `isMarkedForDeletion` tinyint(1) NOT NULL DEFAULT '0',
  `updatedById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `photoFile` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `photoMime` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UserCredential_userId_credentialId_key` (`userId`,`credentialId`),
  KEY `UserCredential_expiryDate_idx` (`expiryDate`),
  KEY `UserCredential_credentialId_fkey` (`credentialId`),
  KEY `UserCredential_updatedById_fkey` (`updatedById`),
  CONSTRAINT `UserCredential_credentialId_fkey` FOREIGN KEY (`credentialId`) REFERENCES `Credential` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `UserCredential_updatedById_fkey` FOREIGN KEY (`updatedById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `UserCredential_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=251 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `UserCredential`
--

LOCK TABLES `UserCredential` WRITE;
/*!40000 ALTER TABLE `UserCredential` DISABLE KEYS */;
INSERT INTO `UserCredential` VALUES (1,2,1,'УД-2026-1000','2023-12-13','2026-12-13',NULL,0,1,'2026-11-13 08:32:40.173','2026-11-13 08:33:16.377',NULL,NULL),(2,2,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.173','2026-11-13 08:32:40.173',NULL,NULL),(3,2,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.173','2026-11-13 08:32:40.173',NULL,NULL),(4,2,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.173','2026-11-13 08:32:40.173',NULL,NULL),(5,2,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.173','2026-11-13 08:32:40.173',NULL,NULL),(6,3,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.571','2026-11-13 08:32:40.571',NULL,NULL),(7,3,2,'УД-2026-1001','2025-12-30','2026-12-30',NULL,0,1,'2026-11-13 08:32:40.571','2026-11-13 08:33:16.622',NULL,NULL),(8,3,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.571','2026-11-13 08:32:40.571',NULL,NULL),(9,3,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.571','2026-11-13 08:32:40.571',NULL,NULL),(10,3,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.571','2026-11-13 08:32:40.571',NULL,NULL),(11,4,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.920','2026-11-13 08:32:40.920',NULL,NULL),(12,4,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.920','2026-11-13 08:32:40.920',NULL,NULL),(13,4,3,'УД-2026-1002','2024-01-16','2027-01-16',NULL,0,1,'2026-11-13 08:32:40.920','2026-11-13 08:33:16.875',NULL,NULL),(14,4,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.920','2026-11-13 08:32:40.920',NULL,NULL),(15,4,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:40.920','2026-11-13 08:32:40.920',NULL,NULL),(16,5,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.267','2026-11-13 08:32:41.267',NULL,NULL),(17,5,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.267','2026-11-13 08:32:41.267',NULL,NULL),(18,5,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.267','2026-11-13 08:32:41.267',NULL,NULL),(19,5,4,'УД-2026-1003','2026-02-02','2027-02-02',NULL,0,1,'2026-11-13 08:32:41.267','2026-11-13 08:33:17.122',NULL,NULL),(20,5,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.267','2026-11-13 08:32:41.267',NULL,NULL),(21,6,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.602','2026-11-13 08:32:41.602',NULL,NULL),(22,6,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.602','2026-11-13 08:32:41.602',NULL,NULL),(23,6,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.602','2026-11-13 08:32:41.602',NULL,NULL),(24,6,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.602','2026-11-13 08:32:41.602',NULL,NULL),(25,6,5,'УД-2026-1004','2026-02-19','2027-02-19',NULL,0,1,'2026-11-13 08:32:41.602','2026-11-13 08:33:17.349',NULL,NULL),(26,7,1,'УД-2026-1005','2024-03-08','2027-03-08',NULL,0,1,'2026-11-13 08:32:41.928','2026-11-13 08:33:17.547',NULL,NULL),(27,7,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.928','2026-11-13 08:32:41.928',NULL,NULL),(28,7,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.928','2026-11-13 08:32:41.928',NULL,NULL),(29,7,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.928','2026-11-13 08:32:41.928',NULL,NULL),(30,7,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:41.928','2026-11-13 08:32:41.928',NULL,NULL),(31,8,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.261','2026-11-13 08:32:42.261',NULL,NULL),(32,8,2,'УД-2026-1006','2026-03-25','2027-03-25',NULL,0,1,'2026-11-13 08:32:42.261','2026-11-13 08:33:17.758',NULL,NULL),(33,8,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.261','2026-11-13 08:32:42.261',NULL,NULL),(34,8,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.261','2026-11-13 08:32:42.261',NULL,NULL),(35,8,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.261','2026-11-13 08:32:42.261',NULL,NULL),(36,9,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.602','2026-11-13 08:32:42.602',NULL,NULL),(37,9,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.602','2026-11-13 08:32:42.602',NULL,NULL),(38,9,3,'УД-2026-1007','2024-04-11','2027-04-11',NULL,0,1,'2026-11-13 08:32:42.602','2026-11-13 08:33:17.962',NULL,NULL),(39,9,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.602','2026-11-13 08:32:42.602',NULL,NULL),(40,9,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.602','2026-11-13 08:32:42.602',NULL,NULL),(41,10,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.949','2026-11-13 08:32:42.949',NULL,NULL),(42,10,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.949','2026-11-13 08:32:42.949',NULL,NULL),(43,10,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.949','2026-11-13 08:32:42.949',NULL,NULL),(44,10,4,'УД-2026-1008','2026-04-28','2027-04-28',NULL,0,1,'2026-11-13 08:32:42.949','2026-11-13 08:33:18.170',NULL,NULL),(45,10,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:42.949','2026-11-13 08:32:42.949',NULL,NULL),(46,11,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.317','2026-11-13 08:32:43.317',NULL,NULL),(47,11,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.317','2026-11-13 08:32:43.317',NULL,NULL),(48,11,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.317','2026-11-13 08:32:43.317',NULL,NULL),(49,11,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.317','2026-11-13 08:32:43.317',NULL,NULL),(50,11,5,'УД-2026-1009','2026-05-15','2027-05-15',NULL,0,1,'2026-11-13 08:32:43.317','2026-11-13 08:33:18.371',NULL,NULL),(51,12,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.644','2026-11-13 08:32:43.644',NULL,NULL),(52,12,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.644','2026-11-13 08:32:43.644',NULL,NULL),(53,12,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.644','2026-11-13 08:32:43.644',NULL,NULL),(54,12,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.644','2026-11-13 08:32:43.644',NULL,NULL),(55,12,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.644','2026-11-13 08:32:43.644',NULL,NULL),(56,13,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.967','2026-11-13 08:32:43.967',NULL,NULL),(57,13,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.967','2026-11-13 08:32:43.967',NULL,NULL),(58,13,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.967','2026-11-13 08:32:43.967',NULL,NULL),(59,13,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.967','2026-11-13 08:32:43.967',NULL,NULL),(60,13,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:43.967','2026-11-13 08:32:43.967',NULL,NULL),(61,14,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.292','2026-11-13 08:32:44.292',NULL,NULL),(62,14,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.292','2026-11-13 08:32:44.292',NULL,NULL),(63,14,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.292','2026-11-13 08:32:44.292',NULL,NULL),(64,14,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.292','2026-11-13 08:32:44.292',NULL,NULL),(65,14,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.292','2026-11-13 08:32:44.292',NULL,NULL),(66,15,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.637','2026-11-13 08:32:44.637',NULL,NULL),(67,15,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.637','2026-11-13 08:32:44.637',NULL,NULL),(68,15,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.637','2026-11-13 08:32:44.637',NULL,NULL),(69,15,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.637','2026-11-13 08:32:44.637',NULL,NULL),(70,15,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.637','2026-11-13 08:32:44.637',NULL,NULL),(71,16,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.990','2026-11-13 08:32:44.990',NULL,NULL),(72,16,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.990','2026-11-13 08:32:44.990',NULL,NULL),(73,16,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.990','2026-11-13 08:32:44.990',NULL,NULL),(74,16,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.990','2026-11-13 08:32:44.990',NULL,NULL),(75,16,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:44.990','2026-11-13 08:32:44.990',NULL,NULL),(76,17,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.313','2026-11-13 08:32:45.313',NULL,NULL),(77,17,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.313','2026-11-13 08:32:45.313',NULL,NULL),(78,17,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.313','2026-11-13 08:32:45.313',NULL,NULL),(79,17,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.313','2026-11-13 08:32:45.313',NULL,NULL),(80,17,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.313','2026-11-13 08:32:45.313',NULL,NULL),(81,18,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.649','2026-11-13 08:32:45.649',NULL,NULL),(82,18,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.649','2026-11-13 08:32:45.649',NULL,NULL),(83,18,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.649','2026-11-13 08:32:45.649',NULL,NULL),(84,18,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.649','2026-11-13 08:32:45.649',NULL,NULL),(85,18,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.649','2026-11-13 08:32:45.649',NULL,NULL),(86,19,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.966','2026-11-13 08:32:45.966',NULL,NULL),(87,19,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.966','2026-11-13 08:32:45.966',NULL,NULL),(88,19,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.966','2026-11-13 08:32:45.966',NULL,NULL),(89,19,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.966','2026-11-13 08:32:45.966',NULL,NULL),(90,19,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:45.966','2026-11-13 08:32:45.966',NULL,NULL),(91,20,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.288','2026-11-13 08:32:46.288',NULL,NULL),(92,20,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.288','2026-11-13 08:32:46.288',NULL,NULL),(93,20,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.288','2026-11-13 08:32:46.288',NULL,NULL),(94,20,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.288','2026-11-13 08:32:46.288',NULL,NULL),(95,20,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.288','2026-11-13 08:32:46.288',NULL,NULL),(96,21,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.603','2026-11-13 08:32:46.603',NULL,NULL),(97,21,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.603','2026-11-13 08:32:46.603',NULL,NULL),(98,21,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.603','2026-11-13 08:32:46.603',NULL,NULL),(99,21,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.603','2026-11-13 08:32:46.603',NULL,NULL),(100,21,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.603','2026-11-13 08:32:46.603',NULL,NULL),(101,22,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.929','2026-11-13 08:32:46.929',NULL,NULL),(102,22,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.929','2026-11-13 08:32:46.929',NULL,NULL),(103,22,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.929','2026-11-13 08:32:46.929',NULL,NULL),(104,22,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.929','2026-11-13 08:32:46.929',NULL,NULL),(105,22,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:46.929','2026-11-13 08:32:46.929',NULL,NULL),(106,23,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.252','2026-11-13 08:32:47.252',NULL,NULL),(107,23,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.252','2026-11-13 08:32:47.252',NULL,NULL),(108,23,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.252','2026-11-13 08:32:47.252',NULL,NULL),(109,23,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.252','2026-11-13 08:32:47.252',NULL,NULL),(110,23,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.252','2026-11-13 08:32:47.252',NULL,NULL),(111,24,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.591','2026-11-13 08:32:47.591',NULL,NULL),(112,24,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.591','2026-11-13 08:32:47.591',NULL,NULL),(113,24,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.591','2026-11-13 08:32:47.591',NULL,NULL),(114,24,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.591','2026-11-13 08:32:47.591',NULL,NULL),(115,24,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.591','2026-11-13 08:32:47.591',NULL,NULL),(116,25,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.914','2026-11-13 08:32:47.914',NULL,NULL),(117,25,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.914','2026-11-13 08:32:47.914',NULL,NULL),(118,25,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.914','2026-11-13 08:32:47.914',NULL,NULL),(119,25,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.914','2026-11-13 08:32:47.914',NULL,NULL),(120,25,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:47.914','2026-11-13 08:32:47.914',NULL,NULL),(121,26,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.235','2026-11-13 08:32:48.235',NULL,NULL),(122,26,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.235','2026-11-13 08:32:48.235',NULL,NULL),(123,26,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.235','2026-11-13 08:32:48.235',NULL,NULL),(124,26,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.235','2026-11-13 08:32:48.235',NULL,NULL),(125,26,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.235','2026-11-13 08:32:48.235',NULL,NULL),(126,27,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.538','2026-11-13 08:32:48.538',NULL,NULL),(127,27,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.538','2026-11-13 08:32:48.538',NULL,NULL),(128,27,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.538','2026-11-13 08:32:48.538',NULL,NULL),(129,27,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.538','2026-11-13 08:32:48.538',NULL,NULL),(130,27,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.538','2026-11-13 08:32:48.538',NULL,NULL),(131,28,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.867','2026-11-13 08:32:48.867',NULL,NULL),(132,28,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.867','2026-11-13 08:32:48.867',NULL,NULL),(133,28,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.867','2026-11-13 08:32:48.867',NULL,NULL),(134,28,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.867','2026-11-13 08:32:48.867',NULL,NULL),(135,28,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:48.867','2026-11-13 08:32:48.867',NULL,NULL),(136,29,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.194','2026-11-13 08:32:49.194',NULL,NULL),(137,29,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.194','2026-11-13 08:32:49.194',NULL,NULL),(138,29,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.194','2026-11-13 08:32:49.194',NULL,NULL),(139,29,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.194','2026-11-13 08:32:49.194',NULL,NULL),(140,29,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.194','2026-11-13 08:32:49.194',NULL,NULL),(141,30,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.512','2026-11-13 08:32:49.512',NULL,NULL),(142,30,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.512','2026-11-13 08:32:49.512',NULL,NULL),(143,30,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.512','2026-11-13 08:32:49.512',NULL,NULL),(144,30,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.512','2026-11-13 08:32:49.512',NULL,NULL),(145,30,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.512','2026-11-13 08:32:49.512',NULL,NULL),(146,31,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.903','2026-11-13 08:32:49.903',NULL,NULL),(147,31,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.903','2026-11-13 08:32:49.903',NULL,NULL),(148,31,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.903','2026-11-13 08:32:49.903',NULL,NULL),(149,31,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.903','2026-11-13 08:32:49.903',NULL,NULL),(150,31,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:49.903','2026-11-13 08:32:49.903',NULL,NULL),(151,32,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.245','2026-11-13 08:32:50.245',NULL,NULL),(152,32,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.245','2026-11-13 08:32:50.245',NULL,NULL),(153,32,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.245','2026-11-13 08:32:50.245',NULL,NULL),(154,32,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.245','2026-11-13 08:32:50.245',NULL,NULL),(155,32,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.245','2026-11-13 08:32:50.245',NULL,NULL),(156,33,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.621','2026-11-13 08:32:50.621',NULL,NULL),(157,33,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.621','2026-11-13 08:32:50.621',NULL,NULL),(158,33,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.621','2026-11-13 08:32:50.621',NULL,NULL),(159,33,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.621','2026-11-13 08:32:50.621',NULL,NULL),(160,33,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:50.621','2026-11-13 08:32:50.621',NULL,NULL),(161,34,1,NULL,'2026-11-04','2029-11-04',NULL,0,34,'2026-11-13 08:32:50.993','2026-11-13 18:12:28.931',NULL,NULL),(162,34,2,NULL,'2026-11-10','2027-11-10',NULL,0,34,'2026-11-13 08:32:50.993','2026-11-13 18:12:35.887',NULL,NULL),(163,34,3,NULL,'2026-11-05','2029-11-05',NULL,0,34,'2026-11-13 08:32:50.993','2026-11-13 18:12:56.232',NULL,NULL),(164,34,4,NULL,'2022-07-07','2023-07-07',NULL,0,34,'2026-11-13 08:32:50.993','2026-11-13 18:13:06.730',NULL,NULL),(165,34,5,NULL,'2026-11-04','2027-11-04',NULL,0,34,'2026-11-13 08:32:50.993','2026-11-13 18:13:13.578',NULL,NULL),(166,35,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.356','2026-11-13 08:32:51.356',NULL,NULL),(167,35,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.356','2026-11-13 08:32:51.356',NULL,NULL),(168,35,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.356','2026-11-13 08:32:51.356',NULL,NULL),(169,35,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.356','2026-11-13 08:32:51.356',NULL,NULL),(170,35,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.356','2026-11-13 08:32:51.356',NULL,NULL),(171,36,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.695','2026-11-13 08:32:51.695',NULL,NULL),(172,36,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.695','2026-11-13 08:32:51.695',NULL,NULL),(173,36,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.695','2026-11-13 08:32:51.695',NULL,NULL),(174,36,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.695','2026-11-13 08:32:51.695',NULL,NULL),(175,36,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:51.695','2026-11-13 08:32:51.695',NULL,NULL),(176,37,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.046','2026-11-13 08:32:52.046',NULL,NULL),(177,37,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.046','2026-11-13 08:32:52.046',NULL,NULL),(178,37,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.046','2026-11-13 08:32:52.046',NULL,NULL),(179,37,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.046','2026-11-13 08:32:52.046',NULL,NULL),(180,37,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.046','2026-11-13 08:32:52.046',NULL,NULL),(181,38,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.362','2026-11-13 08:32:52.362',NULL,NULL),(182,38,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.362','2026-11-13 08:32:52.362',NULL,NULL),(183,38,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.362','2026-11-13 08:32:52.362',NULL,NULL),(184,38,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.362','2026-11-13 08:32:52.362',NULL,NULL),(185,38,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.362','2026-11-13 08:32:52.362',NULL,NULL),(186,39,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.690','2026-11-13 08:32:52.690',NULL,NULL),(187,39,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.690','2026-11-13 08:32:52.690',NULL,NULL),(188,39,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.690','2026-11-13 08:32:52.690',NULL,NULL),(189,39,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.690','2026-11-13 08:32:52.690',NULL,NULL),(190,39,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:52.690','2026-11-13 08:32:52.690',NULL,NULL),(191,40,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.020','2026-11-13 08:32:53.020',NULL,NULL),(192,40,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.020','2026-11-13 08:32:53.020',NULL,NULL),(193,40,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.020','2026-11-13 08:32:53.020',NULL,NULL),(194,40,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.020','2026-11-13 08:32:53.020',NULL,NULL),(195,40,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.020','2026-11-13 08:32:53.020',NULL,NULL),(196,41,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.396','2026-11-13 08:32:53.396',NULL,NULL),(197,41,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.396','2026-11-13 08:32:53.396',NULL,NULL),(198,41,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.396','2026-11-13 08:32:53.396',NULL,NULL),(199,41,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.396','2026-11-13 08:32:53.396',NULL,NULL),(200,41,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.396','2026-11-13 08:32:53.396',NULL,NULL),(201,42,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.710','2026-11-13 08:32:53.710',NULL,NULL),(202,42,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.710','2026-11-13 08:32:53.710',NULL,NULL),(203,42,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.710','2026-11-13 08:32:53.710',NULL,NULL),(204,42,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.710','2026-11-13 08:32:53.710',NULL,NULL),(205,42,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:53.710','2026-11-13 08:32:53.710',NULL,NULL),(206,43,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.028','2026-11-13 08:32:54.028',NULL,NULL),(207,43,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.028','2026-11-13 08:32:54.028',NULL,NULL),(208,43,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.028','2026-11-13 08:32:54.028',NULL,NULL),(209,43,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.028','2026-11-13 08:32:54.028',NULL,NULL),(210,43,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.028','2026-11-13 08:32:54.028',NULL,NULL),(211,44,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.362','2026-11-13 08:32:54.362',NULL,NULL),(212,44,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.362','2026-11-13 08:32:54.362',NULL,NULL),(213,44,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.362','2026-11-13 08:32:54.362',NULL,NULL),(214,44,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.362','2026-11-13 08:32:54.362',NULL,NULL),(215,44,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.362','2026-11-13 08:32:54.362',NULL,NULL),(216,45,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.697','2026-11-13 08:32:54.697',NULL,NULL),(217,45,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.697','2026-11-13 08:32:54.697',NULL,NULL),(218,45,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.697','2026-11-13 08:32:54.697',NULL,NULL),(219,45,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.697','2026-11-13 08:32:54.697',NULL,NULL),(220,45,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:54.697','2026-11-13 08:32:54.697',NULL,NULL),(221,46,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.073','2026-11-13 08:32:55.073',NULL,NULL),(222,46,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.073','2026-11-13 08:32:55.073',NULL,NULL),(223,46,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.073','2026-11-13 08:32:55.073',NULL,NULL),(224,46,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.073','2026-11-13 08:32:55.073',NULL,NULL),(225,46,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.073','2026-11-13 08:32:55.073',NULL,NULL),(226,47,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.427','2026-11-13 08:32:55.427',NULL,NULL),(227,47,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.427','2026-11-13 08:32:55.427',NULL,NULL),(228,47,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.427','2026-11-13 08:32:55.427',NULL,NULL),(229,47,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.427','2026-11-13 08:32:55.427',NULL,NULL),(230,47,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.427','2026-11-13 08:32:55.427',NULL,NULL),(231,48,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.753','2026-11-13 08:32:55.753',NULL,NULL),(232,48,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.753','2026-11-13 08:32:55.753',NULL,NULL),(233,48,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.753','2026-11-13 08:32:55.753',NULL,NULL),(234,48,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.753','2026-11-13 08:32:55.753',NULL,NULL),(235,48,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:55.753','2026-11-13 08:32:55.753',NULL,NULL),(236,49,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.069','2026-11-13 08:32:56.069',NULL,NULL),(237,49,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.069','2026-11-13 08:32:56.069',NULL,NULL),(238,49,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.069','2026-11-13 08:32:56.069',NULL,NULL),(239,49,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.069','2026-11-13 08:32:56.069',NULL,NULL),(240,49,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.069','2026-11-13 08:32:56.069',NULL,NULL),(241,50,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.381','2026-11-13 08:32:56.381',NULL,NULL),(242,50,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.381','2026-11-13 08:32:56.381',NULL,NULL),(243,50,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.381','2026-11-13 08:32:56.381',NULL,NULL),(244,50,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.381','2026-11-13 08:32:56.381',NULL,NULL),(245,50,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.381','2026-11-13 08:32:56.381',NULL,NULL),(246,51,1,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.731','2026-11-13 08:32:56.731',NULL,NULL),(247,51,2,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.731','2026-11-13 08:32:56.731',NULL,NULL),(248,51,3,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.731','2026-11-13 08:32:56.731',NULL,NULL),(249,51,4,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.731','2026-11-13 08:32:56.731',NULL,NULL),(250,51,5,NULL,NULL,NULL,NULL,0,NULL,'2026-11-13 08:32:56.731','2026-11-13 08:32:56.731',NULL,NULL);
/*!40000 ALTER TABLE `UserCredential` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `UserSystemRole`
--

DROP TABLE IF EXISTS `UserSystemRole`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `UserSystemRole` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `systemRoleId` int NOT NULL,
  `currentUserRoleKey` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `assignedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `revokedAt` datetime(3) DEFAULT NULL,
  `assignedById` int DEFAULT NULL,
  `globalRoleKey` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UserSystemRole_currentUserRoleKey_key` (`currentUserRoleKey`),
  UNIQUE KEY `UserSystemRole_globalRoleKey_key` (`globalRoleKey`),
  KEY `UserSystemRole_systemRoleId_userId_idx` (`systemRoleId`,`userId`),
  KEY `UserSystemRole_userId_revokedAt_idx` (`userId`,`revokedAt`),
  KEY `UserSystemRole_assignedById_assignedAt_idx` (`assignedById`,`assignedAt`),
  CONSTRAINT `UserSystemRole_assignedById_fkey` FOREIGN KEY (`assignedById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `UserSystemRole_systemRoleId_fkey` FOREIGN KEY (`systemRoleId`) REFERENCES `SystemRole` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `UserSystemRole_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `UserSystemRole`
--

LOCK TABLES `UserSystemRole` WRITE;
/*!40000 ALTER TABLE `UserSystemRole` DISABLE KEYS */;
INSERT INTO `UserSystemRole` VALUES (1,1,1,'1:1','2026-11-13 08:32:31.405',NULL,NULL,NULL),(2,2,4,'2:4','2026-11-13 08:32:40.144',NULL,1,NULL),(3,3,2,'3:2','2026-11-13 08:32:40.552',NULL,1,NULL),(4,4,2,'4:2','2026-11-13 08:32:40.902',NULL,1,NULL),(5,5,2,'5:2','2026-11-13 08:32:41.249',NULL,1,NULL),(6,6,2,'6:2','2026-11-13 08:32:41.583',NULL,1,NULL),(7,7,2,'7:2','2026-11-13 08:32:41.913',NULL,1,NULL),(8,8,3,'8:3','2026-11-13 08:32:42.244',NULL,1,NULL),(9,9,3,'9:3','2026-11-13 08:32:42.583',NULL,1,NULL),(10,10,3,'10:3','2026-11-13 08:32:42.933',NULL,1,NULL),(11,11,3,'11:3','2026-11-13 08:32:43.261',NULL,1,NULL),(12,12,3,'12:3','2026-11-13 08:32:43.628',NULL,1,NULL),(13,13,5,'13:5','2026-11-13 08:32:43.950',NULL,1,NULL),(14,14,5,'14:5','2026-11-13 08:32:44.274',NULL,1,NULL),(15,15,5,'15:5','2026-11-13 08:32:44.619',NULL,1,NULL),(16,16,5,'16:5','2026-11-13 08:32:44.968',NULL,1,NULL),(17,17,5,'17:5','2026-11-13 08:32:45.295',NULL,1,NULL),(18,18,5,'18:5','2026-11-13 08:32:45.634',NULL,1,NULL),(19,19,5,'19:5','2026-11-13 08:32:45.950',NULL,1,NULL),(20,20,5,'20:5','2026-11-13 08:32:46.270',NULL,1,NULL),(21,21,5,'21:5','2026-11-13 08:32:46.584',NULL,1,NULL),(22,22,5,'22:5','2026-11-13 08:32:46.911',NULL,1,NULL),(23,23,6,'23:6','2026-11-13 08:32:47.237',NULL,1,NULL),(24,24,6,'24:6','2026-11-13 08:32:47.572',NULL,1,NULL),(25,25,6,'25:6','2026-11-13 08:32:47.896',NULL,1,NULL),(26,26,6,'26:6','2026-11-13 08:32:48.219',NULL,1,NULL),(27,27,6,'27:6','2026-11-13 08:32:48.522',NULL,1,NULL),(28,28,6,'28:6','2026-11-13 08:32:48.853',NULL,1,NULL),(29,29,6,'29:6','2026-11-13 08:32:49.176',NULL,1,NULL),(30,30,6,'30:6','2026-11-13 08:32:49.494',NULL,1,NULL),(31,31,6,'31:6','2026-11-13 08:32:49.884',NULL,1,NULL),(32,32,6,'32:6','2026-11-13 08:32:50.228',NULL,1,NULL),(33,33,8,'33:8','2026-11-13 08:32:50.604',NULL,1,NULL),(34,34,8,'34:8','2026-11-13 08:32:50.975',NULL,1,NULL),(35,35,8,'35:8','2026-11-13 08:32:51.339',NULL,1,NULL),(36,36,7,'36:7','2026-11-13 08:32:51.678',NULL,1,NULL),(37,37,8,'37:8','2026-11-13 08:32:52.029',NULL,1,NULL),(38,38,8,'38:8','2026-11-13 08:32:52.347',NULL,1,NULL),(39,39,8,'39:8','2026-11-13 08:32:52.673',NULL,1,NULL),(40,40,7,'40:7','2026-11-13 08:32:52.999',NULL,1,NULL),(41,41,8,'41:8','2026-11-13 08:32:53.380',NULL,1,NULL),(42,42,8,'42:8','2026-11-13 08:32:53.693',NULL,1,NULL),(43,43,8,'43:8','2026-11-13 08:32:54.010',NULL,1,NULL),(44,44,7,'44:7','2026-11-13 08:32:54.345',NULL,1,NULL),(45,45,8,'45:8','2026-11-13 08:32:54.679',NULL,1,NULL),(46,46,8,'46:8','2026-11-13 08:32:55.058',NULL,1,NULL),(47,47,8,'47:8','2026-11-13 08:32:55.410',NULL,1,NULL),(48,48,7,'48:7','2026-11-13 08:32:55.737',NULL,1,NULL),(49,49,8,'49:8','2026-11-13 08:32:56.055',NULL,1,NULL),(50,50,8,'50:8','2026-11-13 08:32:56.367',NULL,1,NULL),(51,51,8,'51:8','2026-11-13 08:32:56.713',NULL,1,NULL);
/*!40000 ALTER TABLE `UserSystemRole` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Well`
--

DROP TABLE IF EXISTS `Well`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Well` (
  `id` int NOT NULL AUTO_INCREMENT,
  `mineId` int NOT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `clusterNumber` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `padId` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Well_mineId_name_key` (`mineId`,`name`),
  UNIQUE KEY `Well_mineId_code_key` (`mineId`,`code`),
  KEY `Well_mineId_isActive_idx` (`mineId`,`isActive`),
  KEY `Well_createdById_fkey` (`createdById`),
  KEY `Well_padId_idx` (`padId`),
  CONSTRAINT `Well_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `Well_mineId_fkey` FOREIGN KEY (`mineId`) REFERENCES `Mine` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `Well_padId_fkey` FOREIGN KEY (`padId`) REFERENCES `WellPad` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Well`
--

LOCK TABLES `Well` WRITE;
/*!40000 ALTER TABLE `Well` DISABLE KEYS */;
/*!40000 ALTER TABLE `Well` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `WellContractBasis`
--

DROP TABLE IF EXISTS `WellContractBasis`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `WellContractBasis` (
  `id` int NOT NULL AUTO_INCREMENT,
  `wellId` int NOT NULL,
  `contractId` int DEFAULT NULL,
  `addendumId` int DEFAULT NULL,
  `currentWellId` int DEFAULT NULL,
  `startsAt` date NOT NULL,
  `endsAt` date DEFAULT NULL,
  `operationId` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `WellContractBasis_currentWellId_key` (`currentWellId`),
  KEY `WellContractBasis_wellId_startsAt_endsAt_idx` (`wellId`,`startsAt`,`endsAt`),
  KEY `WellContractBasis_contractId_idx` (`contractId`),
  KEY `WellContractBasis_addendumId_idx` (`addendumId`),
  KEY `WellContractBasis_operationId_idx` (`operationId`),
  CONSTRAINT `WellContractBasis_addendumId_fkey` FOREIGN KEY (`addendumId`) REFERENCES `ContractAddendum` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `WellContractBasis_contractId_fkey` FOREIGN KEY (`contractId`) REFERENCES `Contract` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `WellContractBasis_wellId_fkey` FOREIGN KEY (`wellId`) REFERENCES `Well` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `WellContractBasis_dates_check` CHECK (((`endsAt` is null) or (`endsAt` >= `startsAt`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `WellContractBasis`
--

LOCK TABLES `WellContractBasis` WRITE;
/*!40000 ALTER TABLE `WellContractBasis` DISABLE KEYS */;
/*!40000 ALTER TABLE `WellContractBasis` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `WellPad`
--

DROP TABLE IF EXISTS `WellPad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `WellPad` (
  `id` int NOT NULL AUTO_INCREMENT,
  `mineId` int NOT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `WellPad_mineId_name_key` (`mineId`,`name`),
  KEY `WellPad_mineId_isActive_idx` (`mineId`,`isActive`),
  KEY `WellPad_createdById_fkey` (`createdById`),
  CONSTRAINT `WellPad_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `WellPad_mineId_fkey` FOREIGN KEY (`mineId`) REFERENCES `Mine` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `WellPad`
--

LOCK TABLES `WellPad` WRITE;
/*!40000 ALTER TABLE `WellPad` DISABLE KEYS */;
INSERT INTO `WellPad` VALUES (1,1,'2323вы',1,3,'2026-11-13 12:44:02.643','2026-11-13 12:44:02.643'),(2,1,'цукуцкуц',1,3,'2026-11-13 12:44:09.046','2026-11-13 12:44:09.046'),(3,1,'сывааыв',1,3,'2026-11-13 12:44:12.405','2026-11-13 12:44:12.405'),(4,1,'цукцук',0,3,'2026-11-13 12:44:15.385','2026-11-13 12:50:11.903'),(5,2,'йц1111',1,3,'2026-11-13 12:49:22.606','2026-11-13 12:49:22.606'),(6,2,'цуакцу',1,3,'2026-11-13 12:49:29.557','2026-11-13 12:49:29.557');
/*!40000 ALTER TABLE `WellPad` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `WorkExecution`
--

DROP TABLE IF EXISTS `WorkExecution`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `WorkExecution` (
  `id` int NOT NULL AUTO_INCREMENT,
  `wellId` int NOT NULL,
  `workTypeId` int NOT NULL,
  `contractId` int NOT NULL,
  `addendumId` int DEFAULT NULL,
  `statusId` int NOT NULL,
  `performedAt` date NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `createdById` int DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  `customerSiteWorkId` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `WorkExecution_wellId_performedAt_idx` (`wellId`,`performedAt`),
  KEY `WorkExecution_contractId_performedAt_idx` (`contractId`,`performedAt`),
  KEY `WorkExecution_addendumId_performedAt_idx` (`addendumId`,`performedAt`),
  KEY `WorkExecution_workTypeId_performedAt_idx` (`workTypeId`,`performedAt`),
  KEY `WorkExecution_statusId_performedAt_idx` (`statusId`,`performedAt`),
  KEY `WorkExecution_createdById_fkey` (`createdById`),
  KEY `WorkExecution_customerSiteWorkId_performedAt_idx` (`customerSiteWorkId`,`performedAt`),
  CONSTRAINT `WorkExecution_addendumId_fkey` FOREIGN KEY (`addendumId`) REFERENCES `ContractAddendum` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `WorkExecution_contractId_fkey` FOREIGN KEY (`contractId`) REFERENCES `Contract` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `WorkExecution_createdById_fkey` FOREIGN KEY (`createdById`) REFERENCES `User` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `WorkExecution_customerSiteWorkId_fkey` FOREIGN KEY (`customerSiteWorkId`) REFERENCES `CustomerSiteWork` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `WorkExecution_statusId_fkey` FOREIGN KEY (`statusId`) REFERENCES `WorkStatus` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `WorkExecution_wellId_fkey` FOREIGN KEY (`wellId`) REFERENCES `Well` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `WorkExecution_workTypeId_fkey` FOREIGN KEY (`workTypeId`) REFERENCES `WorkType` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `WorkExecution`
--

LOCK TABLES `WorkExecution` WRITE;
/*!40000 ALTER TABLE `WorkExecution` DISABLE KEYS */;
/*!40000 ALTER TABLE `WorkExecution` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `WorkExecutionResponsible`
--

DROP TABLE IF EXISTS `WorkExecutionResponsible`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `WorkExecutionResponsible` (
  `id` int NOT NULL AUTO_INCREMENT,
  `workId` int NOT NULL,
  `employeeId` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `WorkExecutionResponsible_workId_employeeId_key` (`workId`,`employeeId`),
  KEY `WorkExecutionResponsible_employeeId_workId_idx` (`employeeId`,`workId`),
  CONSTRAINT `WorkExecutionResponsible_employeeId_fkey` FOREIGN KEY (`employeeId`) REFERENCES `Employee` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `WorkExecutionResponsible_workId_fkey` FOREIGN KEY (`workId`) REFERENCES `WorkExecution` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `WorkExecutionResponsible`
--

LOCK TABLES `WorkExecutionResponsible` WRITE;
/*!40000 ALTER TABLE `WorkExecutionResponsible` DISABLE KEYS */;
/*!40000 ALTER TABLE `WorkExecutionResponsible` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `WorkScheduleInterval`
--

DROP TABLE IF EXISTS `WorkScheduleInterval`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `WorkScheduleInterval` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  `status` enum('WORK','FREE_SHIFT','TRAVEL','SICK_LEAVE','VACATION','TRAINING') COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `WorkScheduleInterval_userId_startDate_endDate_idx` (`userId`,`startDate`,`endDate`),
  KEY `WorkScheduleInterval_startDate_endDate_idx` (`startDate`,`endDate`),
  CONSTRAINT `WorkScheduleInterval_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=613 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `WorkScheduleInterval`
--

LOCK TABLES `WorkScheduleInterval` WRITE;
/*!40000 ALTER TABLE `WorkScheduleInterval` DISABLE KEYS */;
INSERT INTO `WorkScheduleInterval` VALUES (54,8,'2026-01-01','2026-01-14','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(55,8,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(56,8,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(57,8,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(58,8,'2026-01-29','2026-02-11','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(59,8,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(60,8,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(61,8,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(62,8,'2026-02-26','2026-03-11','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(63,8,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(64,8,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(65,8,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(66,8,'2026-03-26','2026-04-08','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(67,8,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(68,8,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(69,8,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(70,8,'2026-04-23','2026-05-06','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(71,8,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(72,8,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(73,8,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(74,8,'2026-05-21','2026-06-03','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(75,8,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(76,8,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(77,8,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(78,8,'2026-06-18','2026-07-01','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(79,8,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(80,8,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(81,8,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(82,8,'2026-07-16','2026-07-29','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(83,8,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(84,8,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(85,8,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(86,8,'2026-08-13','2026-08-26','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(87,8,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(88,8,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(89,8,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(90,8,'2026-09-10','2026-09-23','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(91,8,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(92,8,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(93,8,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(94,8,'2026-10-08','2026-10-21','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(95,8,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(96,8,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(97,8,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(98,8,'2026-11-05','2026-11-18','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(99,8,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(100,8,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(101,8,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(102,8,'2026-12-03','2026-12-16','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(103,8,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(104,8,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(105,8,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(106,8,'2026-12-31','2026-12-31','WORK','2026-11-13 09:12:57.109','2026-11-13 09:12:57.100'),(107,13,'2026-01-01','2026-01-14','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(108,13,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(109,13,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(110,13,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(111,13,'2026-01-29','2026-02-11','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(112,13,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(113,13,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(114,13,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(115,13,'2026-02-26','2026-03-11','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(116,13,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(117,13,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(118,13,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(119,13,'2026-03-26','2026-04-08','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(120,13,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(121,13,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(122,13,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(123,13,'2026-04-23','2026-05-06','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(124,13,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(125,13,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(126,13,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(127,13,'2026-05-21','2026-06-03','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(128,13,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(129,13,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(130,13,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(131,13,'2026-06-18','2026-07-01','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(132,13,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(133,13,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(134,13,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(135,13,'2026-07-16','2026-07-29','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(136,13,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(137,13,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(138,13,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(139,13,'2026-08-13','2026-08-26','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(140,13,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(141,13,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(142,13,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(143,13,'2026-09-10','2026-09-23','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(144,13,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(145,13,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(146,13,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(147,13,'2026-10-08','2026-10-21','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(148,13,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(149,13,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(150,13,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(151,13,'2026-11-05','2026-11-18','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(152,13,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(153,13,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(154,13,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(155,13,'2026-12-03','2026-12-16','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(156,13,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(157,13,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(158,13,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(159,13,'2026-12-31','2026-12-31','WORK','2026-11-13 09:12:57.500','2026-11-13 09:12:57.490'),(160,14,'2026-01-01','2026-01-14','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(161,14,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(162,14,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(163,14,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(164,14,'2026-01-29','2026-02-11','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(165,14,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(166,14,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(167,14,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(168,14,'2026-02-26','2026-03-11','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(169,14,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(170,14,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(171,14,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(172,14,'2026-03-26','2026-04-08','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(173,14,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(174,14,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(175,14,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(176,14,'2026-04-23','2026-05-06','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(177,14,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(178,14,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(179,14,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(180,14,'2026-05-21','2026-06-03','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(181,14,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(182,14,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(183,14,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(184,14,'2026-06-18','2026-07-01','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(185,14,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(186,14,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(187,14,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(188,14,'2026-07-16','2026-07-29','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(189,14,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(190,14,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(191,14,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(192,14,'2026-08-13','2026-08-26','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(193,14,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(194,14,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(195,14,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(196,14,'2026-09-10','2026-09-23','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(197,14,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(198,14,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(199,14,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(200,14,'2026-10-08','2026-10-21','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(201,14,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(202,14,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(203,14,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(204,14,'2026-11-05','2026-11-18','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(205,14,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(206,14,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(207,14,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(208,14,'2026-12-03','2026-12-16','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(209,14,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(210,14,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(211,14,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(212,14,'2026-12-31','2026-12-31','WORK','2026-11-13 09:12:57.869','2026-11-13 09:12:57.860'),(213,23,'2026-01-01','2026-01-14','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(214,23,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(215,23,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(216,23,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(217,23,'2026-01-29','2026-02-11','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(218,23,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(219,23,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(220,23,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(221,23,'2026-02-26','2026-03-11','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(222,23,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(223,23,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(224,23,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(225,23,'2026-03-26','2026-04-08','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(226,23,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(227,23,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(228,23,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(229,23,'2026-04-23','2026-05-06','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(230,23,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(231,23,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(232,23,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(233,23,'2026-05-21','2026-06-03','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(234,23,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(235,23,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(236,23,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(237,23,'2026-06-18','2026-07-01','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(238,23,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(239,23,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(240,23,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(241,23,'2026-07-16','2026-07-29','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(242,23,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(243,23,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(244,23,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(245,23,'2026-08-13','2026-08-26','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(246,23,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(247,23,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(248,23,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(249,23,'2026-09-10','2026-09-23','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(250,23,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(251,23,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(252,23,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(253,23,'2026-10-08','2026-10-21','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(254,23,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(255,23,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(256,23,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(257,23,'2026-11-05','2026-11-18','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(258,23,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(259,23,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(260,23,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(261,23,'2026-12-03','2026-12-16','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(262,23,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(263,23,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(264,23,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(265,23,'2026-12-31','2026-12-31','WORK','2026-11-13 09:12:58.231','2026-11-13 09:12:58.224'),(266,24,'2026-01-01','2026-01-14','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(267,24,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(268,24,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(269,24,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(270,24,'2026-01-29','2026-02-11','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(271,24,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(272,24,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(273,24,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(274,24,'2026-02-26','2026-03-11','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(275,24,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(276,24,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(277,24,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(278,24,'2026-03-26','2026-04-08','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(279,24,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(280,24,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(281,24,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(282,24,'2026-04-23','2026-05-06','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(283,24,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(284,24,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(285,24,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(286,24,'2026-05-21','2026-06-03','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(287,24,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(288,24,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(289,24,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(290,24,'2026-06-18','2026-07-01','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(291,24,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(292,24,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(293,24,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(294,24,'2026-07-16','2026-07-29','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(295,24,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(296,24,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(297,24,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(298,24,'2026-08-13','2026-08-26','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(299,24,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(300,24,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(301,24,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(302,24,'2026-09-10','2026-09-23','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(303,24,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(304,24,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(305,24,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(306,24,'2026-10-08','2026-10-21','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(307,24,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(308,24,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(309,24,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(310,24,'2026-11-05','2026-11-18','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(311,24,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(312,24,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(313,24,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(314,24,'2026-12-03','2026-12-16','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(315,24,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(316,24,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(317,24,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(318,24,'2026-12-31','2026-12-31','WORK','2026-11-13 09:12:58.568','2026-11-13 09:12:58.561'),(319,33,'2026-01-01','2026-01-14','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(320,33,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(321,33,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(322,33,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(323,33,'2026-01-29','2026-02-11','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(324,33,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(325,33,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(326,33,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(327,33,'2026-02-26','2026-03-11','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(328,33,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(329,33,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(330,33,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(331,33,'2026-03-26','2026-04-08','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(332,33,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(333,33,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(334,33,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(335,33,'2026-04-23','2026-05-06','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(336,33,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(337,33,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(338,33,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(339,33,'2026-05-21','2026-06-03','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(340,33,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(341,33,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(342,33,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(343,33,'2026-06-18','2026-07-01','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(344,33,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(345,33,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(346,33,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(347,33,'2026-07-16','2026-07-29','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(348,33,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(349,33,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(350,33,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(351,33,'2026-08-13','2026-08-26','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(352,33,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(353,33,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(354,33,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(355,33,'2026-09-10','2026-09-23','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(356,33,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(357,33,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(358,33,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(359,33,'2026-10-08','2026-10-21','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(360,33,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(361,33,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(362,33,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(363,33,'2026-11-05','2026-11-18','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(364,33,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(365,33,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(366,33,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(367,33,'2026-12-03','2026-12-16','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(368,33,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(369,33,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(370,33,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(371,33,'2026-12-31','2026-12-31','WORK','2026-11-13 09:12:58.943','2026-11-13 09:12:58.936'),(372,34,'2026-01-01','2026-01-14','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(373,34,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(374,34,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(375,34,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(376,34,'2026-01-29','2026-02-11','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(377,34,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(378,34,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(379,34,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(380,34,'2026-02-26','2026-03-11','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(381,34,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(382,34,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(383,34,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(384,34,'2026-03-26','2026-04-08','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(385,34,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(386,34,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(387,34,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(388,34,'2026-04-23','2026-05-06','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(389,34,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(390,34,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(391,34,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(392,34,'2026-05-21','2026-06-03','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(393,34,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(394,34,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(395,34,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(396,34,'2026-06-18','2026-07-01','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(397,34,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(398,34,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(399,34,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(400,34,'2026-07-16','2026-07-29','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(401,34,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(402,34,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(403,34,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(404,34,'2026-08-13','2026-08-26','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(405,34,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(406,34,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(407,34,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(408,34,'2026-09-10','2026-09-23','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(409,34,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(410,34,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(411,34,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(412,34,'2026-10-08','2026-10-21','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(413,34,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(414,34,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(415,34,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(416,34,'2026-11-05','2026-11-18','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(417,34,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(418,34,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(419,34,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(420,34,'2026-12-03','2026-12-16','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(421,34,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(422,34,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(423,34,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(424,34,'2026-12-31','2026-12-31','WORK','2026-11-13 09:12:59.332','2026-11-13 09:12:59.325'),(425,35,'2026-01-01','2026-01-14','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(426,35,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(427,35,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(428,35,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(429,35,'2026-01-29','2026-02-11','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(430,35,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(431,35,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(432,35,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(433,35,'2026-02-26','2026-03-11','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(434,35,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(435,35,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(436,35,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(437,35,'2026-03-26','2026-04-08','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(438,35,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(439,35,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(440,35,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(441,35,'2026-04-23','2026-05-06','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(442,35,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(443,35,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(444,35,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(445,35,'2026-05-21','2026-06-03','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(446,35,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(447,35,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(448,35,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(449,35,'2026-06-18','2026-07-01','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(450,35,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(451,35,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(452,35,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(453,35,'2026-07-16','2026-07-29','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(454,35,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(455,35,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(456,35,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(457,35,'2026-08-13','2026-08-26','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(458,35,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(459,35,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(460,35,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(461,35,'2026-09-10','2026-09-23','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(462,35,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(463,35,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(464,35,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(465,35,'2026-10-08','2026-10-21','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(466,35,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(467,35,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(468,35,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(469,35,'2026-11-05','2026-11-18','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(470,35,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(471,35,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(472,35,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(473,35,'2026-12-03','2026-12-16','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(474,35,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(475,35,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(476,35,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(477,35,'2026-12-31','2026-12-31','WORK','2026-11-13 09:12:59.675','2026-11-13 09:12:59.668'),(478,36,'2026-01-01','2026-01-14','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(479,36,'2026-01-15','2026-01-15','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(480,36,'2026-01-16','2026-01-27','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(481,36,'2026-01-28','2026-01-28','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(482,36,'2026-01-29','2026-02-11','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(483,36,'2026-02-12','2026-02-12','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(484,36,'2026-02-13','2026-02-24','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(485,36,'2026-02-25','2026-02-25','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(486,36,'2026-02-26','2026-03-11','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(487,36,'2026-03-12','2026-03-12','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(488,36,'2026-03-13','2026-03-24','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(489,36,'2026-03-25','2026-03-25','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(490,36,'2026-03-26','2026-04-08','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(491,36,'2026-04-09','2026-04-09','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(492,36,'2026-04-10','2026-04-21','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(493,36,'2026-04-22','2026-04-22','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(494,36,'2026-04-23','2026-05-06','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(495,36,'2026-05-07','2026-05-07','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(496,36,'2026-05-08','2026-05-19','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(497,36,'2026-05-20','2026-05-20','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(498,36,'2026-05-21','2026-06-03','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(499,36,'2026-06-04','2026-06-04','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(500,36,'2026-06-05','2026-06-16','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(501,36,'2026-06-17','2026-06-17','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(502,36,'2026-06-18','2026-07-01','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(503,36,'2026-07-02','2026-07-02','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(504,36,'2026-07-03','2026-07-14','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(505,36,'2026-07-15','2026-07-15','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(506,36,'2026-07-16','2026-07-29','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(507,36,'2026-07-30','2026-07-30','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(508,36,'2026-07-31','2026-08-11','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(509,36,'2026-08-12','2026-08-12','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(510,36,'2026-08-13','2026-08-26','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(511,36,'2026-08-27','2026-08-27','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(512,36,'2026-08-28','2026-09-08','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(513,36,'2026-09-09','2026-09-09','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(514,36,'2026-09-10','2026-09-23','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(515,36,'2026-09-24','2026-09-24','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(516,36,'2026-09-25','2026-10-06','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(517,36,'2026-10-07','2026-10-07','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(518,36,'2026-10-08','2026-10-21','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(519,36,'2026-10-22','2026-10-22','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(520,36,'2026-10-23','2026-11-03','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(521,36,'2026-11-04','2026-11-04','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(522,36,'2026-11-05','2026-11-18','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(523,36,'2026-11-19','2026-11-19','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(524,36,'2026-11-20','2026-12-01','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(525,36,'2026-12-02','2026-12-02','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(526,36,'2026-12-03','2026-12-16','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(527,36,'2026-12-17','2026-12-17','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(528,36,'2026-12-18','2026-12-29','FREE_SHIFT','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(529,36,'2026-12-30','2026-12-30','TRAVEL','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(530,36,'2026-12-31','2026-12-31','WORK','2026-11-13 09:13:00.006','2026-11-13 09:12:59.998'),(567,21,'2026-01-01','2026-02-04','WORK','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(568,21,'2026-02-05','2026-02-06','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(569,21,'2026-02-07','2026-03-09','FREE_SHIFT','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(570,21,'2026-03-10','2026-03-11','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(571,21,'2026-03-12','2026-04-15','WORK','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(572,21,'2026-04-16','2026-04-17','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(573,21,'2026-04-18','2026-05-18','FREE_SHIFT','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(574,21,'2026-05-19','2026-05-20','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(575,21,'2026-05-21','2026-06-24','WORK','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(576,21,'2026-06-25','2026-06-26','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(577,21,'2026-06-27','2026-07-27','FREE_SHIFT','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(578,21,'2026-07-28','2026-07-29','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(579,21,'2026-07-30','2026-09-02','WORK','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(580,21,'2026-09-03','2026-09-04','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(581,21,'2026-09-05','2026-10-05','FREE_SHIFT','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(582,21,'2026-10-06','2026-10-07','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(583,21,'2026-10-08','2026-11-11','WORK','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(584,21,'2026-11-12','2026-11-13','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(585,21,'2026-11-14','2026-12-14','FREE_SHIFT','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(586,21,'2026-12-15','2026-12-16','TRAVEL','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(587,21,'2026-12-17','2026-12-31','WORK','2026-11-13 18:15:18.629','2026-11-13 18:15:18.622'),(588,3,'2026-01-01','2026-01-02','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(589,3,'2026-02-01','2026-02-02','FREE_SHIFT','2026-11-13 18:15:18.679','2026-11-19 15:25:59.595'),(590,3,'2026-02-03','2026-02-04','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(591,3,'2026-02-05','2026-03-11','WORK','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(592,3,'2026-03-12','2026-03-13','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(593,3,'2026-03-14','2026-04-13','FREE_SHIFT','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(594,3,'2026-04-14','2026-04-15','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(595,3,'2026-04-16','2026-05-20','WORK','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(596,3,'2026-05-21','2026-05-22','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(597,3,'2026-05-23','2026-06-22','FREE_SHIFT','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(598,3,'2026-06-23','2026-06-24','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(599,3,'2026-06-25','2026-07-29','WORK','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(600,3,'2026-07-30','2026-07-31','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(601,3,'2026-08-01','2026-08-31','FREE_SHIFT','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(602,3,'2026-09-01','2026-09-02','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(603,3,'2026-09-03','2026-10-07','WORK','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(604,3,'2026-10-08','2026-10-09','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(605,3,'2026-10-10','2026-11-09','FREE_SHIFT','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(606,3,'2026-11-10','2026-11-11','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(607,3,'2026-11-12','2026-12-16','WORK','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(608,3,'2026-12-17','2026-12-18','TRAVEL','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(609,3,'2026-12-19','2026-12-31','FREE_SHIFT','2026-11-13 18:15:18.679','2026-11-13 18:15:18.673'),(610,1,'2026-01-01','2026-01-31','TRAVEL','2026-11-15 08:27:54.164','2026-11-15 08:27:54.160'),(611,3,'2026-01-03','2026-01-29','WORK','2026-11-19 15:25:59.456','2026-11-19 15:25:59.430'),(612,3,'2026-01-30','2026-01-31','TRAVEL','2026-11-19 15:25:59.608','2026-11-19 15:25:59.589');
/*!40000 ALTER TABLE `WorkScheduleInterval` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `WorkStatus`
--

DROP TABLE IF EXISTS `WorkStatus`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `WorkStatus` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `sortOrder` int NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `WorkStatus_code_key` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `WorkStatus`
--

LOCK TABLES `WorkStatus` WRITE;
/*!40000 ALTER TABLE `WorkStatus` DISABLE KEYS */;
INSERT INTO `WorkStatus` VALUES (1,'PLANNED','Запланирована',1,1,'2026-11-13 11:12:37.391','2026-11-13 11:12:37.391'),(2,'IN_PROGRESS','Выполняется',1,2,'2026-11-13 11:12:37.391','2026-11-13 11:12:37.391'),(3,'COMPLETED','Завершена',1,3,'2026-11-13 11:12:37.391','2026-11-13 11:12:37.391'),(4,'CANCELLED','Отменена',1,4,'2026-11-13 11:12:37.391','2026-11-13 11:12:37.391');
/*!40000 ALTER TABLE `WorkStatus` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `WorkType`
--

DROP TABLE IF EXISTS `WorkType`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `WorkType` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `requiresContractPermission` tinyint(1) NOT NULL DEFAULT '1',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `WorkType_code_key` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `WorkType`
--

LOCK TABLES `WorkType` WRITE;
/*!40000 ALTER TABLE `WorkType` DISABLE KEYS */;
INSERT INTO `WorkType` VALUES (1,'CASING_RUN','Спуск ОК',1,1,'2026-11-13 08:12:45.873','2026-11-13 08:12:45.873'),(2,'LINER_RUN','Спуск хвостовика',1,1,'2026-11-13 08:12:45.883','2026-11-13 08:12:45.883'),(3,'COMPLETION','Заканчивание',1,1,'2026-11-13 08:12:45.891','2026-11-13 08:12:45.891');
/*!40000 ALTER TABLE `WorkType` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `_prisma_migrations`
--

DROP TABLE IF EXISTS `_prisma_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `_prisma_migrations` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `checksum` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `finished_at` datetime(3) DEFAULT NULL,
  `migration_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `logs` text COLLATE utf8mb4_unicode_ci,
  `rolled_back_at` datetime(3) DEFAULT NULL,
  `started_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `applied_steps_count` int unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `_prisma_migrations`
--

LOCK TABLES `_prisma_migrations` WRITE;
/*!40000 ALTER TABLE `_prisma_migrations` DISABLE KEYS */;
INSERT INTO `_prisma_migrations` VALUES ('0204e2af-bf2d-4750-8852-8745e6ae1bea','92fa94227fdbff691a2fbffd7950c3d08f921a97ad444f5fd4faf523f6fba7cf','2026-11-13 08:12:27.700','20261020114644_add_radar_cards',NULL,NULL,'2026-11-13 08:12:27.486',1),('0a8a35d5-671f-480a-b81e-cc8ea25d97b4','7abf4ac7814e912330395923bf7754821c172eaf8a6de9ccf2b2f56819d5b408',NULL,'20261112070313_migrate_organization','A migration failed to apply. New migrations cannot be applied before the error is recovered from. Read more about how to resolve migration issues in a production database: https://pris.ly/d/migrate-resolve\n\nMigration name: 20261112070313_migrate_organization\n\nDatabase error code: 1146\n\nDatabase error:\nTable \'credentials.CustomerObjectCoordinatorAssignment\' doesn\'t exist\n\nPlease check the query number 1 from the migration file.\n\n   0: sql_schema_connector::apply_migration::apply_script\n           with migration_name=\"20261112070313_migrate_organization\"\n             at schema-engine\\connectors\\sql-schema-connector\\src\\apply_migration.rs:113\n   1: schema_commands::commands::apply_migrations::Applying migration\n           with migration_name=\"20261112070313_migrate_organization\"\n             at schema-engine\\commands\\src\\commands\\apply_migrations.rs:95\n   2: schema_core::state::ApplyMigrations\n             at schema-engine\\core\\src\\state.rs:255','2026-11-13 08:29:34.070','2026-11-13 08:12:43.711',0),('17799df3-7a17-4c4b-81e9-1c5e8fc6d860','43decb4b3580247667795099735c80e9fb54754240fc7fe382b07018cf2cdf2e','2026-11-13 08:12:41.860','20261108120000_position_role_directory',NULL,NULL,'2026-11-13 08:12:41.476',1),('1e11ccce-de9f-47d7-85a0-ba35717aeda9','50d7e67ed1aebec1a96c2d81bb43663060e8a795182c385a581114f665c91be1','2026-11-13 08:12:39.168','20261028120000_work_assignments',NULL,NULL,'2026-11-13 08:12:37.630',1),('2e54b0cd-7779-41ff-8a28-148868917ca2','b4d046a617e444761b4d9966120de8f469397ec076ce898380851b692570ebd9','2026-11-13 08:12:42.327','20261109120000_remove_base_account_role',NULL,NULL,'2026-11-13 08:12:41.868',1),('3ed7c817-abd0-4819-ab7d-29db735c21d8','6e3a00a71a2b8bc5238a914ad4542f7cce310ae4ad34f5e8a73a158e4759a766','2026-11-13 08:12:40.040','20261029120000_customer_site_work',NULL,NULL,'2026-11-13 08:12:39.177',1),('3fc0f0b3-a56b-42ee-b153-898947792773','bdfc16c2b208b89a6f9556c37e578e66a08e1b8f1ca159b495ed39db12ab384a','2026-11-13 08:12:41.466','20261030120000_planned_work',NULL,NULL,'2026-11-13 08:12:40.048',1),('5479b0bf-667a-4ee5-ac75-500fccd7fce8','7abf4ac7814e912330395923bf7754821c172eaf8a6de9ccf2b2f56819d5b408','2026-11-13 08:29:42.016','20261112154500_migrate_organization',NULL,NULL,'2026-11-13 08:29:41.803',1),('56011044-2e37-4f78-b525-c137cd462205','04243ba73a533cfba43c2631881d720cfe5bfc9b01d4492d600f6044d0652dac','2026-11-13 08:12:26.781','20261013201259_password_hash_scrypt',NULL,NULL,'2026-11-13 08:12:26.730',1),('5ce660a4-64b0-46d3-b1b6-7a1d5c814085','2dc990ebcdd00a6fdf7de94d7729d343a1d3848c6dc4ae59aa259b1765415022','2026-11-13 08:12:28.019','20261020123656_add_wpts_radar_fields_and_ifo',NULL,NULL,'2026-11-13 08:12:27.709',1),('5d8d95fb-dab4-4cf4-98c3-74adbf3bdfca','735c83f1146a91d2757a950524ec27809f4771b4f64d1cc1db97cbcbd33413f9','2026-11-13 08:12:28.754','20261024124030_add_user_profile_photo',NULL,NULL,'2026-11-13 08:12:28.591',1),('628d87be-a26a-4947-b4e5-c7ad8cd0a39f','b4c9905a0e04490378f09728962a401691bd20de203af29faf0ac65101652751','2026-11-13 08:12:37.622','20261027193000_single_senior_mechanic',NULL,NULL,'2026-11-13 08:12:37.461',1),('62f794c1-ae6e-4634-9c96-e2ec64fd090d','806f84f60cddaf52335df21e759d5f2eea138205af2a6dc8cd30130eb3f10a06','2026-11-13 08:12:27.477','20261017120000_positions_photos_dismiss',NULL,NULL,'2026-11-13 08:12:26.790',1),('639747d4-feb4-4c6e-8eb2-6217a62fa7c5','98c7e6fae8e67b1326458633e5da68cbcf9f7cd8170cbd2f1d8f07ef1edf7d4b','2026-11-13 08:29:42.728','20261112160000_personnel_manager_mine_code_contract_archive',NULL,NULL,'2026-11-13 08:29:42.026',1),('7360b755-464f-499f-913d-e714c846a52a','d6f9d448fb07cd772de8f88ef0fbbe5d804e55a7a3657dcb4be334315c0dfe9b','2026-11-13 08:12:37.425','20261026230000_trs_data_model',NULL,NULL,'2026-11-13 08:12:28.761',1),('7a075fd3-5555-40aa-a45f-4a06769a03ce','9111cc2d6d26494ef74955b2b5e0c127c96c626299df523f878e66e8635b9019','2026-11-13 12:39:45.157','20261113123945_drop_work_schedule_entry',NULL,NULL,'2026-11-13 12:39:45.091',1),('7bcba982-773a-47f1-92b8-f3e8c08d7685','151997d1bd6683ada1ac35d22e5ba82ec250ef46c4b195648e585a1a1d857f15','2026-11-13 08:12:43.703','20261111213400_unify_planned_work',NULL,NULL,'2026-11-13 08:12:43.228',1),('a11c48d6-95a9-4446-a414-3bdf17c8f707','6b311e53e03264d524092980518f1d9aeee61ff3c1019485b6935f31c04398ce','2026-11-13 08:12:28.225','20261020181059_add_work_schedule',NULL,NULL,'2026-11-13 08:12:28.027',1),('a5c7f917-99c1-4da2-97f1-003488049bff','bfd0f5ecf45fa1f86fe6a0d4671ef057e4bfee4a9676a52a0c9aae6caea2eeaa','2026-11-13 08:29:43.370','20261113040000_well_pads',NULL,NULL,'2026-11-13 08:29:42.738',1),('ac9de917-a5a9-49f7-af58-080fe9a98ea5','dfdd1dec74df55426e4ace21ad46660fe25298805f520c8e6d465d867993f42e','2026-11-13 08:29:39.917','20261112120000_link_customer_site_work_executions',NULL,NULL,'2026-11-13 08:29:39.420',1),('b0cee521-ce3a-4e41-8c2d-21b02a2998b2','c86efee8087c024acc710b63eca32e8dcd05cd2cc9c27448006aea926eb284d6','2026-11-13 08:12:42.541','20261110120000_work_schedule_intervals',NULL,NULL,'2026-11-13 08:12:42.335',1),('be3b182e-b381-447f-a418-e7987b59459e','b31e465b7dda1eda6226fb064bec08b05910f3782bcefdcb1bb2732e4ed01f42','2026-11-13 08:12:28.581','20261021110212_add_schedule_templates_periods',NULL,NULL,'2026-11-13 08:12:28.233',1),('c5665ebd-13f5-435f-b1e3-1036c2d76dfe','76e6049be6293f8c516dc2dbb1f044c770eb579d1d33728a545fc411a9c24b33','2026-11-13 08:12:37.453','20261027190000_single_senior_mechanic',NULL,NULL,'2026-11-13 08:12:37.433',1),('f1888af3-13b1-46ff-b06f-3b00f7f63437','92fd8f2479ee1677390791a5d891633a4025f4a311882aea5d52a6404caddcdb','2026-11-13 08:12:43.221','20261111120000_contract_lifecycle_radar_customers',NULL,NULL,'2026-11-13 08:12:42.549',1),('f872b685-82dc-4672-b74e-740342efcb5e','c28f267dc64a43311c36be9f286c63baa56e9c0d1cf313dbea2450ba393145ee','2026-11-13 08:29:41.795','20261112153000_customer_directory_workflow',NULL,NULL,'2026-11-13 08:29:39.931',1),('ffc81ce7-ae07-4244-ba7a-1dda6715de2b','62207a0b166cd1cefdb301ee89481d55e5b45d7cc5bdbdac5a05e10d4e093771','2026-11-13 08:12:26.721','20261011144140_init',NULL,NULL,'2026-11-13 08:12:25.334',1);
/*!40000 ALTER TABLE `_prisma_migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'credentials'
--

--
-- Dumping routines for database 'credentials'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-18 13:10:49
