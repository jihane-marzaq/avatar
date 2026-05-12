import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/alerte_model.dart';
import '../../services/supabase_service.dart';

// ── Design tokens (identiques à ProfilScreen) ─────────────────────────────────
class AvatarTheme {
  static const ink = Color(0xFF0A0D16);
  static const card = Color(0xFF151C2E);
  static const glass = Color(0xFF1A2440);
  static const rim = Color(0xFF1F2D4A);
  static const cyan = Color(0xFF00C8E8);
  static const teal = Color(0xFF00E5A0);
  static const violet = Color(0xFF7B68EE);
  static const ember = Color(0xFFFF6B6B);
  static const amber = Color(0xFFFFB347);
  static const muted = Color(0xFF4A5880);
  static const pale = Color(0xFF8A9BBF);
  static const white = Color(0xFFE8EEFF);
}

// ── Screen ─────────────────────────────────────────────────────────────────────
class AlertesScreen extends StatefulWidget {
  const AlertesScreen({Key? key}) : super(key: key);

  @override
  State<AlertesScreen> createState() => _AlertesScreenState();
}

class _AlertesScreenState extends State<AlertesScreen>
    with TickerProviderStateMixin {
  final service = SupabaseService();
  List<Alerte> alertes = [];
  bool isLoading = true;
  String? errorMessage;

  late AnimationController _ringCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    loadAlertes();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void loadAlertes() async {
    try {
      final data = await service.getAlertes();
      setState(() {
        alertes = data.map((e) => Alerte.fromJson(e)).toList();
        isLoading = false;
      });
      _fadeCtrl.forward();
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // ── Status helpers ──────────────────────────────────────────────────────────
  Color getAlertColor(String? status) {
    switch (status) {
      case 'critical':
        return AvatarTheme.ember;
      case 'warning':
        return AvatarTheme.amber;
      case 'normal':
        return AvatarTheme.teal;
      default:
        return AvatarTheme.muted;
    }
  }

  IconData getAlertIcon(String? status) {
    switch (status) {
      case 'warning':
        return Icons.warning_rounded;
      case 'critical':
        return Icons.crisis_alert_rounded;
      case 'normal':
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  String getAlertLabel(String? status) {
    switch (status?.toUpperCase()) {
      case 'WARNING':
        return 'AVERTISSEMENT';
      case 'CRITICAL':
        return 'CRITIQUE';
      case 'NORMAL':
        return 'NORMAL';
      default:
        return status?.toUpperCase() ?? 'INCONNU';
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 77, 2, 83),
      body: Stack(
        children: [
          const _Starfield(),
          const _Scanlines(),
          SafeArea(
            child: Column(
              children: [
                _buildNav(),
                _buildSummaryHeader(),
                const SizedBox(height: 8),
                _buildSectionHeader('JOURNAL DES ALERTES'),
                const SizedBox(height: 10),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Nav ─────────────────────────────────────────────────────────────────────
  Widget _buildNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          _NavBtn(
            icon: Icons.arrow_back_ios_new_rounded,
            color: AvatarTheme.pale,
            borderColor: AvatarTheme.rim,
            onTap: () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ALERTES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AvatarTheme.cyan,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'MONITORING · AVATAR OS',
                  style: TextStyle(
                    fontSize: 10,
                    color: AvatarTheme.muted,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          // Live indicator
          _LiveBadge(pulse: _pulseCtrl),
        ],
      ),
    );
  }

  // ── Summary header ──────────────────────────────────────────────────────────
  Widget _buildSummaryHeader() {
    if (isLoading || errorMessage != null) return const SizedBox.shrink();

    final total = alertes.length;
    final warnings = alertes.where((a) => a.statusPredict == 'warning').length;
    final criticals = alertes
        .where((a) => a.statusPredict == 'critical')
        .length;
    final normals = alertes.where((a) => a.statusPredict == 'normal').length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AvatarTheme.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AvatarTheme.rim),
        ),
        child: Row(
          children: [
            Expanded(
              child: _SummaryTile(
                value: '$total',
                label: 'TOTAL',
                color: AvatarTheme.cyan,
              ),
            ),
            _Divider(),
            Expanded(
              child: _SummaryTile(
                value: '$warnings',
                label: 'ALERTES',
                color: AvatarTheme.ember,
              ),
            ),
            _Divider(),
            Expanded(
              child: _SummaryTile(
                value: '$criticals',
                label: 'CRITIQUES',
                color: AvatarTheme.amber,
              ),
            ),
            _Divider(),
            Expanded(
              child: _SummaryTile(
                value: '$normals',
                label: 'NORMAUX',
                color: AvatarTheme.teal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section header ──────────────────────────────────────────────────────────
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AvatarTheme.cyan,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AvatarTheme.muted,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 0.5, color: AvatarTheme.rim)),
        ],
      ),
    );
  }

  // ── Body ────────────────────────────────────────────────────────────────────
  Widget _buildBody() {
    if (isLoading) return const _LoadingView();
    if (errorMessage != null)
      return _ErrorView(message: errorMessage!, onRetry: loadAlertes);
    if (alertes.isEmpty) return const _EmptyView();

    return FadeTransition(
      opacity: _fadeAnim,
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        itemCount: alertes.length,
        itemBuilder: (context, index) {
          final alerte = alertes[index];
          return _AlertCard(
            alerte: alerte,
            color: getAlertColor(alerte.statusPredict),
            icon: getAlertIcon(alerte.statusPredict),
            label: getAlertLabel(alerte.statusPredict),
            index: index,
            ringCtrl: _ringCtrl,
          );
        },
      ),
    );
  }
}

// ── Alert card ─────────────────────────────────────────────────────────────────
class _AlertCard extends StatefulWidget {
  final Alerte alerte;
  final Color color;
  final IconData icon;
  final String label;
  final int index;
  final AnimationController ringCtrl;

  const _AlertCard({
    required this.alerte,
    required this.color,
    required this.icon,
    required this.label,
    required this.index,
    required this.ringCtrl,
  });

  @override
  State<_AlertCard> createState() => _AlertCardState();
}

class _AlertCardState extends State<_AlertCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late Animation<double> _entryAnim;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _entryAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    Future.delayed(Duration(milliseconds: widget.index * 60), () {
      if (mounted) _entryCtrl.forward();
    });
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = widget.alerte.timeOfAlert.toString().length >= 16
        ? widget.alerte.timeOfAlert.toString().substring(0, 16)
        : widget.alerte.timeOfAlert.toString();

    return FadeTransition(
      opacity: _entryAnim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(_entryAnim),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AvatarTheme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.color.withOpacity(0.2)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // Left accent bar
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          widget.color.withOpacity(0.1),
                          widget.color,
                          widget.color.withOpacity(0.1),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                  child: Row(
                    children: [
                      // Icon with orbit
                      SizedBox(
                        width: 52,
                        height: 52,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            RotationTransition(
                              turns: widget.ringCtrl,
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: CustomPaint(
                                  painter: _DashedCirclePainter(
                                    color: widget.color.withOpacity(0.2),
                                    dashed: true,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: widget.color.withOpacity(0.1),
                                border: Border.all(
                                  color: widget.color.withOpacity(0.3),
                                ),
                              ),
                              child: Icon(
                                widget.icon,
                                color: widget.color,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: widget.color.withOpacity(0.1),
                                    border: Border.all(
                                      color: widget.color.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    widget.label,
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: widget.color,
                                      letterSpacing: 1.2,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              timeStr,
                              style: TextStyle(
                                fontSize: 12,
                                color: AvatarTheme.pale,
                                fontFamily: 'monospace',
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Arrow
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AvatarTheme.muted,
                        size: 18,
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

// ── Summary tile ──────────────────────────────────────────────────────────────
class _SummaryTile extends StatelessWidget {
  final String value, label;
  final Color color;
  const _SummaryTile({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 8,
            color: AvatarTheme.muted,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 0.5, height: 36, color: AvatarTheme.rim);
  }
}

// ── Live badge ────────────────────────────────────────────────────────────────
class _LiveBadge extends StatelessWidget {
  final AnimationController pulse;
  const _LiveBadge({required this.pulse});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (_, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AvatarTheme.teal.withOpacity(0.08),
          border: Border.all(color: AvatarTheme.teal.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AvatarTheme.teal.withOpacity(0.4 + pulse.value * 0.6),
                boxShadow: [
                  BoxShadow(
                    color: AvatarTheme.teal.withOpacity(pulse.value * 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Text(
              'LIVE',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AvatarTheme.teal,
                letterSpacing: 1.5,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Nav button ─────────────────────────────────────────────────────────────────
class _NavBtn extends StatefulWidget {
  final IconData icon;
  final Color color, borderColor;
  final VoidCallback onTap;
  const _NavBtn({
    required this.icon,
    required this.color,
    required this.borderColor,
    required this.onTap,
  });

  @override
  State<_NavBtn> createState() => _NavBtnState();
}

class _NavBtnState extends State<_NavBtn> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _pressed ? AvatarTheme.glass : AvatarTheme.card,
          border: Border.all(
            color: _pressed ? widget.color : widget.borderColor,
          ),
        ),
        child: Icon(
          widget.icon,
          color: widget.color.withOpacity(_pressed ? 1 : 0.7),
          size: 18,
        ),
      ),
    );
  }
}

// ── State views ───────────────────────────────────────────────────────────────
class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AvatarTheme.cyan,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Chargement...',
          style: TextStyle(
            color: AvatarTheme.muted,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
      ],
    ),
  );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 48, color: AvatarTheme.ember),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: AvatarTheme.ember, fontSize: 13),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AvatarTheme.cyan.withOpacity(0.08),
                border: Border.all(color: AvatarTheme.cyan.withOpacity(0.3)),
              ),
              child: Text(
                'Réessayer',
                style: TextStyle(
                  color: AvatarTheme.cyan,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.notifications_off_outlined,
          size: 48,
          color: AvatarTheme.muted,
        ),
        const SizedBox(height: 12),
        Text(
          'Aucune alerte',
          style: TextStyle(
            color: AvatarTheme.muted,
            fontSize: 14,
            letterSpacing: 1,
          ),
        ),
      ],
    ),
  );
}

// ── Background layers ─────────────────────────────────────────────────────────
class _Starfield extends StatefulWidget {
  const _Starfield();
  @override
  State<_Starfield> createState() => _StarfieldState();
}

class _StarfieldState extends State<_Starfield>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _rng = Random();
  late List<_Star> stars;

  @override
  void initState() {
    super.initState();
    stars = List.generate(55, (_) => _Star(_rng));
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _ctrl,
    builder: (_, __) => CustomPaint(
      painter: _StarPainter(stars, _ctrl.value),
      child: const SizedBox.expand(),
    ),
  );
}

class _Star {
  final double x, y, size, phase;
  _Star(Random r)
    : x = r.nextDouble(),
      y = r.nextDouble(),
      size = r.nextDouble() * 2 + 1,
      phase = r.nextDouble() * 4;
}

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  final double t;
  _StarPainter(this.stars, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final s in stars) {
      final opacity = 0.08 + sin((t + s.phase) * pi) * 0.37;
      paint.color = Color.fromRGBO(0, 200, 232, opacity.clamp(0, 1));
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter _) => true;
}

class _Scanlines extends StatelessWidget {
  const _Scanlines();
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ScanlinePainter(), child: const SizedBox.expand());
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x03002040)
      ..strokeWidth = 2;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter _) => false;
}

// ── Custom painters ───────────────────────────────────────────────────────────
class _DashedCirclePainter extends CustomPainter {
  final Color color;
  final bool dashed;
  const _DashedCirclePainter({required this.color, this.dashed = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = size.width / 2 - 1;
    final center = Offset(size.width / 2, size.height / 2);
    if (!dashed) {
      canvas.drawCircle(center, r, paint);
      return;
    }
    final circumference = 2 * pi * r;
    const dashLen = 4.0, gapLen = 4.0;
    final total = dashLen + gapLen;
    final count = (circumference / total).floor();
    final angle = 2 * pi / count;
    for (int i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        i * angle,
        angle * (dashLen / total),
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter _) => false;
}
