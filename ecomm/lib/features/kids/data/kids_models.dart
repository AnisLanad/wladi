import '../domain/kids_entities.dart';

/// Conversions JSON ↔ entités des endpoints `/api/children` et
/// `/api/interests` (petits objets plats : pas de code généré).
abstract final class KidsJson {
  static Child? child(Map<String, dynamic> json) {
    final gender = ChildGender.fromCode(json['gender'] as String?);
    final age = AgeRange.fromCode(json['age_range'] as String?);
    if (gender == null || age == null) return null;
    return Child(
      id: json['id'] as String?,
      firstName: (json['first_name'] as String?) ?? '',
      gender: gender,
      ageRange: age,
    );
  }

  static Map<String, dynamic> childToJson(Child child) => {
    'first_name': child.firstName.trim(),
    'gender': child.gender.code,
    'age_range': child.ageRange.code,
  };

  static Interest interest(Map<String, dynamic> json) => Interest(
    slug: json['slug'] as String,
    name: json['name'] as String,
    tone: switch (json['tone']) {
      'pink' => InterestTone.pink,
      'green' => InterestTone.green,
      'yellow' => InterestTone.yellow,
      _ => InterestTone.blue,
    },
  );

  static List<Map<String, dynamic>> data(Map<String, dynamic> json) =>
      (json['data'] as List? ?? const []).cast<Map<String, dynamic>>();
}
