import 'package:quran_app/core/base/base_read_model.dart';
import 'package:quran_app/domain/quran/read_models/voice_state_read_model.dart';

/// A reader as the pages list it: [id], [name] in the app's language, how
/// many passages they recorded ([passageCount]), and their [voice] files on
/// this device.
final class ReaderOptionReadModel extends BaseReadModel {
  const ReaderOptionReadModel({
    required this.id,
    required this.name,
    required this.passageCount,
    required this.voice,
  });

  final String id;
  final String name;
  final int passageCount;
  final VoiceStateReadModel voice;

  @override
  List<Object?> get props => <Object?>[id, name, passageCount, voice];
}
