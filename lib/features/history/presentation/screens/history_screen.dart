import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_surface.dart';
import '../../../../shared/widgets/studio_backdrop.dart';
import '../../data/models/history_entry.dart';
import '../controllers/history_controller.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyListProvider);
    final selectedFilter = ref.watch(historyFilterProvider);

    return Scaffold(
      backgroundColor: context.canvasColor,
      body: StudioBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const EyebrowLabel('Arsip & Unduhan'),
                            const SizedBox(height: 6),
                            Text(
                              'Riwayat\nUnduhan.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: context.inkColor,
                                height: 1.12,
                                letterSpacing: -0.9,
                              ),
                            ),
                          ],
                        ),
                        historyAsync.maybeWhen(
                          data: (list) => list.isEmpty
                              ? const SizedBox.shrink()
                              : OutlinedButton.icon(
                                  onPressed: () async {
                                    await ref
                                        .read(historyRepositoryProvider)
                                        .clear();
                                    ref.invalidate(historyListProvider);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: context.hairlineColor),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.pill),
                                    ),
                                  ),
                                  icon: Icon(
                                    Icons.delete_sweep_outlined,
                                    size: 16,
                                    color: context.inkSubtleColor,
                                  ),
                                  label: Text(
                                    'Hapus Semua',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: context.inkSubtleColor,
                                    ),
                                  ),
                                ),
                          orElse: () => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),

                // Seal-inspired Horizontal Filter Chips
                SliverToBoxAdapter(
                  child: historyAsync.maybeWhen(
                    data: (list) {
                      if (list.isEmpty) return const SizedBox.shrink();
                      final platforms = <String>{
                        'Semua',
                        ...list.map((e) => e.platform),
                      }.toList();
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.md,
                          AppSpacing.lg,
                          AppSpacing.xs,
                        ),
                        child: Row(
                          children: platforms.map((p) {
                            final active = selectedFilter == p;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                selected: active,
                                label: Text(p),
                                onSelected: (_) => ref
                                    .read(historyFilterProvider.notifier)
                                    .state = p,
                              ),
                            );
                          }).toList(),
                        ),
                      );
                    },
                    orElse: () => const SizedBox(height: AppSpacing.md),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),

                historyAsync.when(
                  loading: () => const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  error: (_, _) => SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'Gagal memuat riwayat.',
                        style: GoogleFonts.plusJakartaSans(
                          color: context.inkSubtleColor,
                        ),
                      ),
                    ),
                  ),
                  data: (items) {
                    final filtered = selectedFilter == 'Semua'
                        ? items
                        : items
                            .where((e) => e.platform == selectedFilter)
                            .toList();

                    if (filtered.isEmpty) {
                      return SliverFillRemaining(child: _EmptyHistory());
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final entry = filtered[index];
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              0,
                              AppSpacing.lg,
                              AppSpacing.sm,
                            ),
                            child: _HistoryTile(
                              entry: entry,
                              onDelete: () async {
                                await ref
                                    .read(historyRepositoryProvider)
                                    .removeById(entry.id);
                                ref.invalidate(historyListProvider);
                              },
                            ),
                          );
                        },
                        childCount: filtered.length,
                      ),
                    );
                  },
                ),

                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback onDelete;

  const _HistoryTile({required this.entry, required this.onDelete});

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day}/${local.month}/${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.md),
      radius: AppRadius.lg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: entry.thumbnailUrl != null
                ? Image.network(
                    entry.thumbnailUrl!,
                    width: 84,
                    height: 54,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _ThumbPlaceholder(),
                  )
                : _ThumbPlaceholder(),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: context.inkColor,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      label: entry.platform,
                      accentColor: AppColors.platformColor(entry.platform),
                    ),
                    Text(
                      entry.format,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        color: context.inkSubtleColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(entry.timestamp),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10.5,
                    color: context.inkTertiaryColor,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: 'Salin URL Asal',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: entry.url));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('URL video disalin.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                icon: Icon(
                  Icons.copy_rounded,
                  size: 17,
                  color: context.inkSubtleColor,
                ),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                tooltip: 'Hapus',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: context.inkTertiaryColor,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThumbPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 54,
      color: context.surface2Color,
      child: Icon(
        Icons.play_arrow_rounded,
        color: context.inkTertiaryColor,
        size: 24,
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.surface1Color,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: context.hairlineColor),
            ),
            child: Icon(
              Icons.history_rounded,
              color: context.inkTertiaryColor,
              size: 28,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Belum ada riwayat unduhan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.inkMutedColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Video yang kamu unduh akan tercatat di sini.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: context.inkTertiaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

