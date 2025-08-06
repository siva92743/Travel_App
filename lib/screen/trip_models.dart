class TripPlan {
  final int? id;
  final String title;
  final String location;
  final String image;

  TripPlan({
    this.id,
    required this.title,
    required this.location,
    required this.image,
  });

  // Convert a TripPlan into a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'image': image,
    };
  }

  // Create a TripPlan from a Map
  factory TripPlan.fromMap(Map<String, dynamic> map) {
    return TripPlan(
      id: map['id'],
      title: map['title'],
      location: map['location'],
      image: map['image'],
    );
  }

  // Create a copy of this TripPlan with updated fields
  TripPlan copyWith({
    int? id,
    String? title,
    String? location,
    String? image,
  }) {
    return TripPlan(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      image: image ?? this.image,
    );
  }
}