import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

// Theme :
import 'package:public_health/Theme/theme.dart';

// Language :
import 'package:public_health/Language/language_switcher.dart';
import 'package:public_health/l10n/app_localizations.dart';

// Provider :
import 'package:public_health/Providers/User/user.dart';

// Services :
import 'package:public_health/Services/Notifications/notifications.dart';

// API :
import 'package:public_health/Services/API/Household/api_service.dart';

class NotificationDetailPage extends StatefulWidget {
  final AppNotification notification;
  final String time;
  final IconData icondata;

  const NotificationDetailPage({
    super.key,
    required this.notification,
    required this.time,
    required this.icondata,
  });

  @override
  State<NotificationDetailPage> createState() => _NotificationDetailPageState();
}

class _NotificationDetailPageState extends State<NotificationDetailPage> {
  bool _isMarkingAsRead = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markAsRead();
    });
  }

  Future<void> _markAsRead() async {
    if (widget.notification.isRead || _isMarkingAsRead) return;

    setState(() {
      _isMarkingAsRead = true;
    });

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      final response = await ApiService.markNotificationAsRead(
        userprovider: userProvider,
        notificationId: widget.notification.id,
      );

      if (!mounted) return;

      if (response['status'] == true) {
        setState(() {
          widget.notification.isRead = true;
        });
      }
    } catch (e) {
      debugPrint('Failed to mark notification as read: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isMarkingAsRead = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final content =
        widget.notification.language[l10n.localeName] ??
        widget.notification.language['en'] ??
        (widget.notification.language.isNotEmpty
            ? widget.notification.language.values.first
            : null);

    return AppScaffold(
      showBack: true,
      trailing: [const Spacer(), LanguageSwitcher()],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),
          Text(
            l10n.notificationsTitle,
            style: AppText.title.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 400),
                              child: SizedBox(
                                width: double.infinity,
                                height: 340,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Positioned(
                                      left: 24,
                                      right: -8,
                                      bottom: 0,
                                      height: 190,
                                      child: CustomPaint(
                                        painter: EnvelopePainter(),
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      left: 8,
                                      right: 8,
                                      height: 275,
                                      child: Container(
                                        padding: const EdgeInsets.all(22),
                                        decoration: BoxDecoration(
                                          color: AppColors.backgroundwhite,
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          border: Border.all(
                                            color: AppColors.border,
                                            width: 1,
                                          ),

                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.backgroundblack
                                                  .withValues(alpha: 0.09),
                                              blurRadius: 16,
                                              offset: const Offset(0, 9),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 44,
                                                  height: 44,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          14,
                                                        ),
                                                    border: Border.all(
                                                      color: AppColors.border,
                                                      width: 1,
                                                    ),
                                                  ),
                                                  child: Icon(
                                                    widget.icondata,
                                                    size: 24,
                                                    color: AppColors.accent,
                                                  ),
                                                ),
                                                const Spacer(),
                                                Flexible(
                                                  child: Text(
                                                    widget.time,
                                                    textAlign: TextAlign.end,
                                                    style: AppText.caption
                                                        .copyWith(
                                                          color:
                                                              AppColors.accent,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 12,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 22),
                                            Text(
                                              content?.title ?? '',
                                              style: AppText.title.copyWith(
                                                fontSize: 21,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: -0.5,
                                                height: 1.2,
                                              ),
                                            ),
                                            const SizedBox(height: 13),
                                            SizedBox(
                                              width: 200,
                                              height: 2,
                                              child: CustomPaint(
                                                painter: DashedLinePainter(
                                                  color: const Color.fromARGB(
                                                    255,
                                                    177,
                                                    177,
                                                    177,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 18),
                                            Expanded(
                                              child: SingleChildScrollView(
                                                physics:
                                                    const BouncingScrollPhysics(),
                                                child: Text(
                                                  content?.description ?? '',
                                                  style: AppText.subtitle
                                                      .copyWith(
                                                        color: AppColors
                                                            .textPrimary,
                                                        height: 1.55,
                                                      ),
                                                ),
                                              ),
                                            ),
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: Icon(
                                                CupertinoIcons.heart_fill,
                                                color: AppColors.accent
                                                    .withValues(alpha: 0.65),
                                                size: 18,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'Together, let\'s keep our community clean.',
                              textAlign: TextAlign.center,
                              style: AppText.caption.copyWith(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
