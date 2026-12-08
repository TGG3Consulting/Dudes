import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/locale/l10n_extension.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_metrics.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/theme_toggle_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 0;
  final _pageController = PageController();

  Future<void> _onStart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = [
      (
        title: context.l10n.onboardingSlide1Title,
        body: context.l10n.onboardingSlide1Body,
        icon: Icons.content_cut
      ),
      (
        title: context.l10n.onboardingSlide2Title,
        body: context.l10n.onboardingSlide2Body,
        icon: Icons.diamond_outlined
      ),
      (
        title: context.l10n.onboardingSlide3Title,
        body: context.l10n.onboardingSlide3Body,
        icon: Icons.shopping_bag_outlined
      ),
    ];
    final bgBase = context.c.bgBase;
    final ink = context.c.ink;
    final inkMuted = context.c.inkMuted;
    final bgOverlay = context.c.bgOverlay;
    final line = context.c.line;
    final isLast = _currentPage == slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // AppBar: logo + spacer + "Пропустить" + ThemeToggleButton
            SizedBox(
              height: AppSpace.space14,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpace.space5),
                child: Row(
                  children: [
                    Image.asset(
                      Theme.of(context).brightness == Brightness.dark
                          ? 'assets/images/dudes-logo-white.png'
                          : 'assets/images/dudes-logo-black.png',
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _onStart,
                      child: Text(
                        context.l10n.onboardingSkip,
                        style: AppText.bodySm.copyWith(color: inkMuted),
                      ),
                    ),
                    const SizedBox(width: AppSpace.space3),
                    const ThemeToggleButton(),
                  ],
                ),
              ),
            ),

            // Slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final slide = slides[index];
                  return SingleChildScrollView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpace.space5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image placeholder (300px height) — ph ph--lg
                        Container(
                          height: (MediaQuery.sizeOf(context).height * .32)
                              .clamp(140.0, 300.0),
                          margin: EdgeInsets.only(top: AppSpace.space2),
                          decoration: BoxDecoration(
                            color: bgOverlay,
                            border: Border.all(color: line),
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusLg),
                          ),
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppRadius.radiusLg),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter:
                                        _DiagonalStripePainter(color: line),
                                  ),
                                ),
                                Center(
                                  child: Icon(
                                    slide.icon,
                                    size: 48,
                                    color: context.c.inkFaint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpace.space6),

                        // Heading
                        Text(
                          slide.title.toUpperCase(),
                          style: AppText.headingLg.copyWith(color: ink),
                        ),

                        const SizedBox(height: AppSpace.space6),

                        // Body
                        Text(
                          slide.body,
                          style: AppText.bodyMd.copyWith(color: inkMuted),
                        ),

                        const SizedBox(height: AppSpace.space3),
                      ],
                    ),
                  );
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(slides.length, (i) {
                final isActive = i == _currentPage;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpace.space1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: isActive ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color:
                          isActive ? context.c.accent : (context.c.lineStrong),
                      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpace.space3),

            // Dock
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSpace.space5,
                AppSpace.space3,
                AppSpace.space5,
                AppSpace.space5 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: bgBase,
                border: Border(
                  top: BorderSide(color: line),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (isLast) {
                      _onStart();
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Text(isLast
                      ? context.l10n.onboardingButtonStart
                      : context.l10n.onboardingButtonNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagonalStripePainter extends CustomPainter {
  final Color color;
  const _DiagonalStripePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    const step = 12.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
          Offset(x, 0), Offset(x + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_DiagonalStripePainter old) => old.color != color;
}
