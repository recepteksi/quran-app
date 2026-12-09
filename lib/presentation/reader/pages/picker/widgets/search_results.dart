import 'package:material_ui/material_ui.dart';
import 'package:quran_app/domain/quran/read_models/search_result_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/app_palette.dart';
import 'package:quran_app/presentation/base/ui/values/app_radii.dart';
import 'package:quran_app/presentation/base/ui/values/app_sizes.dart';
import 'package:quran_app/presentation/base/ui/values/app_spacing.dart';
import 'package:quran_app/presentation/base/ui/widgets/text/app_text.dart';

/// The ayahs a search found: the place in gold, then the text that matched
/// (Arabic right to left), two lines at most. [empty] shows when nothing
/// was found; a tap reads from that ayah ([onTap]).
class SearchResults extends StatelessWidget {
  const SearchResults({
    required this.results,
    required this.searching,
    required this.empty,
    required this.onTap,
    super.key,
  });

  static const int _lines = 2;

  final List<SearchResultReadModel> results;
  final bool searching;
  final String empty;
  final ValueChanged<SearchResultReadModel> onTap;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.all(AppSpacing.l),
        sliver: SliverToBoxAdapter(
          child: searching
              ? const Center(child: CircularProgressIndicator())
              : AppText(empty, style: const TextStyle(color: AppPalette.muted)),
        ),
      );
    }
    final BorderRadius radius = BorderRadius.circular(AppRadii.tile);
    return SliverPadding(
      padding: const EdgeInsets.all(AppSpacing.m),
      sliver: SliverList.separated(
        itemCount: results.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
        itemBuilder: (BuildContext context, int i) {
          final SearchResultReadModel r = results[i];
          return Material(
            color: AppPalette.surface,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: () => onTap(r),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.touch),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.m,
                    vertical: AppSpacing.s,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AppText(
                        r.place,
                        style: TextStyle(
                          color: AppPalette.accent,
                          fontSize: AppSizes.textSmall,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Directionality(
                        textDirection: r.arabic
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: AppText(
                          r.text,
                          maxLines: _lines,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: AppSizes.textBody),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
