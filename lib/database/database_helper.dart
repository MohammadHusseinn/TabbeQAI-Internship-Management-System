// ============================================================================
// COMPLETE DATABASE HELPER WITH MEMBERSHIP SYSTEM
// lib/database/database_helper.dart - FULL FILE
// ============================================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tabbeqai.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: _onOpenDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';
    const intType = 'INTEGER NOT NULL DEFAULT 0';
    const realType = 'REAL NOT NULL DEFAULT 0.0';

    // Users table
    await db.execute('''
      CREATE TABLE users (
        id $idType,
        email $textType UNIQUE,
        password $textType,
        fullName $textType,
        profileImagePath $textTypeNullable,
        role $textType DEFAULT 'user',
        status $textType DEFAULT 'active',
        failedLoginAttempts $intType,
        lockedUntil $textTypeNullable,
        createdAt $textType,
        createdBy $textTypeNullable
      )
    ''');

    // Settings table
    await db.execute('''
      CREATE TABLE settings (
        id $idType,
        logoUrl $textType,
        companyTitle $textType,
        companyDescription $textType,
        whatsappNumber $textType,
        bannerImageUrl $textTypeNullable,
        updatedAt $textType
      )
    ''');

    // Internships table
    await db.execute('''
      CREATE TABLE internships (
        id $idType,
        name $textType,
        title $textType,
        imageUrl $textType,
        shortDescription $textType,
        fullDescription $textType,
        price $realType,
        duration $textType,
        rules $textType,
        status $textType DEFAULT 'active',
        createdAt $textType,
        updatedAt $textType
      )
    ''');

    // Applications table
    await db.execute('''
      CREATE TABLE applications (
        id $idType,
        userId $intType,
        internshipId $intType,
        fullName $textType,
        email $textType,
        phone $textType,
        educationLevel $textType,
        notes $textTypeNullable,
        status $textType DEFAULT 'pending',
        appliedAt $textType,
        FOREIGN KEY (userId) REFERENCES users (id),
        FOREIGN KEY (internshipId) REFERENCES internships (id)
      )
    ''');

    // Memberships table
    await db.execute('''
      CREATE TABLE memberships (
          id $idType,
          userId $intType UNIQUE,
          fullName $textType,
          email $textType,
          phone $textType,
          dateOfBirth $textType,
          nationalId $textType,
          address $textType,
          city $textType,
          country $textType,
          status $textType DEFAULT 'pending',
          price $realType DEFAULT 2.0,
          startDate $textTypeNullable,
          expiryDate $textTypeNullable,
          createdAt $textType,
          approvedBy $textTypeNullable,
          approvedAt $textTypeNullable,
          rejectionReason $textTypeNullable,
          FOREIGN KEY (userId) REFERENCES users (id)
         )
        ''');
  }

  Future _onOpenDB(Database db) async {
    // Create Super Admin if doesn't exist
    final superAdmins = await db.query(
      'users',
      where: 'role = ? AND email = ?',
      whereArgs: ['super_admin', 'admin@tabbeqai.com'],
    );

    if (superAdmins.isEmpty) {
      await db.insert('users', {
        'email': 'admin@tabbeqai.com',
        'password': hashPassword('Admin@123'),
        'fullName': 'Super Admin',
        'role': 'super_admin',
        'status': 'active',
        'failedLoginAttempts': 0,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }

    // Create default settings if doesn't exist
    final settings = await db.query('settings');
    if (settings.isEmpty) {
      await db.insert('settings', {
        'logoUrl': 'assets/images/brain.png',
        'companyTitle': 'TabbeQAI Internship System',
        'companyDescription': 'Join our innovative internship program and gain real-world experience.',
        'whatsappNumber': '96171319944',
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  // ==================== PASSWORD HASHING ====================
  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ==================== USER OPERATIONS ====================
  
  Future<Map<String, dynamic>> registerUser({
    required String email,
    required String password,
    required String fullName,
    String? profileImagePath,
    String role = 'user',
    String status = 'active',
    String? createdBy,
  }) async {
    final db = await database;

    final existingEmail = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (existingEmail.isNotEmpty) {
      return {
        'success': false,
        'message': 'An account already exists with this email.',
      };
    }

    final existingName = await db.query(
      'users',
      where: 'fullName = ?',
      whereArgs: [fullName],
    );

    if (existingName.isNotEmpty) {
      return {
        'success': false,
        'message': 'The name "$fullName" is already taken.',
      };
    }

    final hashedPassword = hashPassword(password);
    final id = await db.insert('users', {
      'email': email,
      'password': hashedPassword,
      'fullName': fullName,
      'profileImagePath': profileImagePath,
      'role': role,
      'status': status,
      'failedLoginAttempts': 0,
      'createdAt': DateTime.now().toIso8601String(),
      'createdBy': createdBy,
    });

    return {
      'success': true,
      'message': 'User created successfully!',
      'userId': id,
    };
  }

  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    final db = await database;

    final users = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (users.isEmpty) {
      return {
        'success': false,
        'message': 'No account found with this email.',
      };
    }

    final user = users.first;

    // Check status
    if (user['status'] != 'active') {
      return {
        'success': false,
        'message': 'Your account is ${user['status']}. Please contact admin.',
      };
    }

    // Check if locked
    if (user['lockedUntil'] != null) {
      final lockedUntil = DateTime.parse(user['lockedUntil'] as String);
      if (DateTime.now().isBefore(lockedUntil)) {
        final remainingMinutes = lockedUntil.difference(DateTime.now()).inMinutes;
        return {
          'success': false,
          'message': 'Account locked. Try again in $remainingMinutes minutes.',
        };
      } else {
        await db.update(
          'users',
          {'failedLoginAttempts': 0, 'lockedUntil': null},
          where: 'id = ?',
          whereArgs: [user['id']],
        );
      }
    }

    // Verify password
    final hashedPassword = hashPassword(password);
    if (user['password'] != hashedPassword) {
      final failedAttempts = (user['failedLoginAttempts'] as int) + 1;
      
      if (failedAttempts >= 5) {
        final lockedUntil = DateTime.now().add(const Duration(minutes: 15));
        await db.update(
          'users',
          {
            'failedLoginAttempts': failedAttempts,
            'lockedUntil': lockedUntil.toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [user['id']],
        );
        
        return {
          'success': false,
          'message': 'Too many failed attempts. Account locked for 15 minutes.',
        };
      } else {
        await db.update(
          'users',
          {'failedLoginAttempts': failedAttempts},
          where: 'id = ?',
          whereArgs: [user['id']],
        );
        
        return {
          'success': false,
          'message': 'Wrong password. ${5 - failedAttempts} attempts remaining.',
        };
      }
    }

    // Successful login
    await db.update(
      'users',
      {'failedLoginAttempts': 0, 'lockedUntil': null},
      where: 'id = ?',
      whereArgs: [user['id']],
    );

    return {
      'success': true,
      'message': 'Login successful!',
      'user': user,
    };
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users', orderBy: 'createdAt DESC');
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final users = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return users.isNotEmpty ? users.first : null;
  }

  Future<void> updateUserStatus(int userId, String status) async {
    final db = await database;
    await db.update(
      'users',
      {'status': status},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> deleteUser(int userId) async {
    final db = await database;
    final user = await getUserById(userId);
    
    if (user != null && user['role'] == 'super_admin') {
      throw Exception('Cannot delete Super Admin');
    }
    
    await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> updateProfileImage(int userId, String imagePath) async {
    final db = await database;
    await db.update(
      'users',
      {'profileImagePath': imagePath},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // ==================== SETTINGS OPERATIONS ====================
  
  Future<Map<String, dynamic>?> getSettings() async {
    final db = await database;
    final settings = await db.query('settings', limit: 1);
    return settings.isNotEmpty ? settings.first : null;
  }

  Future<void> updateSettings({
    String? logoUrl,
    String? companyTitle,
    String? companyDescription,
    String? whatsappNumber,
    String? bannerImageUrl,
  }) async {
    final db = await database;
    
    final currentSettings = await getSettings();
    if (currentSettings == null) return;

    await db.update(
      'settings',
      {
        'logoUrl': logoUrl ?? currentSettings['logoUrl'],
        'companyTitle': companyTitle ?? currentSettings['companyTitle'],
        'companyDescription': companyDescription ?? currentSettings['companyDescription'],
        'whatsappNumber': whatsappNumber ?? currentSettings['whatsappNumber'],
        'bannerImageUrl': bannerImageUrl ?? currentSettings['bannerImageUrl'],
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [currentSettings['id']],
    );
  }

  // ==================== INTERNSHIP OPERATIONS ====================
  
  Future<int> addInternship({
    required String name,
    required String title,
    required String imageUrl,
    required String shortDescription,
    required String fullDescription,
    required double price,
    required String duration,
    required String rules,
    String status = 'active',
  }) async {
    final db = await database;
    
    return await db.insert('internships', {
      'name': name,
      'title': title,
      'imageUrl': imageUrl,
      'shortDescription': shortDescription,
      'fullDescription': fullDescription,
      'price': price,
      'duration': duration,
      'rules': rules,
      'status': status,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getAllInternships() async {
    final db = await database;
    return await db.query('internships', orderBy: 'createdAt DESC');
  }

  Future<List<Map<String, dynamic>>> getActiveInternships() async {
    final db = await database;
    return await db.query(
      'internships',
      where: 'status = ?',
      whereArgs: ['active'],
      orderBy: 'createdAt DESC',
    );
  }

  Future<Map<String, dynamic>?> getInternshipById(int id) async {
    final db = await database;
    final internships = await db.query(
      'internships',
      where: 'id = ?',
      whereArgs: [id],
    );
    return internships.isNotEmpty ? internships.first : null;
  }

  Future<void> updateInternship({
    required int id,
    String? name,
    String? title,
    String? imageUrl,
    String? shortDescription,
    String? fullDescription,
    double? price,
    String? duration,
    String? rules,
    String? status,
  }) async {
    final db = await database;
    
    final current = await getInternshipById(id);
    if (current == null) return;

    await db.update(
      'internships',
      {
        'name': name ?? current['name'],
        'title': title ?? current['title'],
        'imageUrl': imageUrl ?? current['imageUrl'],
        'shortDescription': shortDescription ?? current['shortDescription'],
        'fullDescription': fullDescription ?? current['fullDescription'],
        'price': price ?? current['price'],
        'duration': duration ?? current['duration'],
        'rules': rules ?? current['rules'],
        'status': status ?? current['status'],
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteInternship(int id) async {
    final db = await database;
    await db.delete('internships', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== APPLICATION OPERATIONS ====================
  
  Future<int> submitApplication({
    required int userId,
    required int internshipId,
    required String fullName,
    required String email,
    required String phone,
    required String educationLevel,
    String? notes,
  }) async {
    final db = await database;
    
    return await db.insert('applications', {
      'userId': userId,
      'internshipId': internshipId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'educationLevel': educationLevel,
      'notes': notes,
      'status': 'pending',
      'appliedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getAllApplications() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        applications.*,
        internships.name as internshipName,
        internships.title as internshipTitle
      FROM applications
      LEFT JOIN internships ON applications.internshipId = internships.id
      ORDER BY applications.appliedAt DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getUserApplications(int userId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        applications.*,
        internships.name as internshipName,
        internships.title as internshipTitle
      FROM applications
      LEFT JOIN internships ON applications.internshipId = internships.id
      WHERE applications.userId = ?
      ORDER BY applications.appliedAt DESC
    ''', [userId]);
  }

  Future<void> updateApplicationStatus(int applicationId, String status) async {
    final db = await database;
    await db.update(
      'applications',
      {'status': status},
      where: 'id = ?',
      whereArgs: [applicationId],
    );
  }

  // ==================== MEMBERSHIP OPERATIONS ====================

  Future<Map<String, dynamic>> applyForMembership({
  required int userId,
  required String fullName,
  required String email,
  required String phone,
  required String dateOfBirth,
  required String nationalId,
  required String address,
  required String city,
  required String country,
}) async {
  final db = await database;

  // Check if user already has a membership
  final existing = await db.query(
    'memberships',
    where: 'userId = ?',
    whereArgs: [userId],
  );

  if (existing.isNotEmpty) {
    final membership = existing.first;
    if (membership['status'] == 'pending') {
      return {
        'success': false,
        'message': 'You already have a pending membership application.',
      };
    }
    if (membership['status'] == 'approved' && membership['expiryDate'] != null) {
      final expiryDate = DateTime.parse(membership['expiryDate'] as String);
      if (DateTime.now().isBefore(expiryDate)) {
        return {
          'success': false,
          'message': 'You already have an active membership.',
        };
      }
    }
  }

  // Create new membership application
  await db.insert('memberships', {
    'userId': userId,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'dateOfBirth': dateOfBirth,
    'nationalId': nationalId,
    'address': address,
    'city': city,
    'country': country,
    'status': 'pending',
    'price': 2.0,
    'createdAt': DateTime.now().toIso8601String(),
  });

  return {
    'success': true,
    'message': 'Membership application submitted! Please wait for admin approval.',
  };
}

  Future<List<Map<String, dynamic>>> getAllMemberships() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        memberships.*,
        users.fullName as userName,
        users.email as userEmail
      FROM memberships
      LEFT JOIN users ON memberships.userId = users.id
      ORDER BY memberships.createdAt DESC
    ''');
  }

  Future<Map<String, dynamic>?> getUserMembership(int userId) async {
    final db = await database;
    final memberships = await db.query(
      'memberships',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    if (memberships.isEmpty) return null;
    
    final membership = Map<String, dynamic>.from(memberships.first);
    
    // Auto-check expiry
    if (membership['status'] == 'approved' && membership['expiryDate'] != null) {
      final expiryDate = DateTime.parse(membership['expiryDate'] as String);
      if (DateTime.now().isAfter(expiryDate)) {
        await db.update(
          'memberships',
          {'status': 'expired'},
          where: 'id = ?',
          whereArgs: [membership['id']],
        );
        membership['status'] = 'expired';
      }
    }

    return membership;
  }

  Future<void> approveMembership({
    required int membershipId,
    required int approvedByUserId,
    int durationDays = 365, // 1 year default
  }) async {
    final db = await database;
    
    final startDate = DateTime.now();
    final expiryDate = startDate.add(Duration(days: durationDays));

    await db.update(
      'memberships',
      {
        'status': 'approved',
        'startDate': startDate.toIso8601String(),
        'expiryDate': expiryDate.toIso8601String(),
        'approvedBy': approvedByUserId.toString(),
        'approvedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [membershipId],
    );
  }

  Future<void> rejectMembership({
    required int membershipId,
    String? reason,
  }) async {
    final db = await database;
    
    await db.update(
      'memberships',
      {
        'status': 'rejected',
        'rejectionReason': reason,
      },
      where: 'id = ?',
      whereArgs: [membershipId],
    );
  }

  Future<void> extendMembership({
    required int membershipId,
    required int additionalDays,
  }) async {
    final db = await database;
    
    final membership = await db.query(
      'memberships',
      where: 'id = ?',
      whereArgs: [membershipId],
    );

    if (membership.isEmpty) return;

    final currentExpiry = membership.first['expiryDate'] as String?;
    if (currentExpiry == null) return;

    final newExpiry = DateTime.parse(currentExpiry).add(Duration(days: additionalDays));

    await db.update(
      'memberships',
      {
        'expiryDate': newExpiry.toIso8601String(),
        'status': 'approved', // Reactivate if expired
      },
      where: 'id = ?',
      whereArgs: [membershipId],
    );
  }

  Future<void> deactivateMembership(int membershipId) async {
    final db = await database;
    await db.update(
      'memberships',
      {'status': 'expired'},
      where: 'id = ?',
      whereArgs: [membershipId],
    );
  }

  Future<Map<String, dynamic>?> validateMembershipQR(String qrData) async {
    try {
      // Parse QR data format: "MEMBER:{membershipId}:{userId}:{expiryDate}"
      final parts = qrData.split(':');
      if (parts.length != 4 || parts[0] != 'MEMBER') {
        return {
          'valid': false,
          'message': 'Invalid QR code format',
        };
      }

      final membershipId = int.parse(parts[1]);
      final userId = int.parse(parts[2]);
      final expiryDate = DateTime.parse(parts[3]);

      final db = await database;
      final memberships = await db.query(
        'memberships',
        where: 'id = ? AND userId = ?',
        whereArgs: [membershipId, userId],
      );

      if (memberships.isEmpty) {
        return {
          'valid': false,
          'message': 'Membership not found',
        };
      }

      final membership = memberships.first;

      if (membership['status'] != 'approved') {
        return {
          'valid': false,
          'message': 'Membership is not approved',
          'status': membership['status'],
        };
      }

      if (DateTime.now().isAfter(expiryDate)) {
        return {
          'valid': false,
          'message': 'Membership has expired',
          'expiredOn': expiryDate.toIso8601String(),
        };
      }

      // Get user info
      final users = await db.query('users', where: 'id = ?', whereArgs: [userId]);
      final user = users.first;

      return {
        'valid': true,
        'message': 'Valid membership',
        'userName': user['fullName'],
        'email': user['email'],
        'expiryDate': expiryDate.toIso8601String(),
        'membershipId': membershipId,
      };
    } catch (e) {
      return {
        'valid': false,
        'message': 'Error validating QR code: $e',
      };
    }
  }

  // ==================== CLOSE DATABASE ====================
  
  Future close() async {
    final db = await database;
    db.close();
  }
}