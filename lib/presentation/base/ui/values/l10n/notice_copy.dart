import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/domain/quran/enums/reading_notice_enum.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// The notice line's words for a [ReadingNoticeEnum]; `standIn` names the
/// reader who stands in.
String noticeCopy(
  AppLocalizations t,
  ReadingNoticeEnum notice,
  String standIn,
) => switch (notice) {
  ReadingNoticeEnum.none => CharConstants.empty,
  ReadingNoticeEnum.tapToStart => t.noticeTap,
  ReadingNoticeEnum.loading => t.noticeLoading,
  ReadingNoticeEnum.noSound => t.noticeNoSound,
  ReadingNoticeEnum.standIn => t.noticeStandIn(standIn),
};
