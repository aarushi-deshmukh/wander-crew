import 'package:flutter/material.dart';
import '../../constants/colors.dart';

class TripVaultPage extends StatelessWidget {
  const TripVaultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      /// APP BAR
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: AppColors.textPrimary,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Trip Vault",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            color: AppColors.textPrimary,
            onPressed: () {},
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// FILTER CHIPS
            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: const [
                  VaultChip(title: "All Docs", selected: true),
                  VaultChip(title: "Tickets"),
                  VaultChip(title: "Bookings"),
                  VaultChip(title: "Ideas"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// UPLOAD CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.accentMedium.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.surface,
                    child: Icon(
                      Icons.cloud_upload_outlined,
                      color: AppColors.accentDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Add new document",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "PDF, JPG, PNG supported",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 25),

            /// PINNED SECTION
            const SectionTitle("PINNED"),
            const SizedBox(height: 10),

            VaultTile(
              icon: Icons.flight,
              iconBg: AppColors.accentLight,
              title: "Flight to Zurich",
              subtitle: "LX135 • Nov 3, 08:30",
            ),

            VaultTile(
              icon: Icons.bed,
              iconBg: AppColors.hoverLight,
              title: "Alpine Lodge Booking",
              subtitle: "Check-in: Nov 3 • #BK8922",
            ),

            const SizedBox(height: 25),

            /// RECENT UPLOADS SECTION
            const SectionTitle("RECENT UPLOADS"),
            const SizedBox(height: 10),

            VaultTile(
              icon: Icons.shield,
              iconBg: AppColors.mediumBeige,
              title: "Travel Insurance",
              subtitle: "Policy #TRV-9922",
            ),

            VaultTile(
              icon: Icons.confirmation_num,
              iconBg: AppColors.khaki,
              title: "Glacier Express Pass",
              subtitle: "4 Adults • Nov 5",
            ),
          ],
        ),
      ),
    );
  }
}

///// CHIP WIDGET
class VaultChip extends StatelessWidget {
  final String title;
  final bool selected;

  const VaultChip({
    super.key,
    required this.title,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Chip(
        label: Text(title),
        backgroundColor:
        selected ? AppColors.primary : AppColors.accentLight,
        labelStyle: TextStyle(
          color: selected ? AppColors.textOnBrown : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
    );
  }
}

///// SECTION TITLE
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textTertiary,
        letterSpacing: 1,
      ),
    );
  }
}

///// VAULT TILE
class VaultTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;

  const VaultTile({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          /// ICON
          CircleAvatar(
            radius: 22,
            backgroundColor: iconBg,
            child: Icon(
              icon,
              color: AppColors.accentDark,
            ),
          ),

          const SizedBox(width: 14),

          /// TEXT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          /// MENU
          Icon(
            Icons.more_vert,
            color: AppColors.textTertiary,
          )
        ],
      ),
    );
  }
}
