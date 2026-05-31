import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/wc_avatar.dart';
import '../../../shared/widgets/wc_empty_state.dart';
import '../../../shared/widgets/wc_shimmer_loader.dart';
import '../providers/notes_provider.dart';

class NotesScreen extends ConsumerStatefulWidget {
  final String tripId;
  const NotesScreen({super.key, required this.tripId});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider(widget.tripId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Notes & Journal',
          style: AppTypography.headlineMd.copyWith(color: AppColors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add_outlined, color: AppColors.accent, size: 26),
            onPressed: () => context.push('/trip/${widget.tripId}/notes/editor'),
          ),
        ],
      ),
      body: notesAsync.when(
        loading: () => const _NotesShimmer(),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (notes) {
          final filteredNotes = notes.where((note) {
            final title = note.title.toLowerCase();
            final content = note.content.toLowerCase();
            final query = _searchQuery.toLowerCase();
            return title.contains(query) || content.contains(query);
          }).toList();

          if (notes.isEmpty) {
            return WCEmptyState(
              emoji: '📝',
              title: 'No notes yet',
              subtitle: 'Keep packing lists, boarding times, or daily journals here for the whole crew.',
              actionLabel: 'Create First Note',
              onActionPressed: () => context.push('/trip/${widget.tripId}/notes/editor'),
            );
          }

          final pinnedNotes = filteredNotes.where((n) => n.pinned).toList();
          final otherNotes = filteredNotes.where((n) => !n.pinned).toList();

          return Column(
            children: [
              // Search input
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding, vertical: AppSizes.sm),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search notes...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.textTertiary),
                    fillColor: AppColors.surfaceVariant,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
              ),

              // Notes grid / list
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => ref.refresh(notesProvider(widget.tripId).future),
                  child: ListView(
                    padding: const EdgeInsets.all(AppSizes.pagePadding),
                    children: [
                      if (pinnedNotes.isNotEmpty) ...[
                        Row(
                          children: [
                            const Icon(Icons.push_pin, size: 16, color: AppColors.accent),
                            const SizedBox(width: 6),
                            Text('PINNED NOTES', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, letterSpacing: 0.5)),
                          ],
                        ),
                        const SizedBox(height: AppSizes.sm),
                        ...pinnedNotes.map((note) => _NoteCard(note: note, tripId: widget.tripId)),
                        const SizedBox(height: AppSizes.lg),
                      ],
                      
                      if (otherNotes.isNotEmpty) ...[
                        Text('ALL NOTES', style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, letterSpacing: 0.5)),
                        const SizedBox(height: AppSizes.sm),
                        ...otherNotes.map((note) => _NoteCard(note: note, tripId: widget.tripId)),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  final SharedNote note;
  final String tripId;
  const _NoteCard({required this.note, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formattedDate = DateFormat('MMM d, yyyy').format(note.updatedAt);

    return Dismissible(
      key: Key(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Note'),
            content: const Text('Are you sure you want to delete this shared note? This cannot be undone.'),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete', style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref.read(notesProvider(tripId).notifier).deleteNote(note.id);
      },
      child: GestureDetector(
        onTap: () => context.push('/trip/$tripId/notes/editor?id=${note.id}'),
        child: Card(
          margin: const EdgeInsets.only(bottom: AppSizes.md),
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        note.title,
                        style: AppTypography.titleMd.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        note.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                        size: 18,
                        color: note.pinned ? AppColors.accent : AppColors.textTertiary,
                      ),
                      onPressed: () {
                        ref.read(notesProvider(tripId).notifier).togglePin(note.id, note.pinned);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  note.content,
                  style: AppTypography.bodySm.copyWith(height: 1.4),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.md),
                Row(
                  children: [
                    WCAvatar(
                      initials: note.author?.initials ?? '?',
                      imageUrl: note.author?.profilePhoto,
                      radius: 12,
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Text(
                      'Edited by ${note.author?.fullName ?? 'Crew'}',
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const Spacer(),
                    Text(
                      formattedDate,
                      style: AppTypography.caption.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _NotesShimmer extends StatelessWidget {
  const _NotesShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const WCShimmerLoader(height: 48),
        const SizedBox(height: AppSizes.md),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
            itemBuilder: (_, __) => const WCShimmerLoader(height: 120, radius: AppSizes.radiusMd),
          ),
        ),
      ],
    );
  }
}
