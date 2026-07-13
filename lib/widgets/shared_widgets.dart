import 'dart:math' as math;
import 'package:flutter/material.dart';

class AppColors {
  static const blue = Color(0xFF0757D8);
  static const navy = Color(0xFF003C9D);
  static const ink = Color(0xFF252A3A);
  static const muted = Color(0xFF657084);
  static const line = Color(0xFFE4E7EE);
  static const red = Color(0xFFD31616);
  static const sos = Color(0xFFFF4E32);
  static const success = Color(0xFF11845B);
  static const background = Color(0xFFF6F7FB);
}

class AppShadows {
  static const card = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}

class ScreenPadding extends StatelessWidget {
  const ScreenPadding({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: child,
    );
  }
}

class PatientHeader extends StatelessWidget {
  const PatientHeader({
    this.title = 'No patient linked',
    this.subtitle,
    this.alertRed = false,
    this.hasPatient = false,
    this.onEmergencyPressed,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool alertRed;
  final bool hasPatient;
  final VoidCallback? onEmergencyPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.line.withValues(alpha: 0.5))),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              PatientAvatar(size: 44, showPerson: hasPatient),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                  ],
                ),
              ),
              if (alertRed)
                _PulseEmergency(onPressed: onEmergencyPressed)
              else
                IconButton(
                  onPressed: onEmergencyPressed,
                  icon: const Icon(Icons.emergency_outlined, color: AppColors.navy),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseEmergency extends StatefulWidget {
  const _PulseEmergency({this.onPressed});
  final VoidCallback? onPressed;

  @override
  State<_PulseEmergency> createState() => _PulseEmergencyState();
}

class _PulseEmergencyState extends State<_PulseEmergency> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.red.withValues(alpha: 0.3 * _controller.value),
                blurRadius: 10 * _controller.value,
                spreadRadius: 5 * _controller.value,
              ),
            ],
          ),
          child: IconButton(
            onPressed: widget.onPressed,
            icon: const Icon(Icons.emergency, color: AppColors.red),
          ),
        );
      },
    );
  }
}

class CompactTitleHeader extends StatelessWidget {
  const CompactTitleHeader({
    required this.title,
    this.hasPatient = false,
    this.onEmergencyPressed,
    super.key,
  });

  final String title;
  final bool hasPatient;
  final VoidCallback? onEmergencyPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onEmergencyPressed,
                icon: const Icon(Icons.emergency_outlined, color: AppColors.navy),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PatientAvatar extends StatelessWidget {
  const PatientAvatar({this.size = 64, this.showPerson = true, super.key});
  final double size;
  final bool showPerson;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
      child: ClipOval(
        child: showPerson
            ? CustomPaint(painter: AvatarPainter(), child: const SizedBox.expand())
            : Container(
                color: const Color(0xFFEAF1FF),
                child: Icon(Icons.person_add_alt_1, color: AppColors.blue, size: size * .5),
              ),
      ),
    );
  }
}

class AvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFBFD1D7), Color(0xFF334C57)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);
    final skin = Paint()..color = const Color(0xFFE3B89D);
    final hair = Paint()..color = const Color(0xFFE8EDF0);
    final shirt = Paint()..color = const Color(0xFF24475C);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width / 2, size.height * .42), width: size.width * .42, height: size.height * .5), skin);
    canvas.drawArc(Rect.fromCenter(center: Offset(size.width / 2, size.height * .33), width: size.width * .48, height: size.height * .34), math.pi, math.pi, false, hair..strokeWidth = size.width * .12);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width / 2, size.height * .93), width: size.width * .9, height: size.height * .72), shirt);
    final eye = Paint()..color = const Color(0xFF1E2530);
    canvas.drawCircle(Offset(size.width * .42, size.height * .42), size.width * .025, eye);
    canvas.drawCircle(Offset(size.width * .58, size.height * .42), size.width * .025, eye);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MemorAidLogo extends StatelessWidget {
  const MemorAidLogo({this.size = 96, super.key});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: LogoPainter());
  }
}

class LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * .45;
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 6 + i * math.pi / 3;
      final point = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
      if (i == 0) hex.moveTo(point.dx, point.dy);
      else hex.lineTo(point.dx, point.dy);
    }
    hex.close();
    canvas.drawPath(hex, Paint()..color = const Color(0xFFEAF1FF));
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(.78);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawPath(hex, Paint()..color = AppColors.blue);
    canvas.restore();
    canvas.drawCircle(center, size.width * .24, Paint()..color = Colors.white);
    final plus = Paint()..color = AppColors.blue..strokeWidth = size.width * .09..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(center.dx - size.width * .12, center.dy), Offset(center.dx + size.width * .12, center.dy), plus);
    canvas.drawLine(Offset(center.dx, center.dy - size.width * .12), Offset(center.dx, center.dy + size.width * .12), plus);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CareBottomNav extends StatelessWidget {
  const CareBottomNav({required this.currentIndex, required this.onChanged, super.key});
  final int currentIndex;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Icons.dashboard_outlined, Icons.dashboard, 'Overview'),
    (Icons.map_outlined, Icons.map, 'Map'),
    (Icons.notifications_outlined, Icons.notifications, 'Reminders'),
    (Icons.history_outlined, Icons.history, 'Incidents'),
    (Icons.settings_outlined, Icons.settings, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onChanged,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.blue.withValues(alpha: 0.1),
      destinations: _items.map((item) => NavigationDestination(
        icon: Icon(item.$1),
        selectedIcon: Icon(item.$2, color: AppColors.blue),
        label: item.$3,
      )).toList(),
    );
  }
}

class SummaryItem {
  const SummaryItem(this.value, this.label, this.color, this.textColor);
  final String value;
  final String label;
  final Color color;
  final Color textColor;
}

class CareSummaryStrip extends StatelessWidget {
  const CareSummaryStrip({required this.items, super.key});
  final List<SummaryItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items.map((item) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: item.color, borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Text(item.value, style: TextStyle(color: item.textColor, fontSize: 18, fontWeight: FontWeight.w900)),
              Text(item.label, style: TextStyle(color: item.textColor, fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      )).toList(),
    );
  }
}

class SettingsCard extends StatelessWidget {
  const SettingsCard({required this.child, super.key, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    this.onPressed,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.blue.withValues(alpha: 0.1),
            child: Icon(icon, color: AppColors.blue, size: 24),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(backgroundColor: AppColors.blue),
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({required this.label, required this.color, this.textColor = AppColors.muted, super.key});
  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(fontSize: 11, color: textColor, fontWeight: FontWeight.w700)),
    );
  }
}

class FauxMap extends StatelessWidget {
  const FauxMap({this.showCircle = true, this.muted = false, this.showMarker = false, super.key});
  final bool showCircle;
  final bool muted;
  final bool showMarker;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE3E8EE),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: MapPainter(showCircle: showCircle, muted: muted))),
          if (showMarker)
            const Center(child: Icon(Icons.location_on, color: AppColors.blue, size: 32)),
          const Positioned(bottom: 4, right: 4, child: Text('Map View', style: TextStyle(fontSize: 8, color: AppColors.muted))),
        ],
      ),
    );
  }
}

class MapPainter extends CustomPainter {
  MapPainter({required this.showCircle, required this.muted});
  final bool showCircle;
  final bool muted;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = muted ? const Color(0xFFCED4DA) : const Color(0xFFDEE2E6);
    canvas.drawRect(Offset.zero & size, paint);
    final road = Paint()..color = Colors.white..strokeWidth = 2;
    for (var i = 1; i < 5; i++) {
      canvas.drawLine(Offset(0, size.height * i / 5), Offset(size.width, size.height * i / 5), road);
      canvas.drawLine(Offset(size.width * i / 5, 0), Offset(size.width * i / 5, size.height), road);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NotificationRow extends StatelessWidget {
  const NotificationRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.enabled,
    this.onChanged,
    super.key,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final bool enabled;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundColor: iconBg, child: Icon(icon, color: iconColor, size: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              ],
            ),
          ),
          Switch.adaptive(
            value: enabled,
            onChanged: onChanged,
            activeColor: AppColors.blue,
          ),
        ],
      ),
    );
  }
}
