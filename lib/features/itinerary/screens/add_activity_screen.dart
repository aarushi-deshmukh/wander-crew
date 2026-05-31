import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_text_field.dart';
import '../providers/itinerary_provider.dart';

class AddActivityScreen extends ConsumerStatefulWidget {
  final String tripId;
  const AddActivityScreen({super.key, required this.tripId});

  @override
  ConsumerState<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends ConsumerState<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _bookingLinkController = TextEditingController();

  int _selectedDay = 1;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _bookingLinkController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return 'Not Set';
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final startStr = _startTime != null ? _formatTimeOfDay(_startTime) : null;
      final endStr = _endTime != null ? _formatTimeOfDay(_endTime) : null;

      await ref.read(itineraryProvider(widget.tripId).notifier).addActivity(
            dayNumber: _selectedDay,
            activityName: _nameController.text.trim(),
            description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
            location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
            startTime: startStr,
            endTime: endStr,
            bookingLink: _bookingLinkController.text.trim().isEmpty ? null : _bookingLinkController.text.trim(),
          );

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add activity: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
        title: Text('Add Activity', style: AppTypography.titleLg),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Day Selector dropdown
              Text('Select Day', style: AppTypography.titleMd),
              const SizedBox(height: AppSizes.sm),
              DropdownButtonFormField<int>(
                value: _selectedDay,
                decoration: InputDecoration(
                  fillColor: AppColors.surface,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                items: List.generate(10, (index) => index + 1).map((day) {
                  return DropdownMenuItem<int>(
                    value: day,
                    child: Text('Day $day', style: AppTypography.bodyMd),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedDay = val);
                  }
                },
              ),

              const SizedBox(height: AppSizes.lg),

              // Activity Name
              Text('Activity Name *', style: AppTypography.titleMd),
              const SizedBox(height: AppSizes.sm),
              WCTextField(
                controller: _nameController,
                hint: 'e.g. Scuba Diving, Dinner at Warung',
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter an activity name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSizes.lg),

              // Location
              Text('Location', style: AppTypography.titleMd),
              const SizedBox(height: AppSizes.sm),
              WCTextField(
                controller: _locationController,
                hint: 'e.g. Nusa Dua Beach, Ubud Centre',
                prefixIcon: Icons.location_on_outlined,
              ),

              const SizedBox(height: AppSizes.lg),

              // Times Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start Time', style: AppTypography.titleMd),
                        const SizedBox(height: AppSizes.sm),
                        InkWell(
                          onTap: () => _selectTime(true),
                          child: Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_outlined, color: AppColors.textTertiary),
                                const SizedBox(width: AppSizes.sm),
                                Text(
                                  _startTime != null ? _formatTimeOfDay(_startTime) : 'Select Start',
                                  style: AppTypography.bodyMd.copyWith(
                                    color: _startTime != null ? AppColors.textPrimary : AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('End Time', style: AppTypography.titleMd),
                        const SizedBox(height: AppSizes.sm),
                        InkWell(
                          onTap: () => _selectTime(false),
                          child: Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_outlined, color: AppColors.textTertiary),
                                const SizedBox(width: AppSizes.sm),
                                Text(
                                  _endTime != null ? _formatTimeOfDay(_endTime) : 'Select End',
                                  style: AppTypography.bodyMd.copyWith(
                                    color: _endTime != null ? AppColors.textPrimary : AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.lg),

              // Booking Link
              Text('Booking / Ticket Link', style: AppTypography.titleMd),
              const SizedBox(height: AppSizes.sm),
              WCTextField(
                controller: _bookingLinkController,
                hint: 'e.g. https://klook.com/activity/...',
                prefixIcon: Icons.link_rounded,
                keyboardType: TextInputType.url,
              ),

              const SizedBox(height: AppSizes.lg),

              // Description
              Text('Notes / Description', style: AppTypography.titleMd),
              const SizedBox(height: AppSizes.sm),
              WCTextField(
                controller: _descriptionController,
                hint: 'Add description, booking details, what to wear...',
                maxLines: 3,
              ),

              const SizedBox(height: AppSizes.xxl),

              WCButton(
                label: 'Add to Itinerary 🗺️✨',
                isLoading: _isLoading,
                onPressed: _submitForm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
