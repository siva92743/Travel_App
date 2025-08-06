import 'dart:convert';

class Memory {
  final int? id;
  final String title;
  final String location;
  final String description;
  final String image;
  bool isFavorite;
  List<String> additionalImages;

  Memory({
    this.id,
    required this.title,
    required this.location,
    required this.description,
    required this.image,
    this.isFavorite = false,
    List<String>? additionalImages,
  }) : additionalImages = additionalImages ?? [];

  // Convert Memory object to a Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'description': description,
      'image': image,
      'is_favorite': isFavorite ? 1 : 0,
      'additional_images': additionalImages.isNotEmpty
          ? jsonEncode(additionalImages)
          : null,
    };
  }

  // Create a Memory object from a Map retrieved from SQLite
  factory Memory.fromMap(Map<String, dynamic> map) {
    List<String> additionalImagesList = [];

    if (map['additional_images'] != null &&
        map['additional_images'].toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(map['additional_images']);
        if (decoded is List) {
          additionalImagesList = List<String>.from(decoded);
        }
      } catch (e) {
        print('Error decoding additional_images: $e');
      }
    }

    return Memory(
      id: map['id'],
      title: map['title'] ?? '',
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      image: map['image'] ?? '',
      isFavorite: map['is_favorite'] == 1,
      additionalImages: additionalImagesList,
    );
  }

  // Create a copy with updated values
  Memory copyWith({
    int? id,
    String? title,
    String? location,
    String? description,
    String? image,
    bool? isFavorite,
    List<String>? additionalImages,
  }) {
    return Memory(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      description: description ?? this.description,
      image: image ?? this.image,
      isFavorite: isFavorite ?? this.isFavorite,
      additionalImages: additionalImages ?? this.additionalImages,
    );
  }
}
