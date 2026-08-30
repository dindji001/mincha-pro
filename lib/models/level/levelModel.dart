class Level {
  final int levelId;
  final String levelName;

  Level({required this.levelId, required this.levelName});

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      levelId: json['levelId'],
      levelName: json['levelName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'levelId': levelId,
      'levelName': levelName,
    };
  }
}

class LevelList {
  final List<Level> levels;

  LevelList({required this.levels});

  factory LevelList.fromJson(Map<String, dynamic> json) {
    var list = json['level'] as List;
    List<Level> levelsList = list.map((i) => Level.fromJson(i)).toList();
    return LevelList(levels: levelsList);
  }

  Map<String, dynamic> toJson() {
    return {
      'level': levels.map((level) => level.toJson()).toList(),
    };
  }
}
