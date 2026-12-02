import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../login/login_page.dart';
import '../theme/app_theme.dart';
import 'company_code_viewmodel.dart';

class CompanyCodePage extends StatefulWidget {
  const CompanyCodePage({super.key});

  @override
  State<CompanyCodePage> createState() => _CompanyCodePageState();
}

class _CompanyCodePageState extends State<CompanyCodePage>
    with TickerProviderStateMixin {
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final CompanyCodeViewModel _viewModel = CompanyCodeViewModel();

  late final AnimationController _entranceController;
  late final AnimationController _ambientController;
  late final AnimationController _shakeController;

  late final Animation<double> _sunriseProgress;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _sunriseProgress = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.88, curve: Curves.easeOutCubic),
    );

    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.16, 0.65, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.16, 0.68, curve: Curves.easeOutCubic),
          ),
        );

    _cardFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.32, 0.88, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.32, 0.92, curve: Curves.easeOutCubic),
          ),
        );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _focusNode.dispose();
    _viewModel.dispose();
    _entranceController.dispose();
    _ambientController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final verified = await _viewModel.verifyCompanyCode(_codeController.text);
    if (!mounted) return;

    if (verified == null) {
      _shakeController.forward(from: 0);
      return;
    }

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, animation, _) =>
            LoginPage(companyCode: verified.companyCode),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _sunriseProgress,
                  _ambientController,
                ]),
                builder: (context, _) {
                  final smoothPulse = Curves.easeInOutSine.transform(
                    _ambientController.value,
                  );
                  return CustomPaint(
                    isComplex: true,
                    willChange: true,
                    painter: _LightSolarBackgroundPainter(
                      sunriseProgress: _sunriseProgress.value,
                      pulseValue: smoothPulse,
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeTransition(
                        opacity: _titleFade,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: const Column(
                            children: [
                              Text(
                                'Solaris',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Clean Energy & Field Operations',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      FadeTransition(
                        opacity: _cardFade,
                        child: SlideTransition(
                          position: _cardSlide,
                          child: AnimatedBuilder(
                            animation: _shakeController,
                            builder: (context, child) {
                              final offset =
                                  math.sin(
                                    _shakeController.value * math.pi * 4,
                                  ) *
                                  8 *
                                  (1 - _shakeController.value);
                              return Transform.translate(
                                offset: Offset(offset, 0),
                                child: child,
                              );
                            },
                            child: _buildCard(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter Company Code',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Connect to your solar workspace to continue.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              TextField(
                controller: _codeController,
                focusNode: _focusNode,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) => _viewModel.clearError(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Company Code',

                  hintStyle: const TextStyle(
                    color: AppColors.textMuted,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: const Icon(
                    Icons.apartment_rounded,
                    color: AppColors.primary,
                  ),
                  errorText: _viewModel.errorText,
                  filled: true,
                  fillColor: AppColors.primarySoft.withValues(alpha: 0.6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.8,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _viewModel.isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withValues(
                      alpha: 0.65,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: _viewModel.isLoading
                        ? const SizedBox(
                            key: ValueKey('loading'),
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            key: ValueKey('label'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Continue',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 19,
                                color: Colors.white,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LightSolarBackgroundPainter extends CustomPainter {
  const _LightSolarBackgroundPainter({
    required this.sunriseProgress,
    required this.pulseValue,
  });

  final double sunriseProgress;
  final double pulseValue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Clean light sky background
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFF3F8FF), Color(0xFFE8F1FF)],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // 2. Solar center rising smoothly near upper-center sky
    final sunY =
        size.height * 0.24 + (1.0 - sunriseProgress) * 32 - pulseValue * 6;
    final sunCenter = Offset(size.width * 0.5, sunY);

    // Outer soft sky-blue solar aura
    final outerRadius = size.width * (0.85 + pulseValue * 0.06);
    final outerGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF93C5FD).withValues(alpha: 0.28 * sunriseProgress),
          const Color(0xFFDBEAFE).withValues(alpha: 0.16 * sunriseProgress),
          const Color(0xFFEFF6FF).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: outerRadius));
    canvas.drawCircle(sunCenter, outerRadius, outerGlow);

    // Subtle concentric solar orbit rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 0; i < 3; i++) {
      final radius =
          size.width * (0.28 + i * 0.14) + (pulseValue * (6 + i * 3));
      ringPaint.color = AppColors.primary.withValues(
        alpha: (0.09 - i * 0.025) * sunriseProgress,
      );
      canvas.drawCircle(sunCenter, radius, ringPaint);
    }

    // Inner bright sun core
    final coreRadius = size.width * (0.18 + pulseValue * 0.015);
    final coreGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.95 * sunriseProgress),
          const Color(0xFFDBEAFE).withValues(alpha: 0.55 * sunriseProgress),
          const Color(0xFF93C5FD).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: coreRadius));
    canvas.drawCircle(sunCenter, coreRadius, coreGlow);

    // 3. Gentle curved light-blue solar horizon at the bottom
    final horizonApexY = size.height * 0.78;
    final hillRadius = size.width * 2.1;
    final hillCenter = Offset(size.width * 0.5, horizonApexY + hillRadius);

    final hillPaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFDBEAFE), Color(0xFFEFF6FF)],
          ).createShader(
            Rect.fromLTWH(
              0,
              horizonApexY,
              size.width,
              size.height - horizonApexY,
            ),
          );
    canvas.drawCircle(hillCenter, hillRadius, hillPaint);

    final horizonRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = AppColors.primaryBorder.withValues(
        alpha: 0.45 * sunriseProgress,
      );
    canvas.drawCircle(hillCenter, hillRadius, horizonRimPaint);
  }

  @override
  bool shouldRepaint(covariant _LightSolarBackgroundPainter oldDelegate) {
    return oldDelegate.sunriseProgress != sunriseProgress ||
        oldDelegate.pulseValue != pulseValue;
  }
}
