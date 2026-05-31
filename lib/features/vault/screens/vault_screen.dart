import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/wc_card.dart';

// Mock vault provider (replace with real provider when available)
final _mockVaultDocs = [
  VaultDocument(
    id: '1',
    tripId: 'trip1',
    uploadedBy: 'u1',
    fileUrl: 'https://example.com/ticket.pdf',
    category: 'flight',
    title: 'IndiGo Flight 6E-234',
    extractedDetails: {'flight': 'DEL → BOM', 'date': '12 Jun 2025'},
    isPinned: true,
    uploadedAt: DateTime(2025, 5, 10),
  ),
  VaultDocument(
    id: '2',
    tripId: 'trip1',
    uploadedBy: 'u2',
    fileUrl: 'https://example.com/hotel.pdf',
    category: 'hotel',
    title: 'The Ritz-Carlton Bali',
    extractedDetails: {'check_in': '13 Jun', 'check_out': '17 Jun'},
    isPinned: true,
    uploadedAt: DateTime(2025, 5, 12),
  ),
  VaultDocument(
    id: '3',
    tripId: 'trip1',
    uploadedBy: 'u1',
    fileUrl: 'https://example.com/visa.pdf',
    category: 'visa',
    title: 'Indonesia Visa Approval',
    isPinned: false,
    uploadedAt: DateTime(2025, 5, 15),
  ),
  VaultDocument(
    id: '4',
    tripId: 'trip1',
    uploadedBy: 'u3',
    fileUrl: 'https://example.com/insurance.pdf',
    category: 'insurance',
    title: 'Travel Insurance Policy',
    isPinned: false,
    uploadedAt: DateTime(2025, 5, 18),
  ),
  VaultDocument(
    id: '5',
    tripId: 'trip1',
    uploadedBy: 'u2',
    fileUrl: 'https://example.com/train.pdf',
    category: 'transport',
    title: 'Shinkansen Rail Pass',
    isPinned: false,
    uploadedAt: DateTime(2025, 5, 20),
  ),
];

class VaultScreen extends ConsumerStatefulWidget {
  final String tripId;
  const VaultScreen({super.key, required this.tripId});

  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen> {
  String _selectedCategory = 'all';
  final _searchController = TextEditingController();
  bool _showSearch = false;

  static const _categories = [
    ('all', 'All', ''),
    ('flight', 'Flights', '✈️'),
    ('hotel', 'Hotels', '🏨'),
    ('transport', 'Transport', '🚆'),
    ('activity', 'Activities', '🎟️'),
    ('visa', 'Visa', '📄'),
    ('insurance', 'Insurance', '🛡️'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VaultDocument> get _filteredDocs {
    var docs = _mockVaultDocs;
    if (_selectedCategory != 'all') {
      docs = docs.where((d) => d.category == _selectedCategory).toList();
    }
    if (_searchController.text.isNotEmpty) {
      final q = _searchController.text.toLowerCase();
      docs = docs.where((d) => d.title.toLowerCase().contains(q)).toList();
    }
    return docs;
  }

  List<VaultDocument> get _pinnedDocs => _filteredDocs.where((d) => d.isPinned).toList();
  List<VaultDocument> get _recentDocs => _filteredDocs.where((d) => !d.isPinned).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                style: AppTypography.bodyMd,
                decoration: InputDecoration(
                  hintText: 'Search documents...',
                  hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textHint),
                  border: InputBorder.none,
                ),
              )
            : Text('Trip Vault', style: AppTypography.headlineSm),
        actions: [
          IconButton(
            icon: Icon(
              _showSearch ? Icons.close_rounded : Icons.search_rounded,
              color: AppColors.textPrimary,
            ),
            onPressed: () => setState(() {
              _showSearch = !_showSearch;
              if (!_showSearch) _searchController.clear();
            }),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Upload card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding, AppSizes.md, AppSizes.pagePadding, AppSizes.sm,
              ),
              child: _UploadCard(
                onTap: () => _showUploadSheet(context),
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),
          ),

          // Category chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                itemBuilder: (context, i) {
                  final cat = _categories[i];
                  final isSelected = _selectedCategory == cat.$1;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        cat.$3.isEmpty ? cat.$2 : '${cat.$3} ${cat.$2}',
                        style: AppTypography.labelMd.copyWith(
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSizes.md)),

          // Pinned section
          if (_pinnedDocs.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                child: Row(
                  children: [
                    const Text('📌', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: AppSizes.xs),
                    Text('Pinned', style: AppTypography.headlineSm),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding, vertical: AppSizes.xs,
                  ),
                  child: _DocumentTile(
                    doc: _pinnedDocs[i],
                    onTap: () => _showDocPreview(context, _pinnedDocs[i]),
                  ),
                ).animate(delay: (i * 60).ms).fadeIn().slideX(begin: 0.1),
                childCount: _pinnedDocs.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSizes.md)),
          ],

          // Recent uploads section
          if (_recentDocs.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                child: Row(
                  children: [
                    const Icon(Icons.access_time_rounded, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: AppSizes.xs),
                    Text('Recent Uploads', style: AppTypography.headlineSm),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding, vertical: AppSizes.xs,
                  ),
                  child: _DocumentTile(
                    doc: _recentDocs[i],
                    onTap: () => _showDocPreview(context, _recentDocs[i]),
                  ),
                ).animate(delay: (i * 60).ms).fadeIn().slideX(begin: 0.1),
                childCount: _recentDocs.length,
              ),
            ),
          ],

          if (_filteredDocs.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('📁', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: AppSizes.md),
                    Text('No documents found', style: AppTypography.headlineSm),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      'Upload your tickets, bookings, and more',
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSizes.xxl)),
        ],
      ),
    );
  }

  void _showUploadSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLg)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            Text('Upload Document', style: AppTypography.headlineSm),
            const SizedBox(height: AppSizes.lg),
            _UploadOption(icon: Icons.camera_alt_rounded, label: 'Take Photo', onTap: () => Navigator.pop(ctx)),
            _UploadOption(icon: Icons.photo_library_rounded, label: 'Choose from Gallery', onTap: () => Navigator.pop(ctx)),
            _UploadOption(icon: Icons.file_present_rounded, label: 'Upload PDF/File', onTap: () => Navigator.pop(ctx)),
            const SizedBox(height: AppSizes.md),
          ],
        ),
      ),
    );
  }

  void _showDocPreview(BuildContext context, VaultDocument doc) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLg)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              Row(
                children: [
                  _CategoryCircle(category: doc.category, size: 52),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doc.title, style: AppTypography.headlineSm),
                        Text(
                          doc.category.toUpperCase(),
                          style: AppTypography.labelSm.copyWith(color: AppColors.accent),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    doc.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                    color: doc.isPinned ? AppColors.warning : AppColors.textTertiary,
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.lg),
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(VaultDocument.categoryEmoji(doc.category), style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: AppSizes.sm),
                    Text('Document Preview', style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (doc.extractedDetails != null) ...[
                const SizedBox(height: AppSizes.lg),
                Text('Details', style: AppTypography.titleSm),
                const SizedBox(height: AppSizes.sm),
                ...doc.extractedDetails!.entries.map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text('${e.key}: ', style: AppTypography.labelMd),
                      Text(e.value.toString(), style: AppTypography.bodyMd),
                    ],
                  ),
                )),
              ],
              const SizedBox(height: AppSizes.lg),
              Text(
                'Uploaded ${_formatDate(doc.uploadedAt)}',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSizes.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Open Full Document'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

class _UploadCard extends StatelessWidget {
  final VoidCallback onTap;

  const _UploadCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: AppColors.accent.withOpacity(0.4),
            width: 1.5,
            style: BorderStyle.none,
          ),
          boxShadow: [
            BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.sm),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: const Icon(Icons.upload_rounded, color: AppColors.accent, size: 24),
            ),
            const SizedBox(width: AppSizes.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add Document', style: AppTypography.titleMd),
                Text('Flights, hotels, visas & more', style: AppTypography.bodyXs),
              ],
            ),
            const Spacer(),
            const Icon(Icons.add_circle_outline_rounded, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}

class _CategoryCircle extends StatelessWidget {
  final String category;
  final double size;

  const _CategoryCircle({required this.category, this.size = 44});

  static const _colors = {
    'flight': AppColors.catTravel,
    'hotel': AppColors.catStay,
    'transport': AppColors.catTravel,
    'activity': AppColors.catActivities,
    'visa': AppColors.catMisc,
    'insurance': AppColors.catStay,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[category] ?? AppColors.catMisc;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          VaultDocument.categoryEmoji(category),
          style: TextStyle(fontSize: size * 0.45),
        ),
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  final VaultDocument doc;
  final VoidCallback onTap;

  const _DocumentTile({required this.doc, required this.onTap});

  String get _subtitle {
    if (doc.extractedDetails != null && doc.extractedDetails!.isNotEmpty) {
      return doc.extractedDetails!.values.first.toString();
    }
    return doc.uploader?.fullName ?? 'Unknown uploader';
  }

  String _formatDate(DateTime dt) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return WCCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.md),
      child: Row(
        children: [
          _CategoryCircle(category: doc.category),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.title, style: AppTypography.titleSm, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(_subtitle, style: AppTypography.bodyXs, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  _formatDate(doc.uploadedAt),
                  style: AppTypography.bodyXs.copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
          if (doc.isPinned)
            const Padding(
              padding: EdgeInsets.only(right: AppSizes.xs),
              child: Icon(Icons.push_pin_rounded, size: 14, color: AppColors.warning),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AppColors.textTertiary, size: 18),
            onSelected: (val) {},
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'pin', child: Text('Pin / Unpin')),
              const PopupMenuItem(value: 'share', child: Text('Share')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class _UploadOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _UploadOption({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(AppSizes.sm),
        decoration: BoxDecoration(
          color: AppColors.accentLight,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        child: Icon(icon, color: AppColors.accent),
      ),
      title: Text(label, style: AppTypography.bodyMd),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textTertiary),
      onTap: onTap,
    );
  }
}
