import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:medbat/core/theme/app_color.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/features/notifications/domain/entities/notification.dart'
    as notification_entity;

Flushbar showProcessingDoneNotification(
  BuildContext context,
  notification_entity.Notification notification, {
  FlushbarStatusCallback? onStatusChanged,
  bool disableTap = false,
}) {
  final flushbar = Flushbar(
    title: context.l10n.processingDone,
    message: notification.text,
    duration: const Duration(seconds: 3),
    flushbarPosition: FlushbarPosition.TOP,
    titleColor: Colors.white,
    messageColor: Colors.white,
    backgroundColor: AppColors.primary,
    borderRadius: BorderRadius.circular(12),
    padding: const EdgeInsets.all(12),
    margin: const EdgeInsets.all(20),
    onTap:
        disableTap ? null : (_) => context.appRouter.push(notification.route),
    onStatusChanged: onStatusChanged,
  )..show(context);

  return flushbar;
}
