class SettingModel {
  const SettingModel({
    this.id,
    required this.key,
    required this.value,
    required this.updatedAt,
  });

  final int? id;
  final String key;
  final String value;
  final DateTime updatedAt;

  factory SettingModel.fromMap(Map<String, Object?> map) => SettingModel(
    id: map['id'] as int?,
    key: map['key'] as String? ?? '',
    value: map['value'] as String? ?? '',
    updatedAt:
        DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'key': key,
    'value': value,
    'updated_at': updatedAt.toIso8601String(),
  };
}
