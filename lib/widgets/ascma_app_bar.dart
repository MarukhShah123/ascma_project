// ─── ASCMA Compact & Professional Two-Line AppBar Widget ────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../screens/user/notifications_screen.dart';

class AscmaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final String? subtitle;
  final bool showMenu;
  final bool showBack;
  final bool showBell;
  final int notificationCount;
  final VoidCallback? onMenuTap;
  final VoidCallback? onBellTap;
  final List<Widget>? actions;

  const AscmaAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.showMenu = true,
    this.showBack = false,
    this.showBell = true,
    this.notificationCount = 0,
    this.onMenuTap,
    this.onBellTap,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    UserModel? user;
    try {
      user = context.watch<AuthService>().currentUser;
    } catch (_) {
      user = null;
    }

    // Determine clean first and second line text dynamically
    final String displayTitle = title ?? (user?.name.isNotEmpty == true ? user!.name : 'ASCMA');
    final String? displaySubtitle = subtitle ?? (title == null && user != null
        ? (user.isStudent ? 'Student Account' : user.roleDisplay)
        : null);

    final bool canPop = Navigator.canPop(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
      ),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Leading Navigation Icon (Menu or Back) ───────────────────
              if (showBack || (canPop && !showMenu))
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                  tooltip: 'Back',
                  onPressed: () => Navigator.pop(context),
                )
              else if (showMenu)
                Builder(
                  builder: (scaffoldCtx) => IconButton(
                    icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
                    tooltip: 'Menu',
                    onPressed: onMenuTap ?? () => Scaffold.of(scaffoldCtx).openDrawer(),
                  ),
                )
              else
                const SizedBox(width: 8),

              const SizedBox(width: 4),

              // ── Compact Two-Line Header (Zero Overflow) ───────────────────
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayTitle,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (displaySubtitle != null && displaySubtitle.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        displaySubtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.85),
                          letterSpacing: 0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // ── Custom Actions or Notification Bell ───────────────────────
              if (actions != null)
                ...actions!
              else if (showBell)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                      tooltip: 'Notifications',
                      onPressed: onBellTap ?? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                        );
                      },
                    ),
                    if (notificationCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.redCard,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Center(
                            child: Text(
                              notificationCount > 99 ? '99+' : '$notificationCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
