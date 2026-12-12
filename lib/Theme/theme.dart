import 'package:flutter/cupertino.dart';

class AppColors {
  static const backgroundwhite = CupertinoColors.white;
  static const backgroundblack = CupertinoColors.black;
  static const layering = Color.fromARGB(255, 239, 239, 239);
  static const surface = Color(0xFFF5F7F7);

  static const border = CupertinoColors.black;

  static const accent = Color(0xFF19673F);
  static const accentSoft = Color(0xFFE2F1E8);
  static const activegreen = CupertinoColors.activeGreen;
  static const activeblue = CupertinoColors.activeBlue;

  static const yellow = Color(0xFFE8E3D0);
  static const boxyellow = Color.fromARGB(255, 165, 150, 118);

  static const textPrimary = CupertinoColors.black;
  static const textSecondary = CupertinoColors.systemGrey;

  static const primarycoin = Color(0xFFE3B81C);
  static const secondarycoin = Color(0xFFB8910F);

  static const red = CupertinoColors.systemRed;
}

class AppText {
  static const title = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: AppColors.textPrimary,
  );

  static const subtitle = TextStyle(
    fontSize: 16,
    color: AppColors.textSecondary,
  );

  static const label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const indicator = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static const cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const cardSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static const caption = TextStyle(
    fontSize: 12.5,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static const button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: CupertinoColors.white,
  );

  static const error = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.red,
  );
}

class AppScaffold extends StatelessWidget {
  final Widget? header;
  final Widget body;
  final Widget? bottom;
  final List<Widget>? trailing;
  final bool showBack;

  const AppScaffold({
    super.key,
    this.header,
    required this.body,
    this.bottom,
    this.trailing,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.backgroundwhite,
      resizeToAvoidBottomInset: false,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Stack(
            children: [
              Column(
                children: [
                  if (header != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: header!,
                    ),
                    Container(
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.backgroundwhite,
                            AppColors.backgroundwhite.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ],

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: body,
                    ),
                  ),

                  if (bottom != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: bottom,
                    ),
                ],
              ),

              if (showBack)
                Positioned(
                  top: 0,
                  left: 8,
                  child: CupertinoButton(
                    padding: const EdgeInsets.all(8),
                    minimumSize: Size.zero,
                    onPressed: () => Navigator.pop(context),
                    child: const Icon(
                      CupertinoIcons.chevron_left,
                      size: 28,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

              if (trailing != null)
                Positioned(
                  top: 0,
                  left: 22,
                  right: 22,
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: trailing!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onPressed;

  const AppOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
        decoration: BoxDecoration(
          color: AppColors.backgroundwhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.backgroundwhite,
                border: Border.all(width: 1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.accent, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.cardTitle),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppText.cardSubtitle),
                ],
              ),
            ),
            const Icon(
              CupertinoIcons.chevron_right,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  final String label;
  final String placeholder;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool obscureText;

  const AppTextField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.backgroundwhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: CupertinoTextField(
            controller: controller,
            placeholder: placeholder,
            keyboardType: keyboardType,
            obscureText: obscureText,
            autocorrect: !obscureText,
            enableSuggestions: !obscureText,
            cursorColor: AppColors.accent,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: const BoxDecoration(color: CupertinoColors.transparent),
            style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
            placeholderStyle: AppText.subtitle,
          ),
        ),
      ],
    );
  }
}

class AppPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final String loadingText;

  const AppPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.loadingText = "",
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: isLoading ? null : onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(isLoading ? loadingText : text, style: AppText.button),
            if (isLoading) ...[
              const SizedBox(width: 8),
              const CupertinoActivityIndicator(
                radius: 8,
                color: CupertinoColors.white,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const AppSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.backgroundwhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class AppDashedDivider extends StatelessWidget {
  const AppDashedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 5.0;
        const dashSpace = 4.0;

        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();

        return Row(
          children: List.generate(
            count,
            (index) => Container(
              width: dashWidth,
              height: 1,
              margin: const EdgeInsets.only(right: dashSpace),
              color: AppColors.backgroundblack,
            ),
          ),
        );
      },
    );
  }
}

class AppIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onClick;

  const AppIcon({super.key, required this.icon, required this.onClick});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.backgroundblack, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.all(4),
        onPressed: onClick,
        child: Icon(icon, color: AppColors.accent, size: 24),
      ),
    );
  }
}

class EnvelopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final envelopeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(12),
    );

    final envelopePaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color.fromARGB(44, 0, 0, 0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRRect(envelopeRect, envelopePaint);
    canvas.drawRRect(envelopeRect, borderPaint);

    final foldPaint = Paint()
      ..color = AppColors.backgroundwhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final folds = Path()
      ..moveTo(0, size.height * 0.12)
      ..lineTo(size.width * 0.5, size.height * 0.85)
      ..lineTo(size.width, size.height * 0.12);

    canvas.drawPath(folds, foldPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DashedLinePainter extends CustomPainter {
  final Color color;

  const DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 7.0;
    const gap = 10.0;
    final dashCount = ((size.width + gap) / (dashWidth + gap)).floor();

    final totalWidth = dashCount * dashWidth + (dashCount - 1) * gap;
    final startX = (size.width - totalWidth) / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < dashCount; i++) {
      final left = startX + i * (dashWidth + gap);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, 0, dashWidth, size.height),
          Radius.circular(size.height / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant DashedLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
