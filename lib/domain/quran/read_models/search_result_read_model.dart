import 'package:quran_app/core/base/base_read_model.dart';

/// An ayah a search found: [surah]:[ayah], its [place] ("Bakara 255") and
/// the [text] that matched (the meal, or the Arabic when that matched;
/// [arabic] then, shown right to left).
final class SearchResultReadModel extends BaseReadModel {
  const SearchResultReadModel({
    required this.surah,
    required this.ayah,
    required this.place,
    required this.text,
    required this.arabic,
  });

  final int surah;
  final int ayah;
  final String place;
  final String text;

  final bool arabic;

  @override
  List<Object?> get props => <Object?>[surah, ayah, place, text, arabic];
}
