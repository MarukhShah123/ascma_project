// ─── Notification Service ───────────────────────────────────────────────────────
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class NotificationItem {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String? trackingId;
  final String? type;
  final String? departmentId;
  final bool isRead;
  final DateTime createdAt;

  const NotificationItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.trackingId,
    this.type,
    this.departmentId,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'userId':       userId,
    'title':        title,
    'body':         body,
    'trackingId':   trackingId,
    'type':         type,
    'departmentId': departmentId,
    'isRead':       isRead,
    'createdAt':    Timestamp.fromDate(createdAt),
  };

  factory NotificationItem.fromDocument(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    return NotificationItem(
      id:           doc.id,
      userId:       map['userId'] as String? ?? '',
      title:        map['title'] as String? ?? '',
      body:         map['body'] as String? ?? '',
      trackingId:   map['trackingId'] as String?,
      type:         map['type'] as String?,
      departmentId: map['departmentId'] as String?,
      isRead:       map['isRead'] as bool? ?? false,
      createdAt:    (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class NotificationService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Send Notification to Specific User ───────────────────────────────────────
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    String? trackingId,
    String? type,
    String? departmentId,
  }) async {
    try {
      await _firestore.collection(AppConstants.notificationsCollection).add({
        'userId':       userId,
        'title':        title,
        'body':         body,
        'trackingId':   trackingId,
        'type':         type,
        'departmentId': departmentId,
        'isRead':       false,
        'createdAt':    Timestamp.now(),
      });
    } catch (e) {
      debugPrint('NotificationService.sendNotification error: $e');
    }
  }

  // ── Notify Super Admins of New Complaint Submitted for Review ────────────────
  Future<void> notifySuperAdminsOnNewSubmission({
    required String trackingId,
    required String type,
    required String category,
    bool isAgainstChairman = false,
  }) async {
    try {
      final superAdminsSnap = await _firestore
          .collection(AppConstants.usersCollection)
          .where('role', whereIn: [AppConstants.roleSuperAdmin, AppConstants.roleSuperAdminAlias, 'superAdmin'])
          .where('isActive', isEqualTo: true)
          .get();

      final prefix = isAgainstChairman ? '⚠️ [AGAINST CHAIRMAN/ADMIN] ' : '';
      for (final doc in superAdminsSnap.docs) {
        await sendNotification(
          userId:     doc.id,
          title:      '${prefix}New $type Submitted: $category',
          body:       'Submission ($trackingId) received for Super Admin review and department assignment.',
          trackingId: trackingId,
          type:       'new_submission',
        );
      }
    } catch (e) {
      debugPrint('NotificationService.notifySuperAdminsOnNewSubmission error: $e');
    }
  }

  // ── Notify Department Admins when Super Admin Forwards Complaint ──────────────
  Future<void> notifyDepartmentAdminsOnForward({
    required String departmentId,
    required String departmentName,
    required String trackingId,
    required String type,
    required String category,
    String? specificAdminId,
  }) async {
    try {
      if (specificAdminId != null && specificAdminId.isNotEmpty) {
        await sendNotification(
          userId:       specificAdminId,
          title:        'Forwarded $type: $category',
          body:         'Super Admin forwarded submission ($trackingId) for department review and action.',
          trackingId:   trackingId,
          type:         'forwarded',
          departmentId: departmentId,
        );
        return;
      }

      // Find all active admins for this department
      final adminsSnap = await _firestore
          .collection(AppConstants.usersCollection)
          .where('role', whereIn: [AppConstants.roleDepartmentAdmin, AppConstants.roleAdmin])
          .where('isActive', isEqualTo: true)
          .get();

      final targetAdmins = adminsSnap.docs.where((doc) {
        final data = doc.data();
        final dId = data['departmentId'] ?? data['department'];
        final dName = data['departmentName'] ?? data['department'];
        return dId == departmentId || dName == departmentName;
      }).toList();

      for (final adminDoc in targetAdmins) {
        await sendNotification(
          userId:       adminDoc.id,
          title:        'Forwarded $type: $category',
          body:         'Super Admin forwarded submission ($trackingId) to $departmentName for action.',
          trackingId:   trackingId,
          type:         'forwarded',
          departmentId: departmentId,
        );
      }
    } catch (e) {
      debugPrint('NotificationService.notifyDepartmentAdminsOnForward error: $e');
    }
  }

  // ── Notify Department Admins of Direct Complaint (Fallback) ──────────────────
  Future<void> notifyDepartmentAdmins({
    required String departmentId,
    required String departmentName,
    required String trackingId,
    required String type,
    required String category,
  }) async {
    await notifyDepartmentAdminsOnForward(
      departmentId:   departmentId,
      departmentName: departmentName,
      trackingId:     trackingId,
      type:           type,
      category:       category,
    );
  }

  // ── Notify Super Admins when Complaint is Referred back ──────────────────────
  Future<void> notifySuperAdminsOnReferral({
    required String trackingId,
    required String departmentName,
    required String referringAdminName,
    required String reason,
  }) async {
    try {
      final superAdminsSnap = await _firestore
          .collection(AppConstants.usersCollection)
          .where('role', whereIn: [AppConstants.roleSuperAdmin, AppConstants.roleSuperAdminAlias, 'superAdmin'])
          .where('isActive', isEqualTo: true)
          .get();

      for (final doc in superAdminsSnap.docs) {
        await sendNotification(
          userId:     doc.id,
          title:      'Referred Complaint: $trackingId',
          body:       '$referringAdminName ($departmentName) escalated a complaint back to University Administration. Reason: $reason',
          trackingId: trackingId,
          type:       'referral',
        );
      }
    } catch (e) {
      debugPrint('NotificationService.notifySuperAdminsOnReferral error: $e');
    }
  }

  // ── Notify Student on Status Update ──────────────────────────────────────────
  Future<void> notifyStudentStatusUpdate({
    required String studentId,
    required String trackingId,
    required String newStatus,
    String? adminReply,
    String? departmentName,
  }) async {
    if (studentId.isEmpty || studentId == AppConstants.anonymousId) return;

    String body = 'Your submission ($trackingId) status has changed to "$newStatus".';
    if (newStatus == AppConstants.statusForwarded && departmentName != null) {
      body = 'Your submission ($trackingId) has been reviewed by Super Admin and forwarded to $departmentName for action.';
    } else if (adminReply != null && adminReply.isNotEmpty) {
      body += '\nOfficial Reply: $adminReply';
    }

    await sendNotification(
      userId:     studentId,
      title:      'Status Updated: $newStatus',
      body:       body,
      trackingId: trackingId,
      type:       'status_update',
    );
  }

  // ── Stream Notifications for User/Admin ──────────────────────────────────────
  Stream<List<NotificationItem>> getUserNotifications(String userId) {
    return _firestore
        .collection(AppConstants.notificationsCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map((doc) => NotificationItem.fromDocument(doc))
          .toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  // ── Stream Unread Count ───────────────────────────────────────────────────────
  Stream<int> unreadCount(String userId) {
    return _firestore
        .collection(AppConstants.notificationsCollection)
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs.length);
  }

  // ── Mark Notification as Read ────────────────────────────────────────────────
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection(AppConstants.notificationsCollection)
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint('NotificationService.markAsRead error: $e');
    }
  }

  // ── Mark All Read ────────────────────────────────────────────────────────────
  Future<void> markAllAsRead(String userId) async {
    try {
      final snap = await _firestore
          .collection(AppConstants.notificationsCollection)
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in snap.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      debugPrint('NotificationService.markAllAsRead error: $e');
    }
  }
}
