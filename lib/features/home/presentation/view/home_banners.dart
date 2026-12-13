import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The ads carousel: the banners that are live today for the person, one at a time, swiped sideways. A banner with a
/// link opens it in the phone's browser on a tap.
class HomeBanners extends StatefulWidget {
  const new({required this.banners, super.key});

  final List<HomeBanner> banners;

  @override
  State<HomeBanners> createState() => _HomeBannersState();
}

class _HomeBannersState extends State<HomeBanners> {
  final _controller = PageController();
  var _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open(BuildContext context, String link) async {
    final l10n = AppLocalizations.of(context);
    final uri = Uri.tryParse(link);
    final opened = uri != null && await getIt<FileOpening>().open(uri);
    if (!opened && context.mounted) AppSnackbar.show(context, message: l10n.homeBannerOpenFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 16 / 7,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: PageView.builder(
              key: const Key('home.banners'),
              controller: _controller,
              itemCount: widget.banners.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) {
                final banner = widget.banners[index];
                final link = banner.linkUrl;
                return Semantics(
                  button: link != null,
                  label: l10n.homeBannerPicture(banner.title),
                  excludeSemantics: true,
                  onTap: link == null ? null : () => _open(context, link),
                  child: GestureDetector(
                    key: ValueKey('home.banner.${banner.id}'),
                    onTap: link == null ? null : () => _open(context, link),
                    child: Image.network(
                      banner.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: AppColors.sunken,
                        child: Center(child: Icon(Icons.image_not_supported_outlined)),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.banners.length > 1) ...[
          const SizedBox(height: AppSpacing.xs),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.banners.length; i++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _page ? scheme.primary : scheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
