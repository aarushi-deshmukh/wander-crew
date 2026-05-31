import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/trip_member.dart';
import '../../../shared/widgets/wc_avatar.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_text_field.dart';
import '../../trips/providers/trips_provider.dart';

class CrewScreen extends ConsumerStatefulWidget {
  final String tripId;
  const CrewScreen({super.key, required this.tripId});

  @override
  ConsumerState<CrewScreen> createState() => _CrewScreenState();
}

class _CrewScreenState extends ConsumerState<CrewScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _shareInviteLink() {
    final inviteLink = 'https://wandercrew.app/invite/${widget.tripId}';
    Share.share(
      'Join my WanderCrew trip and let\'s plan together! ✈️🗺️\n$inviteLink',
      subject: 'Join WanderCrew!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(tripMembersProvider(widget.tripId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: AppSizes.iconSm, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Trip Crew', style: AppTypography.titleLg),
        centerTitle: true,
      ),
      body: membersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error loading crew: $e')),
        data: (members) {
          final filteredMembers = members.where((m) {
            final name = m.profile?.fullName.toLowerCase() ?? '';
            final username = m.profile?.username.toLowerCase() ?? '';
            final query = _searchQuery.toLowerCase();
            return name.contains(query) || username.contains(query);
          }).toList();

          return Column(
            children: [
              // ── Invite Friends Section (Top) ───────────────
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.all(AppSizes.pagePadding),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSizes.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Invite Friends to Crew ✈️',
                                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Share this private link to add friends to this trip.',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSizes.md),
                          IconButton(
                            icon: const Icon(Icons.share_outlined, color: AppColors.accent),
                            onPressed: _shareInviteLink,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.accentLight.withValues(alpha: 0.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    
                    // Search bar
                    WCTextField(
                      controller: _searchController,
                      hint: 'Search crew members...',
                      prefixIcon: Icons.search_rounded,
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                    ),
                  ],
                ),
              ),

              // ── Stats Summary Row ──────────────────────────
              Padding(
                padding: const EdgeInsets.all(AppSizes.pagePadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard('${members.length}', 'Crew Members', '👥'),
                    _buildStatCard('6', 'Trips Combined', '🌎'),
                    _buildStatCard('18', 'Countries Visited', '✈️'),
                  ],
                ),
              ).animate().fadeIn(duration: 350.ms),

              // ── Crew List ──────────────────────────────────
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                  itemCount: filteredMembers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSizes.sm),
                  itemBuilder: (context, index) {
                    final member = filteredMembers[index];
                    final profile = member.profile;
                    final role = member.role;

                    return Card(
                      color: AppColors.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: ListTile(
                        leading: WCAvatar(
                          initials: profile?.initials ?? '?',
                          imageUrl: profile?.profilePhoto,
                          radius: 20,
                        ),
                        title: Row(
                          children: [
                            Text(
                              profile?.fullName ?? 'Wanderer',
                              style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: AppSizes.sm),
                            _buildRoleBadge(role),
                          ],
                        ),
                        subtitle: Text(
                          profile?.username ?? '',
                          style: AppTypography.caption,
                        ),
                        trailing: role != 'owner' 
                            ? PopupMenuButton<String>(
                                onSelected: (val) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Action "$val" on ${profile?.fullName ?? 'member'}')),
                                  );
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'make_admin',
                                    child: Text('Make Admin 🛡️'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'remove',
                                    child: Text(
                                      'Remove from Crew 🚨',
                                      style: TextStyle(color: AppColors.error),
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ).animate(delay: (index * 50).ms).fadeIn(duration: 300.ms).slideY(begin: 0.1);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String value, String label, String emoji) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text(value, style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.caption.copyWith(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    Color bg;
    Color fg;
    String label;

    switch (role.toLowerCase()) {
      case 'owner':
        bg = AppColors.primary.withValues(alpha: 0.15);
        fg = AppColors.primary;
        label = 'Owner 👑';
        break;
      case 'admin':
        bg = AppColors.accent.withValues(alpha: 0.15);
        fg = AppColors.accent;
        label = 'Admin 🛡️';
        break;
      default:
        bg = AppColors.textTertiary.withValues(alpha: 0.1);
        fg = AppColors.textSecondary;
        label = 'Member';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusXs),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: fg,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
