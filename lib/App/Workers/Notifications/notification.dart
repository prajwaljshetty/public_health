import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// Theme :
import 'package:public_health/Theme/theme.dart';

// Language :
import 'package:public_health/Language/language_switcher.dart';
import 'package:public_health/l10n/app_localizations.dart';

// Provider :
import 'package:public_health/Providers/User/user.dart';

// API :
import 'package:public_health/Services/API/Workers/api_service.dart';

// Services :
import 'package:public_health/Services/Notifications/notifications.dart';

// Notification Detail Page :
import 'package:public_health/App/Workers/Notifications/notficationdetail.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const _animationDuration = Duration(milliseconds: 350);

  int _selectedFilter = 0;
  bool _isLoading = true;
  String? _errorMessage;

  final List<AppNotification> _notifications = [];

  int get _unreadCount {
    return _notifications.where((item) => !item.isRead).length;
  }

  List<AppNotification> get _filteredNotifications {
    if (_selectedFilter == 1) {
      return _notifications.where((item) => !item.isRead).toList();
    }

    return _notifications;
  }

  NotificationLanguage? _getLocalizedContent(
    AppNotification notification,
    String languageCode,
  ) {
    return notification.language[languageCode] ??
        notification.language['en'] ??
        (notification.language.isNotEmpty
            ? notification.language.values.first
            : null);
  }

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.reward:
        return CupertinoIcons.gift;

      case NotificationType.pickup:
        return CupertinoIcons.cube_box;

      case NotificationType.request:
        return CupertinoIcons.calendar_badge_plus;

      case NotificationType.collect:
        return CupertinoIcons.bag;

      case NotificationType.system:
        return CupertinoIcons.info;
    }
  }

  DateTime? _dateFromTimestamp(int timestamp) {
    if (timestamp <= 0) return null;

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  // Localized notification time.
  String _formatNotificationTime(int timestamp, AppLocalizations l10n) {
    final dateTime = _dateFromTimestamp(timestamp);

    if (dateTime == null) return '';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final notificationDate = DateTime(
      dateTime.year,
      dateTime.month,
      dateTime.day,
    );

    if (notificationDate == today) {
      final time = DateFormat('h:mm a', l10n.localeName).format(dateTime);
      return l10n.todayAt(time);
    }

    if (dateTime.year == now.year) {
      return DateFormat('d MMM, h:mm a', l10n.localeName).format(dateTime);
    }

    return DateFormat('d MMM yyyy, h:mm a', l10n.localeName).format(dateTime);
  }

  // Localized notification sections.
  String _sectionFor(AppNotification notification, AppLocalizations l10n) {
    final section = notification.section.trim().toLowerCase();

    if (section == 'today') return l10n.today;
    if (section == 'yesterday') return l10n.yesterday;
    if (section == 'earlier') return l10n.earlier;

    if (notification.section.isNotEmpty) {
      return notification.section;
    }

    final dateTime = _dateFromTimestamp(notification.createdAt);

    if (dateTime == null) return l10n.earlier;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final notificationDate = DateTime(
      dateTime.year,
      dateTime.month,
      dateTime.day,
    );

    final difference = today.difference(notificationDate).inDays;

    if (difference == 0) return l10n.today;
    if (difference == 1) return l10n.yesterday;

    return DateFormat('d MMM yyyy', l10n.localeName).format(dateTime);
  }

  Future<void> _loadNotifications() async {
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      final responses = await Future.wait([
        ApiService.getUnreadNotifications(userprovider: userProvider),
        ApiService.getReadNotifications(userprovider: userProvider),
      ]);

      if (!mounted) return;

      final unreadResult = responses[0];
      final readResult = responses[1];

      if (unreadResult['status'] != true) {
        throw Exception(unreadResult['message'] ?? l10n.unreadFetchError);
      }

      if (readResult['status'] != true) {
        throw Exception(readResult['message'] ?? l10n.readFetchError);
      }

      final unreadData = Map<String, dynamic>.from(
        unreadResult['notifications'] ?? {},
      );

      final readData = Map<String, dynamic>.from(
        readResult['notifications'] ?? {},
      );

      final loadedNotifications = <AppNotification>[];

      for (final entry in unreadData.entries) {
        final notification = AppNotification.fromMap(
          entry.key,
          Map<dynamic, dynamic>.from(entry.value as Map),
        );

        notification.isRead = false;
        loadedNotifications.add(notification);
      }

      for (final entry in readData.entries) {
        final notification = AppNotification.fromMap(
          entry.key,
          Map<dynamic, dynamic>.from(entry.value as Map),
        );

        notification.isRead = true;
        loadedNotifications.add(notification);
      }

      loadedNotifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (!mounted) return;

      setState(() {
        _notifications
          ..clear()
          ..addAll(loadedNotifications);

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = l10n.notificationLoadError;
      });
    }
  }

  Future<void> _refreshNotifications() async {
    await _loadNotifications();
  }

  Widget _buildNotificationControls(AppLocalizations l10n) {
    return Row(
      children: [
        _filterButton(l10n.all, 0),
        const SizedBox(width: 10),
        _filterButton(l10n.unread, 1),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.backgroundwhite,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$_unreadCount',
                style: AppText.button.copyWith(
                  color: AppColors.accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 7),
              const Icon(
                CupertinoIcons.bell_fill,
                color: AppColors.accent,
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterButton(String label, int index) {
    final selected = _selectedFilter == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 20 : 19,
          vertical: selected ? 9 : 8,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.backgroundwhite,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppText.button.copyWith(
            color: selected ? AppColors.backgroundwhite : AppColors.accent,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildNotification(
    AppNotification notification,
    AppLocalizations l10n,
  ) {
    final content = _getLocalizedContent(notification, l10n.localeName);

    return GestureDetector(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.backgroundwhite,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(width: 1),
              ),
              child: Icon(
                _iconFor(notification.type),
                size: 30,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          content?.title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.cardTitle.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatNotificationTime(notification.createdAt, l10n),
                        style: AppText.cardSubtitle.copyWith(
                          fontSize: 11,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content?.description ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardSubtitle.copyWith(height: 1.35),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      onTap: () async {
        await Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (_) => NotificationDetailPage(
              notification: notification,
              time: _formatNotificationTime(notification.createdAt, l10n),
              icondata: _iconFor(notification.type),
            ),
          ),
        );

        if (!mounted) return;

        setState(() {});
      },
    );
  }

  Widget _buildNotificationList(AppLocalizations l10n) {
    final notifications = _filteredNotifications;

    if (notifications.isEmpty) {
      return _buildEmptyState(l10n);
    }

    final sections = <String, List<AppNotification>>{};

    for (final notification in notifications) {
      final section = _sectionFor(notification, l10n);

      sections.putIfAbsent(section, () => []).add(notification);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        ...sections.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.key.toUpperCase(),
                style: AppText.indicator.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),
              ...entry.value.map(
                (notification) => _buildNotification(notification, l10n),
              ),
              const SizedBox(height: 6),
            ],
          );
        }),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return SizedBox(
      height: 400,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(width: 1),
              ),
              child: const Icon(
                CupertinoIcons.bell_slash,
                size: 30,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.allCaughtUp,
              textAlign: TextAlign.center,
              style: AppText.cardTitle,
            ),
            const SizedBox(height: 8),
            Text(
              _selectedFilter == 1
                  ? l10n.noUnreadNotifications
                  : l10n.noNotifications,
              textAlign: TextAlign.center,
              style: AppText.cardSubtitle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const SizedBox(
      height: 400,
      child: Center(child: CupertinoActivityIndicator(radius: 14)),
    );
  }

  Widget _buildErrorState(AppLocalizations l10n) {
    return SizedBox(
      height: 400,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(width: 1),
                ),
                child: const Icon(
                  CupertinoIcons.exclamationmark_circle,
                  size: 30,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage ?? l10n.somethingWentWrong,
                textAlign: TextAlign.center,
                style: AppText.cardSubtitle.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 16),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(20),
                onPressed: _refreshNotifications,
                child: Text(
                  l10n.tryAgain,
                  style: const TextStyle(
                    color: CupertinoColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationContent(AppLocalizations l10n) {
    final Widget content;

    if (_isLoading && _notifications.isEmpty) {
      content = _buildLoadingState();
    } else if (_errorMessage != null) {
      content = _buildErrorState(l10n);
    } else {
      content = _buildNotificationList(l10n);
    }

    final contentKey = _isLoading && _notifications.isEmpty
        ? 'loading'
        : _errorMessage != null
        ? 'error'
        : 'notifications-$_selectedFilter-${_filteredNotifications.map((n) => n.id).join('-')}';

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(width: double.infinity, color: AppColors.backgroundwhite),
          SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: AnimatedSwitcher(
              duration: _animationDuration,
              reverseDuration: _animationDuration,
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                );
              },
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: KeyedSubtree(key: ValueKey(contentKey), child: content),
            ),
          ),
          Positioned(
            top: -2,
            left: 0,
            right: 0,
            child: Container(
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
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 20,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.backgroundwhite,
                    AppColors.backgroundwhite.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
          const SizedBox(height: 6),
          Text(l10n.notificationsSubtitle, style: AppText.cardSubtitle),
          const SizedBox(height: 24),
          _buildNotificationControls(l10n),
          const SizedBox(height: 10),
          Expanded(child: _buildNotificationContent(l10n)),
        ],
      ),
    );
  }
}
