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

// Assets :
import 'package:public_health/assetmaper.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logOut(BuildContext context, UserProvider user) async {
    Logger.instance.stop();
    await user.logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      CupertinoPageRoute(builder: (_) => const Portal()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userProvider = Provider.of<UserProvider>(context);

    return AppScaffold(
      trailing: [Spacer(), LanguageSwitcher()],
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),

            WorkerIdCard(userProvider: userProvider),

            const SizedBox(height: 32),

            Text(l10n.account, style: AppText.label),
            const SizedBox(height: 12),

            _ProfileOption(
              icon: CupertinoIcons.person,
              title: l10n.personalInformation,
              onPressed: () {},
            ),

            const SizedBox(height: 8),

            _ProfileOption(
              icon: CupertinoIcons.lock,
              title: l10n.changePassword,
              onPressed: () {},
            ),

            const SizedBox(height: 24),

            _ProfileOption(
              icon: CupertinoIcons.square_arrow_right,
              title: l10n.logOut,
              onPressed: () => _logOut(context, userProvider),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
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

class WorkerIdCard extends StatelessWidget {
  const WorkerIdCard({super.key, required this.userProvider});

  final UserProvider userProvider;

  static const double _maxWidth = 300;

  static String _clean(String? value) =>
      (value == null || value.trim().isEmpty) ? '—' : value.trim();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final name = _clean(userProvider.username);
    final workerId = _clean(userProvider.workerid).toUpperCase();
    final rawPhone = userProvider.phoneno;

    final phone = (rawPhone == null || rawPhone.isEmpty)
        ? '—'
        : '+91 $rawPhone';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.layering,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _HolderTop(),

              Padding(
                padding: const EdgeInsets.fromLTRB(7, 0, 7, 7),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 15, 12, 14),
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CardHeader(title: l10n.workerIdentification, l10n: l10n),

                      const SizedBox(height: 11),

                      const AppDashedDivider(),

                      const SizedBox(height: 11),

                      _TaglineRow(l10n: l10n),

                      const SizedBox(height: 17),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const _Photo(),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _IdentityField(
                                  label: l10n.nameLabel,
                                  value: name,
                                ),

                                const SizedBox(height: 10),

                                _IdentityField(
                                  label: l10n.phoneLabel,
                                  value: phone,
                                ),

                                const SizedBox(height: 10),

                                _IdentityField(
                                  label: l10n.workerId,
                                  value: workerId,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      const AppDashedDivider(),

                      const SizedBox(height: 12),

                      _CardFooter(workerId: workerId, l10n: l10n),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HolderTop extends StatelessWidget {
  const _HolderTop();

  static Widget _hole() => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.backgroundwhite,
      border: Border.all(color: AppColors.border),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _hole(),

          Container(
            width: 65,
            height: 15,
            decoration: BoxDecoration(
              color: AppColors.backgroundwhite,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
          ),

          _hole(),
        ],
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.title, required this.l10n});

  final String title;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title.toUpperCase(),
            softWrap: true,
            style: AppText.title.copyWith(
              fontSize: 17,
              height: 1.15,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
        ),

        const SizedBox(width: 5),

        _VerifiedTag(l10n: l10n),
      ],
    );
  }
}

class _VerifiedTag extends StatelessWidget {
  const _VerifiedTag({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          CupertinoIcons.checkmark_seal_fill,
          size: 12,
          color: AppColors.accent,
        ),

        const SizedBox(width: 4),

        Text(
          l10n.verified,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }
}

class _TaglineRow extends StatelessWidget {
  const _TaglineRow({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            l10n.workerTagline,
            softWrap: true,
            style: const TextStyle(
              fontSize: 10,
              height: 1.3,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(width: 6),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${l10n.roleLabel} :',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(width: 5),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(color: AppColors.backgroundblack),

              child: Text(
                l10n.workerCardRole,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.backgroundwhite,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.backgroundwhite,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox.expand(
          child: Transform.scale(
            scale: 1.5,
            child: Image.asset(AssetMapper.workerprofile, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}

class _IdentityField extends StatelessWidget {
  const _IdentityField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          softWrap: true,
          style: const TextStyle(
            fontSize: 9,
            height: 1.2,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          value,
          softWrap: true,
          style: AppText.title.copyWith(
            fontSize: 14,
            height: 1.25,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}

class _CardFooter extends StatelessWidget {
  const _CardFooter({required this.workerId, required this.l10n});

  final String workerId;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.workerCardDescription,
          softWrap: true,
          style: const TextStyle(
            fontSize: 9,
            height: 1.4,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
            color: AppColors.textPrimary,
          ),
        ),

        if (workerId != '—') ...[
          const SizedBox(height: 11),

          Center(
            child: SizedBox(
              width: 175,
              height: 38,
              child: BarcodeWidget(
                barcode: Barcode.code128(),
                data: workerId,
                color: AppColors.backgroundblack,
                backgroundColor: const Color(0x00000000),
                drawText: false,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
