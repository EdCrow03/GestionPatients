import 'package:student_manager/models/user_hive_model.dart';
import 'package:student_manager/services/hive_service.dart';

/// User Service - CRUD operations for users using Hive
class UserService {
  /// Get all users
  List<UserHiveModel> getAllUsers({String? role}) {
    final users = HiveService.usersBox.values.toList();
    if (role != null) {
      return users.where((u) => u.role == role).toList();
    }
    return users;
  }

  /// Get all staff
  List<UserHiveModel> getStaff() {
    return getAllUsers(role: 'staff');
  }

  /// Get all clients
  List<UserHiveModel> getClients() {
    return getAllUsers(role: 'client');
  }

  /// Get user by ID
  UserHiveModel? getUserById(int userId) {
    return HiveService.usersBox.get(userId);
  }

  /// Get user by email
  UserHiveModel? getUserByEmail(String email) {
    final users = HiveService.usersBox.values.toList();
    try {
      return users.firstWhere((u) => u.email == email);
    } catch (e) {
      return null;
    }
  }

  /// Authenticate user with email and password
  UserHiveModel? login(String email, String password) {
    final user = getUserByEmail(email);
    if (user != null && user.password == password) {
      return user;
    }
    return null;
  }

  /// Add a new user
  Future<int> addUser(UserHiveModel user) async {
    // Generate new ID if not set
    if (user.id == 0) {
      final existingUsers = HiveService.usersBox.values.toList();
      final maxId = existingUsers.isEmpty
          ? 0
          : existingUsers.map((u) => u.id).reduce((a, b) => a > b ? a : b);
      user.id = maxId + 1;
    }
    
    await HiveService.usersBox.put(user.id, user);
    return user.id;
  }

  /// Update user
  Future<void> updateUser(UserHiveModel user) async {
    await HiveService.usersBox.put(user.id, user);
  }

  /// Delete user
  Future<void> deleteUser(int userId) async {
    await HiveService.usersBox.delete(userId);
  }

  /// Get next available user ID
  int getNextUserId() {
    final existingUsers = HiveService.usersBox.values.toList();
    if (existingUsers.isEmpty) return 1;
    final maxId = existingUsers.map((u) => u.id).reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }
}

