// lib/src/shared/models/user.dart
class User {
  final int? id;
  final String? username;
  final String? email;
  final String? avatarUrl;
  final int? scoreTotal;
  final String? level;

  User({
    this.id,
    this.username,
    this.email,
    this.avatarUrl,
    this.scoreTotal,
    this.level,
  });

  /// Calculate user level based on score
  /// Returns backend level if provided, otherwise calculates from score
  String get displayLevel {
    // If backend provides a non-empty level, use it
    if (level != null && level!.isNotEmpty && level != 'null') {
      return level!;
    }

    // Calculate level from score with the requested thresholds:
    // score < 50 -> Beginner
    // score >= 50 -> Intermediate
    // score >= 200 -> Expert
    final score = scoreTotal ?? 0;
    if (score >= 200) {
      return 'Expert';
    } else if (score >= 50) {
      return 'Intermediate';
    } else {
      return 'Beginner';
    }
  }

  /// Get level color based on current level
  String get levelColor {
    final lvl = displayLevel.toLowerCase();
    if (lvl.contains('expert')) return '#FFD700'; // Gold
    if (lvl.contains('intermediate')) return '#4CAF50'; // Green
    return '#2196F3'; // Blue for beginner
  }

  factory User.fromJson(Map<String, dynamic> json) {
    // Helper to safely parse int
    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is double) return value.toInt();
      return int.tryParse(value.toString());
    }

    final parsedScore = parseInt(json['scoreTotal']);
    final parsedLevel =
    (json['level'] != null && json['level'].toString().isNotEmpty && json['level'].toString() != 'null')
        ? json['level'].toString()
        : null;

    // If backend didn't provide a valid level, compute it from the parsed score.
    final finalLevel = parsedLevel ?? (() {
      final s = parsedScore ?? 0;
      if (s >= 200) return 'Expert';
      if (s >= 50) return 'Intermediate';
      return 'Beginner';
    })();

    final user = User(
      id: parseInt(json['id']),
      username: json['username'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      scoreTotal: parsedScore,
      level: finalLevel,
    );

    // Debug print to verify parsing
    // ignore: avoid_print
    print('User.fromJson: username=${user.username}, scoreTotal=${user.scoreTotal}, level=${user.level}, displayLevel=${user.displayLevel}');

    return user;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'email': email,
    'avatarUrl': avatarUrl,
    'scoreTotal': scoreTotal,
    'level': level,
  };

  User copyWith({
    int? id,
    String? username,
    String? email,
    String? avatarUrl,
    int? scoreTotal,
    String? level,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      scoreTotal: scoreTotal ?? this.scoreTotal,
      level: level ?? this.level,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, username: $username, email: $email, scoreTotal: $scoreTotal, level: $level, displayLevel: $displayLevel)';
  }
}