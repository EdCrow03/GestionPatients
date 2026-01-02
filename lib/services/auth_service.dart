import 'package:student_manager/models/user_hive_model.dart';
import 'package:student_manager/services/user_service.dart';

/// Authentication service for user login using Hive
class AuthService {
  final UserService _userService = UserService();

  /// Authenticate user with email and password
  /// Returns UserHiveModel if credentials are valid, null otherwise
  UserHiveModel? login(String email, String password) {
    return _userService.login(email, password);
  }

  /// Get user by ID
  UserHiveModel? getUserById(int userId) {
    return _userService.getUserById(userId);
  }
}
