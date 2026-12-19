import 'package:freezed_annotation/freezed_annotation.dart';

part 'kids_entities.freezed.dart';

/// Tranches d'âge Wladi (écran Figma 173:6905), codes de l'API.
enum AgeRange {
  baby('0-2', '0–2'),
  toddler('3-5', '3–5'),
  kid('6-9', '6–9'),
  preteen('10-13', '10–13'),
  teen('14-18', '14–18');

  const AgeRange(this.code, this.label);

  final String code;
  final String label;

  static AgeRange? fromCode(String? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

enum ChildGender {
  boy('boy', 'Garçon'),
  girl('girl', 'Fille');

  const ChildGender(this.code, this.label);

  final String code;
  final String label;

  static ChildGender? fromCode(String? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

/// Enfant pour qui le parent achète.
@freezed
abstract class Child with _$Child {
  const factory Child({
    String? id,
    @Default('') String firstName,
    required ChildGender gender,
    required AgeRange ageRange,
  }) = _Child;
}

/// Couleur d'une puce de centre d'intérêt (écran Figma 173:6990).
enum InterestTone { pink, blue, green, yellow }

@freezed
abstract class Interest with _$Interest {
  const factory Interest({
    required String slug,
    required String name,
    @Default(InterestTone.blue) InterestTone tone,
  }) = _Interest;
}
