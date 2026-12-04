import 'package:flutter/cupertino.dart';

// Theme
import 'package:public_health/Theme/theme.dart';

// Language
import 'package:public_health/Language/language_switcher.dart';
import 'package:public_health/l10n/app_localizations.dart';

enum NotificationType { reward, pickup, request, system }

class NotificationLanguage {
  final String title;
  final String description;

  const NotificationLanguage({required this.title, required this.description});

  factory NotificationLanguage.fromMap(Map<dynamic, dynamic> data) {
    return NotificationLanguage(
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'title': title, 'description': description};
  }
}

class AppNotification {
  final String time;
  final String section;
  final NotificationType type;
  final Map<String, NotificationLanguage> language;

  bool isRead;

  AppNotification({
    required this.time,
    required this.section,
    required this.type,
    required this.language,
    this.isRead = false,
  });

  factory AppNotification.fromMap(Map<dynamic, dynamic> data) {
    final languageData = Map<String, dynamic>.from(data['language'] ?? {});

    return AppNotification(
      time: data['time']?.toString() ?? '',
      section: data['section']?.toString() ?? '',
      type: NotificationType.values.firstWhere(
        (value) => value.name == data['type'],
        orElse: () => NotificationType.system,
      ),
      language: languageData.map(
        (key, value) => MapEntry(
          key,
          NotificationLanguage.fromMap(Map<dynamic, dynamic>.from(value)),
        ),
      ),
      isRead: data['is_read'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time': time,
      'section': section,
      'type': type.name,
      'language': language.map((key, value) => MapEntry(key, value.toMap())),
      'is_read': isRead,
    };
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  int _selectedFilter = 0;

  // Will be populated from Firebase Realtime Database.
  final List<AppNotification> _notifications = [];

  int get _unreadCount => _notifications.where((item) => !item.isRead).length;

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

  void _markAllRead() {
    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
      }
    });
  }

  void _markRead(AppNotification notification) {
    if (notification.isRead) return;

    setState(() {
      notification.isRead = true;
    });
  }

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.reward:
        return CupertinoIcons.money_dollar_circle;

      case NotificationType.pickup:
        return CupertinoIcons.decrease_indent;

      case NotificationType.request:
        return CupertinoIcons.calendar;

      case NotificationType.system:
        return CupertinoIcons.info;
    }
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.notificationsTitle,
                style: AppText.title.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (_unreadCount > 0)
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                onPressed: _markAllRead,
                child: Text(
                  l10n.markAllRead,
                  style: AppText.button.copyWith(
                    color: AppColors.accent,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(l10n.notificationsSubtitle, style: AppText.cardSubtitle),
      ],
    );
  }

  Widget _buildFilters(AppLocalizations l10n) {
    return Row(
      children: [
        _filterButton(l10n.all, 0),
        const SizedBox(width: 10),
        _filterButton(l10n.unread, 1),
      ],
    );
  }

  Widget _filterButton(String label, int index) {
    final selected = _selectedFilter == index;

    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
      minimumSize: Size.zero,
      color: selected ? AppColors.accent : AppColors.backgroundwhite,
      borderRadius: BorderRadius.circular(30),
      onPressed: () {
        setState(() {
          _selectedFilter = index;
        });
      },
      child: Text(
        label,
        style: AppText.button.copyWith(
          color: selected ? AppColors.backgroundwhite : AppColors.textPrimary,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildNotification(AppNotification notification, String languageCode) {
    final content = _getLocalizedContent(notification, languageCode);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _markRead(notification),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border, width: 1),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(
                _iconFor(notification.type),
                color: AppColors.accent,
                size: 23,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content?.title ?? '',
                    style: AppText.cardTitle.copyWith(
                      fontWeight: notification.isRead
                          ? FontWeight.w500
                          : FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    content?.description ?? '',
                    style: AppText.cardSubtitle.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    notification.time,
                    style: AppText.cardSubtitle.copyWith(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (!notification.isRead) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border, width: 1),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Icon(
              CupertinoIcons.bell_slash,
              color: AppColors.accent,
              size: 34,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.allCaughtUp,
            style: AppText.cardTitle.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 1
                ? l10n.noUnreadNotifications
                : l10n.noNotifications,
            style: AppText.cardSubtitle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationList(AppLocalizations l10n) {
    final notifications = _filteredNotifications;

    if (notifications.isEmpty) {
      return Expanded(child: _buildEmptyState(l10n));
    }

    final sections = <String, List<AppNotification>>{};

    for (final notification in notifications) {
      sections.putIfAbsent(notification.section, () => []).add(notification);
    }

    return Expanded(
      child: ListView(
        padding: EdgeInsets.zero,
        children: sections.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 22),
              Text(
                entry.key.toUpperCase(),
                style: AppText.cardSubtitle.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              ...entry.value.map(
                (notification) =>
                    _buildNotification(notification, l10n.localeName),
              ),
              Container(height: 1, color: AppColors.border),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      showBack: true,
      trailing: [const Spacer(), const LanguageSwitcher()],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),
          _buildHeader(l10n),
          const SizedBox(height: 24),
          _buildFilters(l10n),
          const SizedBox(height: 12),
          _buildNotificationList(l10n),
        ],
      ),
    );
  }
}
