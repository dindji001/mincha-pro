import 'dart:convert';
import 'dart:developer';
import 'package:sqflite/sqflite.dart';
import 'package:get/get.dart';
import '../../models/annoncement/annoncementModal.dart';

class OfflineStorageService extends GetxService {
  static OfflineStorageService get instance =>
      Get.find<OfflineStorageService>();

  Database? _database;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initDatabase();
  }

  Future<void> _initDatabase() async {
    try {
      final databasesPath = await getDatabasesPath();
      final path = '$databasesPath/mincha_offline.db';

      _database = await openDatabase(
        path,
        version: 1,
        onCreate: _createTables,
        onUpgrade: _onUpgrade,
      );

      log('Base de données initialisée: $path');
    } catch (e) {
      log('Erreur lors de l\'initialisation de la base de données: $e');
    }
  }

  Future<void> _createTables(Database db, int version) async {
    // Table pour les annonces simplifiée
    await db.execute('''
      CREATE TABLE announcements (
        id INTEGER PRIMARY KEY,
        announcement_id INTEGER NOT NULL,
        data TEXT NOT NULL,
        last_updated INTEGER NOT NULL,
        user_token TEXT NOT NULL
      )
    ''');

    // Table pour le cache général (types, villes, etc.)
    await db.execute('''
      CREATE TABLE cache_data (
        key TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        last_updated INTEGER NOT NULL,
        expiry INTEGER
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Gestion des migrations futures
    if (oldVersion < newVersion) {
      log('Migration de la base de données de v$oldVersion vers v$newVersion');
    }
  }

  // ===== GESTION DES ANNONCES =====

  Future<void> cacheAnnouncements(
    List<Announcement> announcements,
    String userToken,
  ) async {
    if (_database == null) {
      log('Base de données non initialisée - cache ignoré');
      return;
    }

    try {
      final batch = _database!.batch();
      final now = DateTime.now().millisecondsSinceEpoch;

      // Supprimer les anciennes annonces de cet utilisateur
      batch.delete(
        'announcements',
        where: 'user_token = ?',
        whereArgs: [userToken],
      );

      // Insérer les nouvelles annonces avec des données simplifiées
      for (final announcement in announcements) {
        final simpleData = {
          'announcementId': announcement.announcementId,
          'announcementCode': announcement.announcementCode,
          'announcementStatusID': announcement.announcementStatusID,
          'propertyPrice': announcement.propertyPrice,
          'createdAt': announcement.createdAt.toIso8601String(),
          'announcementView': announcement.announcementView,
        };

        batch.insert('announcements', {
          'announcement_id': announcement.announcementId,
          'data': jsonEncode(simpleData),
          'last_updated': now,
          'user_token': userToken,
        });
      }

      await batch.commit();
      log(
        '${announcements.length} annonces mises en cache pour l\'utilisateur',
      );
    } catch (e) {
      log('Erreur lors de la mise en cache des annonces: $e');
    }
  }

  Future<List<Announcement>> getCachedAnnouncements(String userToken) async {
    if (_database == null) {
      log('Base de données non initialisée - retour liste vide');
      return [];
    }

    try {
      final List<Map<String, dynamic>> maps = await _database!.query(
        'announcements',
        where: 'user_token = ?',
        whereArgs: [userToken],
        orderBy: 'last_updated DESC',
      );
      final announcements = <Announcement>[];

      for (final row in maps) {
        try {
          final data =
              jsonDecode(row['data'] as String) as Map<String, dynamic>;

          final createdAt =
              DateTime.tryParse((data['createdAt'] ?? '') as String) ??
              DateTime.now();

          // Construire des objets minimaux pour l'affichage offline
          final placeholderType = PropertyType(
            propertyTypeId: 0,
            propertyTypeName: 'N/A',
          );
          final placeholderLevel = Level(levelId: 0, levelName: 'N/A');
          final now = DateTime.now();
          final placeholderVille = Ville(
            villeId: 0,
            villeName: 'N/A',
            createdAt: now,
            updatedAt: now,
          );

          final minimalProperty = Property(
            propertyId: 0,
            ownerId: 0,
            propertyTypeID: 0,
            propertyLocation: 0,
            propertyPrice:
                (data['propertyPrice'] is num)
                    ? (data['propertyPrice'] as num).toDouble()
                    : 0.0,
            propertyArea: 0.0,
            piscine: false,
            livingRoom: 0,
            bedroom: 0,
            garagePlace: 0,
            bathroom: 0,
            propertyLevel: 0,
            propertyApproved: false,
            approvalComment: null,
            approvalDate: null,
            approverUser: null,
            propertyDocTypeID: null,
            propertyDoc: null,
            createdAt: createdAt,
            updatedAt: createdAt,
            propertyType: placeholderType,
            level: placeholderLevel,
            ville: placeholderVille,
            propertyPhotos: const [],
          );

          final placeholderAnnouncementType = AnnouncementType(
            announcementTypeId: 0,
            announcementTypeName: 'N/A',
            createdAt: createdAt,
            updatedAt: createdAt,
          );

          final announcement = Announcement(
            announcementId: (data['announcementId'] ?? 0) as int,
            announcementProperty: 0,
            announcementCode: (data['announcementCode'] ?? '') as String,
            announcementTypeID: 0,
            propertyPrice:
                (data['propertyPrice'] is num)
                    ? (data['propertyPrice'] as num).toDouble()
                    : 0.0,
            propertyDescription: '',
            announcementStatusID: (data['announcementStatusID'] ?? 0) as int,
            announcementView: (data['announcementView'] ?? 0) as int,
            createdAt: createdAt,
            updatedAt: createdAt,
            property: minimalProperty,
            announcementType: placeholderAnnouncementType,
            IsFavorite: RxBool(false),
            visitCount: 0,
          );

          announcements.add(announcement);
        } catch (e) {
          log('Erreur de reconstruction d\'une annonce offline: $e');
        }
      }

      log('Annonces récupérées depuis le cache: ${announcements.length}');
      return announcements;
    } catch (e) {
      log('Erreur lors de la récupération des annonces en cache: $e');
      return [];
    }
  }

  // ===== GESTION DU CACHE GÉNÉRAL =====

  Future<void> cacheData(String key, dynamic data, {Duration? expiry}) async {
    if (_database == null) return;

    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final expiryTime = expiry != null ? now + expiry.inMilliseconds : null;

      await _database!.insert('cache_data', {
        'key': key,
        'data': jsonEncode(data),
        'last_updated': now,
        'expiry': expiryTime,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      log('Données mises en cache: $key');
    } catch (e) {
      log('Erreur lors de la mise en cache de $key: $e');
    }
  }

  Future<T?> getCachedData<T>(String key) async {
    if (_database == null) return null;

    try {
      final List<Map<String, dynamic>> maps = await _database!.query(
        'cache_data',
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );

      if (maps.isEmpty) return null;

      final map = maps.first;
      final expiry = map['expiry'] as int?;
      final now = DateTime.now().millisecondsSinceEpoch;

      // Vérifier si les données ont expiré
      if (expiry != null && now > expiry) {
        await _database!.delete(
          'cache_data',
          where: 'key = ?',
          whereArgs: [key],
        );
        log('Cache expiré pour: $key');
        return null;
      }

      final data = jsonDecode(map['data'] as String);
      log('Données récupérées du cache: $key');
      return data as T?;
    } catch (e) {
      log('Erreur lors de la récupération du cache $key: $e');
      return null;
    }
  }

  // ===== UTILITAIRES =====

  Future<void> clearCache() async {
    if (_database == null) return;

    try {
      await _database!.delete('cache_data');
      await _database!.delete('announcements');
      log('Cache vidé');
    } catch (e) {
      log('Erreur lors du vidage du cache: $e');
    }
  }

  Future<void> clearExpiredCache() async {
    if (_database == null) return;

    try {
      final now = DateTime.now().millisecondsSinceEpoch;

      final expiredCount = await _database!.delete(
        'cache_data',
        where: 'expiry IS NOT NULL AND expiry < ?',
        whereArgs: [now],
      );

      log('$expiredCount entrées expirées supprimées du cache');
    } catch (e) {
      log('Erreur lors du nettoyage du cache expiré: $e');
    }
  }

  Future<Map<String, dynamic>> getCacheStats() async {
    if (_database == null) return {};

    try {
      final announcementCount =
          Sqflite.firstIntValue(
            await _database!.rawQuery('SELECT COUNT(*) FROM announcements'),
          ) ??
          0;

      final cacheCount =
          Sqflite.firstIntValue(
            await _database!.rawQuery('SELECT COUNT(*) FROM cache_data'),
          ) ??
          0;

      return {'announcements': announcementCount, 'cache_entries': cacheCount};
    } catch (e) {
      log('Erreur lors de la récupération des stats: $e');
      return {};
    }
  }

  Future<bool> isDataCacheValid(
    String key, {
    Duration maxAge = const Duration(hours: 1),
  }) async {
    if (_database == null) return false;

    try {
      final List<Map<String, dynamic>> maps = await _database!.query(
        'cache_data',
        columns: ['last_updated'],
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );

      if (maps.isEmpty) return false;

      final lastUpdated = maps.first['last_updated'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;

      return (now - lastUpdated) < maxAge.inMilliseconds;
    } catch (e) {
      log('Erreur lors de la vérification de validité du cache: $e');
      return false;
    }
  }
}
