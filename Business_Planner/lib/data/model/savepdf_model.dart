class SavedPdfModel {
  final String name;
  final String path;
  final DateTime createdAt;

  const SavedPdfModel({
    required this.name,
    required this.path,
    required this.createdAt,
  });

  factory SavedPdfModel.fromJson(Map<String, dynamic> json) => SavedPdfModel(
    name: json['name'] as String,
    path: json['path'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'path': path,
    'createdAt': createdAt.toIso8601String(),
  };
}