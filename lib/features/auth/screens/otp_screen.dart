import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../shared/widgets/wc_button.dart';
import '../providers/auth_provider.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _phoneController = TextEditingController();
  final _countryCodeController = TextEditingController(text: '+91');

  // 6 OTP controllers & focus nodes
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes =
      List.generate(6, (_) => FocusNode());

  bool _otpSent = false;
  bool _isSendingOtp = false;
  bool _isVerifying = false;
  int _countdown = 60;
  Timer? _timer;

  @override
  void dispose() {
    _phoneController.dispose();
    _countryCodeController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  Future<void> _sendOtp() async {
    final phone = _countryCodeController.text.trim() +
        _phoneController.text.trim();
    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        _errorSnackBar('Please enter your phone number'),
      );
      return;
    }

    setState(() => _isSendingOtp = true);
    try {
      await ref.read(authNotifierProvider.notifier).signInWithOtp(phone: phone);
      if (mounted) {
        setState(() => _otpSent = true);
        _startCountdown();
        // Focus first OTP box
        _otpFocusNodes[0].requestFocus();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'OTP sent to $phone',
              style: AppTypography.bodyMd.copyWith(color: Colors.white),
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          _errorSnackBar(e.toString().replaceAll('Exception: ', '')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSendingOtp = false);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        _errorSnackBar('Please enter the complete 6-digit OTP'),
      );
      return;
    }

    final phone = _countryCodeController.text.trim() +
        _phoneController.text.trim();

    setState(() => _isVerifying = true);
    try {
      await ref.read(authNotifierProvider.notifier).verifyOtp(
            phone: phone,
            token: otp,
          );
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          _errorSnackBar(e.toString().replaceAll('Exception: ', '')),
        );
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  SnackBar _errorSnackBar(String message) => SnackBar(
        content: Text(
          message,
          style: AppTypography.bodyMd.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
      );

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.textPrimary,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/auth/login'),
        ),
        title: Text(
          'Verify Phone',
          style: AppTypography.headlineSm,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppSizes.lg),

              // Header icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('📱', style: TextStyle(fontSize: 36)),
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(begin: const Offset(0.7, 0.7)),

              const SizedBox(height: AppSizes.lg),

              Text(
                _otpSent ? 'Enter Verification Code' : 'Phone Verification',
                style: AppTypography.headlineMd,
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 100.ms),

              const SizedBox(height: AppSizes.sm),

              Text(
                _otpSent
                    ? 'We sent a 6-digit code to\n${_countryCodeController.text} ${_phoneController.text}'
                    : 'Enter your phone number to receive a one-time password.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 150.ms),

              const SizedBox(height: AppSizes.xl),

              if (!_otpSent) ...[
                // Phone input section
                _PhoneInputRow(
                  countryCodeController: _countryCodeController,
                  phoneController: _phoneController,
                ).animate().fadeIn(duration: 400.ms, delay: 200.ms),

                const SizedBox(height: AppSizes.xl),

                WCButton(
                  label: 'Send OTP',
                  onPressed: _isSendingOtp ? null : _sendOtp,
                  isLoading: _isSendingOtp,
                  variant: WCButtonVariant.primary,
                ).animate().fadeIn(duration: 400.ms, delay: 250.ms),
              ] else ...[
                // OTP boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) {
                    return _OtpBox(
                      controller: _otpControllers[index],
                      focusNode: _otpFocusNodes[index],
                      onChanged: (val) => _onOtpChanged(val, index),
                    );
                  }),
                )
                    .animate()
                    .fadeIn(duration: 500.ms, delay: 100.ms)
                    .slideY(begin: 0.3, end: 0),

                const SizedBox(height: AppSizes.lg),

                // Countdown & Resend
                _countdown > 0
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: AppSizes.iconSm,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppSizes.xs),
                          Text(
                            'Resend in ${_countdown}s',
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : GestureDetector(
                        onTap: _sendOtp,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.lg,
                            vertical: AppSizes.sm,
                          ),
                          decoration: BoxDecoration(
                            border:
                                Border.all(color: AppColors.accent, width: 1.5),
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusFull),
                          ),
                          child: Text(
                            'Resend OTP',
                            style: AppTypography.labelLg.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                const SizedBox(height: AppSizes.xl),

                WCButton(
                  label: 'Verify',
                  onPressed: _isVerifying ? null : _verifyOtp,
                  isLoading: _isVerifying,
                  variant: WCButtonVariant.primary,
                ).animate().fadeIn(duration: 400.ms, delay: 200.ms),

                const SizedBox(height: AppSizes.md),

                // Change number
                TextButton(
                  onPressed: () {
                    _timer?.cancel();
                    setState(() {
                      _otpSent = false;
                      for (final c in _otpControllers) {
                        c.clear();
                      }
                    });
                  },
                  child: Text(
                    'Change phone number',
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: AppSizes.xl),

              // Security note
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(
                    color: AppColors.accent.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: AppColors.accent,
                      size: AppSizes.iconMd,
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Text(
                        'Your phone number is secure and will never be shared.',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Phone input row ────────────────────────────────────────────
class _PhoneInputRow extends StatelessWidget {
  final TextEditingController countryCodeController;
  final TextEditingController phoneController;

  const _PhoneInputRow({
    required this.countryCodeController,
    required this.phoneController,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Country code box
        Container(
          width: 72,
          height: AppSizes.inputHeight,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Center(
            child: TextField(
              controller: countryCodeController,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.phone,
              style: AppTypography.titleMd.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
        ),

        const SizedBox(width: AppSizes.sm),

        // Phone number field
        Expanded(
          child: Container(
            height: AppSizes.inputHeight,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                style: AppTypography.bodyMd,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Phone number',
                  hintStyle: AppTypography.bodyMd.copyWith(
                    color: AppColors.textHint,
                  ),
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Single OTP digit box ───────────────────────────────────────
class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 46,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(
          color: focusNode.hasFocus
              ? AppColors.accent
              : controller.text.isNotEmpty
                  ? AppColors.primary
                  : AppColors.border,
          width: focusNode.hasFocus ? 2 : 1.5,
        ),
        boxShadow: focusNode.hasFocus
            ? [
                BoxShadow(
                  color: AppColors.accent.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTypography.headlineMd.copyWith(
          color: AppColors.primary,
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          counterText: '',
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ),
      ),
    );
  }
}
