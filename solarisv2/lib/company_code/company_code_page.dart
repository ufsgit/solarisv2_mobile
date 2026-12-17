import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import '../login/login_page.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/pulsing_loader.dart';
import '../widgets/tactile_scale.dart';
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

  String? _verifiedCompanyCode;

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
      HapticFeedback.mediumImpact();
      _shakeController.forward(from: 0);
      return;
    }
    HapticFeedback.lightImpact();

    setState(() {
      _verifiedCompanyCode = verified.companyCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.w(0.06, min: 16, max: 28);
    final verticalPadding = Responsive.h(0.03, min: 16, max: 32);
    final lottieHeight = Responsive.h(0.21, min: 130, max: 200);
    final titleSize = Responsive.sp(32, min: 26, max: 34);
    final sectionGap = Responsive.h(0.032, min: 18, max: 32);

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
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: Center(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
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
                            child: Column(
                              children: [
                                Lottie.asset(
                                  'assets/animations/solar_windmills.json',
                                  height: lottieHeight,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(
                                  height: Responsive.h(0.01, min: 6, max: 12),
                                ),
                                Text(
                                  'Solaris',
                                  style: TextStyle(
                                    fontSize: titleSize,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.6,
                                  ),
                                ),
                                const SizedBox(height: 6),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: sectionGap),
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
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    final cardPadding = Responsive.w(0.06, min: 18, max: 26);
    return Container(
      padding: EdgeInsets.all(cardPadding),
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
      child: AnimatedCrossFade(
        duration: const Duration(milliseconds: 620),
        reverseDuration: const Duration(milliseconds: 480),
        sizeCurve: Curves.easeInOutCubicEmphasized,
        firstCurve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
        secondCurve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
        alignment: Alignment.topCenter,
        crossFadeState: _verifiedCompanyCode == null
            ? CrossFadeState.showFirst
            : CrossFadeState.showSecond,
        firstChild: _buildCompanyCodeForm(),
        secondChild: _verifiedCompanyCode == null
            ? const SizedBox.shrink()
            : LoginFormContent(
                key: ValueKey(_verifiedCompanyCode),
                companyCode: _verifiedCompanyCode!,
                onChangeCompany: () {
                  HapticFeedback.selectionClick();
                  setState(() => _verifiedCompanyCode = null);
                },
                onValidationFailed: () {
                  HapticFeedback.mediumImpact();
                  _shakeController.forward(from: 0);
                },
              ),
      ),
    );
  }

  Widget _buildCompanyCodeForm() {
    final fieldGap = Responsive.h(0.024, min: 16, max: 24);
    final buttonHeight = Responsive.h(0.064, min: 48, max: 56);

    return ListenableBuilder(
      key: const ValueKey('company_code_form'),
      listenable: _viewModel,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: Responsive.h(0.015, min: 10, max: 20)),
            TextField(
              controller: _codeController,
              focusNode: _focusNode,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              onChanged: (_) => _viewModel.clearError(),
              style: const TextStyle(
                fontSize: 16,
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
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(11),
                  child: Image.asset(
                    'assets/icons/company.png',
                    width: 22,
                    height: 22,
                    color: AppColors.primary,
                  ),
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
            SizedBox(height: fieldGap),
            TactileScale(
              onTap: _viewModel.isLoading ? null : _submit,
              enableHaptic: true,
              child: Container(
                height: buttonHeight,
                decoration: BoxDecoration(
                  color: _viewModel.isLoading
                      ? AppColors.primary.withValues(alpha: 0.65)
                      : AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _viewModel.isLoading
                      ? const PulsingLoader(key: ValueKey('loading'))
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
