import 'package:flutter/cupertino.dart';
import 'package:barcode_widget/barcode_widget.dart';

// Theme :
import 'package:public_health/Theme/theme.dart';

// Language :
import 'package:public_health/l10n/app_localizations.dart';
import 'package:public_health/Language/language_switcher.dart';

// Provider :
import 'package:provider/provider.dart';
import 'package:public_health/Providers/User/user.dart';

// Logger :
import 'package:public_health/Services/Logger/logger.dart';

// Portal :
import 'package:public_health/Portal/portal.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userProvider = Provider.of<UserProvider>(context);

    return AppScaffold(
      trailing: [Spacer(), LanguageSwitcher()],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),

          WorkerIdCard(userProvider: userProvider),

          const SizedBox(height: 40),

          Text(l10n.account, style: AppText.label),

          const SizedBox(height: 12),

          _ProfileOption(
            icon: CupertinoIcons.person,
            title: l10n.personalInformation,
            onPressed: () {},
          ),

          const SizedBox(height: 6),

          _ProfileOption(
            icon: CupertinoIcons.lock,
            title: l10n.changePassword,
            onPressed: () {},
          ),

          const SizedBox(height: 30),

          _ProfileOption(
            icon: CupertinoIcons.square_arrow_right,
            title: l10n.logOut,
            onPressed: () async {
              Logger.instance.stop();
              await userProvider.logout();

              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const Portal()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onPressed;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.backgroundwhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.accent),

            const SizedBox(width: 14),

            Expanded(child: Text(title, style: AppText.label)),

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

/// Worker ID Card :
class WorkerIdCard extends StatelessWidget {
  const WorkerIdCard({super.key, required this.userProvider});

  final UserProvider userProvider;

  static String _clean(String? v) =>
      (v == null || v.trim().isEmpty) ? '—' : v.trim();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final name = _clean(userProvider.username);
    final workerId = _clean(userProvider.workerid).toUpperCase();

    final phone =
        (userProvider.phoneno == null || userProvider.phoneno!.isEmpty)
        ? '—'
        : '+91 ${userProvider.phoneno}';

    final deep = Color.lerp(AppColors.accent, const Color(0xFF000000), 0.4)!;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.accent, deep],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withOpacity(0.35),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                // Decorative blobs
                Positioned(
                  top: -60,
                  right: -50,
                  child: _Blob(
                    size: 180,
                    color: AppColors.yellow.withOpacity(0.22),
                  ),
                ),

                Positioned(
                  bottom: -70,
                  left: -60,
                  child: _Blob(
                    size: 190,
                    color: AppColors.backgroundwhite.withOpacity(0.06),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.workerIdentification.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.6,
                                color: AppColors.backgroundwhite.withOpacity(
                                  0.75,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          const _VerifiedPill(),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Avatar + name + phone
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const _Avatar(),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.cardTitle.copyWith(
                                    fontSize: 22,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.backgroundwhite,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.backgroundwhite
                                        .withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        CupertinoIcons.phone_fill,
                                        size: 12,
                                        color: AppColors.yellow,
                                      ),

                                      const SizedBox(width: 6),

                                      Flexible(
                                        child: Text(
                                          phone,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.4,
                                            color: AppColors.backgroundwhite,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Glass ID panel
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundwhite.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.backgroundwhite.withOpacity(0.16),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.workerId.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                                color: AppColors.backgroundwhite.withOpacity(
                                  0.65,
                                ),
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              workerId,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.cardTitle.copyWith(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 3,
                                color: AppColors.yellow,
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Real Code 128 Barcode
                            SizedBox(
                              height: 40,
                              width: double.infinity,
                              child: workerId == '—'
                                  ? const SizedBox.shrink()
                                  : BarcodeWidget(
                                      barcode: Barcode.code128(),
                                      data: workerId,
                                      color: AppColors.backgroundwhite,
                                      backgroundColor: const Color(0x00000000),
                                      drawText: false,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _VerifiedPill extends StatelessWidget {
  const _VerifiedPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.checkmark_seal_fill,
            size: 14,
            color: AppColors.accent,
          ),

          const SizedBox(width: 5),

          Text(
            'VERIFIED',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.yellow, AppColors.yellow.withOpacity(0.4)],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.backgroundwhite,
        ),
        child: Icon(
          CupertinoIcons.person_fill,
          size: 40,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
