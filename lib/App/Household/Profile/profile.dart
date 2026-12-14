import 'package:flutter/cupertino.dart';

// Language
import 'package:public_health/l10n/app_localizations.dart';

// Theme
import 'package:public_health/Theme/theme.dart';
import 'package:public_health/Language/language_switcher.dart';

// Provider :
import 'package:provider/provider.dart';
import 'package:public_health/Providers/User/user.dart';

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

          // Profile Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.backgroundwhite,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border, width: 1.2),
                      ),
                      child: const Icon(
                        CupertinoIcons.person,
                        size: 29,
                        color: AppColors.accent,
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userProvider.username ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.cardTitle.copyWith(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Row(
                            children: [
                              const Icon(
                                CupertinoIcons.phone,
                                size: 14,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  '+91 ${userProvider.phoneno ?? ''}',
                                  style: AppText.cardSubtitle.copyWith(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Container(height: 1, color: AppColors.border),

                const SizedBox(height: 16),

                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.house,
                      size: 19,
                      color: AppColors.accent,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        l10n.householdAccount,
                        style: AppText.label.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const Icon(
                      CupertinoIcons.checkmark_circle_fill,
                      size: 18,
                      color: AppColors.accent,
                    ),
                  ],
                ),
              ],
            ),
          ),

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
