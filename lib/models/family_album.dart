class PhotoItem {
  final String id;
  final String path;
  final String memo;
  final String createdAt;

  PhotoItem({
    required this.id,
    required this.path,
    required this.memo,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'memo': memo,
        'createdAt': createdAt,
      };

  factory PhotoItem.fromJson(Map<String, dynamic> json) => PhotoItem(
        id: json['id'] as String,
        path: json['path'] as String,
        memo: json['memo'] as String,
        createdAt: json['createdAt'] as String,
      );
}

class FamilyMember {
  final String id;
  final String name;
  final List<PhotoItem> photos;

  FamilyMember({
    required this.id,
    required this.name,
    required this.photos,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'photos': photos.map((e) => e.toJson()).toList(),
      };

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
        id: json['id'] as String,
        name: json['name'] as String,
        photos: (json['photos'] as List<dynamic>)
            .map((e) => PhotoItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
