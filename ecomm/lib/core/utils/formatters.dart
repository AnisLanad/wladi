import 'package:intl/intl.dart';

/// Formats d'affichage (maquettes : « 3500.00 DZD », « 12 déc. 2024 »).
abstract final class Formatters {
  static final _price = NumberFormat('0.00', 'en');
  static final _date = DateFormat('d MMM y', 'fr');
  static final _dateTime = DateFormat('d MMM HH:mm', 'fr');
  static final _dateTimeFull = DateFormat("d MMM y 'à' HH:mm", 'fr');

  /// Devise à confirmer au cdc ; DZD d'après les maquettes.
  static const currency = 'DZD';

  static String priceAmount(num amount) => _price.format(amount);

  static String price(num amount) => '${priceAmount(amount)} $currency';

  /// Montant arrondi avec le suffixe court de l'encart livraison
  /// (« 600 DA »).
  static String priceShort(num amount) => '${amount.round()} DA';

  /// Montant renvoyé par l'API (chaîne « 3500.00 ») ; 0 si illisible.
  static double parseAmount(Object? value) => switch (value) {
    num() => value.toDouble(),
    String() => double.tryParse(value.trim()) ?? 0,
    _ => 0,
  };

  static String date(DateTime date) => _date.format(date.toLocal());

  /// Étapes de la timeline de suivi (« 15 déc. 14:30 »).
  static String dateTime(DateTime date) => _dateTime.format(date.toLocal());

  /// Date de rappel (« 16 déc. 2024 à 09:20 »).
  static String dateTimeFull(DateTime date) =>
      _dateTimeFull.format(date.toLocal());
}
