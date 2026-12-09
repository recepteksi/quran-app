import 'package:quran_app/core/base/base_read_model.dart';

/// A quran.com translation the reader can choose: its [id], [name] (with
/// the translator) and [language] (English name, "turkish").
final class TranslationOptionReadModel extends BaseReadModel {
  const TranslationOptionReadModel({
    required this.id,
    required this.name,
    required this.language,
  });

  final int id;
  final String name;
  final String language;

  @override
  List<Object?> get props => <Object?>[id, name, language];
}
