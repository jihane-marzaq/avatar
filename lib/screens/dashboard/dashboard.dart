import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/alertes/alertes_screen.dart';
import 'package:flutter_application_1/screens/notifs/notification_service.dart';
import 'package:logger/logger.dart';
import '../../services/supabase_service.dart';
import '../../models/physio_data.dart';
import '../../models/predict_model.dart';
import 'dart:async';
import 'dart:math' as math;
import '../../screens/profil/profil_screen.dart';

// ─── Palette AVATAR OS ────────────────────────────────────────────────────────
const _bg = Color(0xFF0A0D16); // ink — conservé de l'original
const _card = Color(0xFF151C2E); // card
const _glass = Color(0xFF1A2440); // glass
const _rim = Color(0xFF1F2D4A); // rim
const _cyan = Color(0xFF00C8E8); // accent cyan
const _teal = Color(0xFF00E5A0); // teal
const _violet = Color(0xFF7B68EE); // violet
const _ember = Color(0xFFFF6B6B); // ember
const _amber = Color(0xFFFFB347); // amber
const _muted = Color(0xFF4A5880); // muted
const _pale = Color(0xFF8A9BBF); // pale
const _white = Color(0xFFE8EEFF); // white

// ─── Risk colours ─────────────────────────────────────────────────────────────
const _green = Color(0xFF00E5A0);
const _orange = Color(0xFFFFB347);
const _red = Color(0xFFFF6B6B);

// ─────────────────────────────────────────────────────────────────────────────
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  final service = SupabaseService();
  final logger = Logger();

  PhysioData? physio;
  PredictResult? prediction;
  String? errorMessage;
  Timer? _pollingTimer;

  late AnimationController _pulseCtrl;
  late AnimationController _ringCtrl;
  late AnimationController _fadeCtrl;
  late AnimationController _blinkCtrl;
  late Animation<double> _pulseAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    loadInitialData();
    startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _pulseCtrl.dispose();
    _ringCtrl.dispose();
    _fadeCtrl.dispose();
    _blinkCtrl.dispose();
    super.dispose();
  }

  void loadInitialData() async {
    logger.d('🚀 loadInitialData started');
    try {
      physio = await service.getLatestPhysio();
      prediction = await service.getLatestPrediction();
      logger.d('✅ physio = $physio');
      logger.d('✅ prediction = $prediction');
      if (prediction != null) {
        await NotificationService().afficherSelonStatus(
          prediction?.status_predict,
        );
      }
      setState(() => errorMessage = null);
      _fadeCtrl.forward(from: 0);
    } catch (e) {
      logger.e('❌ Error loadInitialData: $e');
      setState(() => errorMessage = e.toString());
    }
  }

  void startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      logger.d('🔄 Polling — rafraîchissement des données');
      loadInitialData();
    });
  }

  double getRiskScore(String? status) {
    switch (status) {
      case 'normal':
        return 0.2;
      case 'warning':
        return 0.5;
      case 'critical':
        return 0.8;
      default:
        return 0.0;
    }
  }

  Color getRiskColor(double score) {
    if (score < 0.4) return _green;
    if (score < 0.65) return _orange;
    return _red;
  }

  String _riskLabel(double s) {
    if (s < 0.4) return 'STABLE';
    if (s < 0.65) return 'ATTENTION';
    return 'CRITIQUE';
  }

  IconData _riskIcon(double s) {
    if (s < 0.4) return Icons.verified_rounded;
    if (s < 0.65) return Icons.warning_rounded;
    return Icons.emergency_rounded;
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final double risk = getRiskScore(prediction?.status_predict);
    final Color color = getRiskColor(risk);

    return Scaffold(
      // ⚠️  Couleur d'origine conservée
      backgroundColor: const Color.fromARGB(255, 77, 2, 83),
      body: Stack(
        children: [
          // Grid lines
          Positioned.fill(child: CustomPaint(painter: _GridPainter())),
          // Starfield (subtil par-dessus la couleur)
          const _Starfield(),
          // Scanlines
          const _Scanlines(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: physio == null
                      ? _buildLoadingOrError()
                      : FadeTransition(
                          opacity: _fadeAnim,
                          child: _buildBody(risk, color),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          // Brand
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AVATAR',
                style: TextStyle(
                  color: _cyan,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 4,
                ),
              ),
              Text(
                'Monitoring Dashboard',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Live badge
          _LiveBadge(blink: _blinkCtrl),
          const SizedBox(width: 12),
          // Profile btn
          _NavBtn(
            icon: Icons.person_outline_rounded,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilScreen(userId: 1)),
            ),
          ),
          const SizedBox(width: 8),
          // Alerts btn
          _NavBtn(
            icon: Icons.notifications_none_rounded,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AlertesScreen()),
            ),
          ),
        ],
      ),
    );
  }

  // ── Loading / error ────────────────────────────────────────────────────────
  Widget _buildLoadingOrError() {
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _red.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: _red.withOpacity(0.4)),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 40,
                  color: _red,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Erreur de chargement',
                style: TextStyle(
                  color: _white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: _pale, fontSize: 13),
              ),
              const SizedBox(height: 24),
              _PillButton(
                label: 'Réessayer',
                color: _cyan,
                onTap: loadInitialData,
              ),
              const SizedBox(height: 10),
              _PillButton(
                label: 'TEST NOTIFICATION',
                color: _amber,
                onTap: () async =>
                    await NotificationService().afficherSelonScore(0.90),
              ),
            ],
          ),
        ),
      );
    }
    return Center(
      child: SizedBox(
        width: 36,
        height: 36,
        child: CircularProgressIndicator(color: _cyan, strokeWidth: 2),
      ),
    );
  }

  // ── Main body ──────────────────────────────────────────────────────────────
  Widget _buildBody(double risk, Color color) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      child: Column(
        children: [
          _buildSectionHeader('ÉTAT DU PATIENT'),
          const SizedBox(height: 10),
          _buildRiskHero(risk, color),
          const SizedBox(height: 20),
          _buildSectionHeader('PARAMÈTRES VITAUX'),
          const SizedBox(height: 10),
          _buildMetricCard(
            icon: Icons.water_drop_rounded,
            label: 'SpO₂',
            value: '${physio!.spo2}',
            unit: '%',
            color: _cyan,
          ),
          const SizedBox(height: 10),
          _buildMetricCard(
            icon: Icons.favorite_rounded,
            label: 'Fréquence cardiaque',
            value: '${physio!.heartRate}',
            unit: 'bpm',
            color: _ember,
          ),
          const SizedBox(height: 10),
          _buildMetricCard(
            icon: Icons.air_rounded,
            label: 'Fréquence respiratoire',
            value: '${physio!.respiratoryRate}',
            unit: 'rpm',
            color: _teal,
          ),
        ],
      ),
    );
  }

  // ── Section header (same as ProfilScreen) ─────────────────────────────────
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: _cyan,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: _muted,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 0.5, color: _rim)),
        ],
      ),
    );
  }

  // ── Risk hero ──────────────────────────────────────────────────────────────
  Widget _buildRiskHero(double risk, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 30)],
      ),
      child: Column(
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RISK SCORE',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _StatusPill(
                label: _riskLabel(risk),
                color: color,
                icon: _riskIcon(risk),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Arc gauge with hex decoration
          Stack(
            alignment: Alignment.center,
            children: [
              // Background hex
              RotationTransition(
                turns: _ringCtrl,
                child: SizedBox(
                  width: 180,
                  height: 180,
                  child: CustomPaint(
                    painter: _HexPainter(color: color.withOpacity(0.04)),
                  ),
                ),
              ),
              // Outer ring
              RotationTransition(
                turns: Tween(begin: 0.0, end: -1.0).animate(_ringCtrl),
                child: SizedBox(
                  width: 165,
                  height: 165,
                  child: CustomPaint(
                    painter: _DashedRingPainter(color: color.withOpacity(0.15)),
                  ),
                ),
              ),
              // Arc gauge
              SizedBox(
                height: 150,
                width: 150,
                child: AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (_, __) => CustomPaint(
                    painter: _ArcPainter(
                      progress: risk,
                      color: color,
                      pulse: _pulseAnim.value,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            risk.toStringAsFixed(2),
                            style: TextStyle(
                              color: color,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              height: 1,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            prediction?.status_predict?.toUpperCase() ??
                                'NORMAL',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 11,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Risk bar
          _RiskBar(progress: risk, color: color),

          const SizedBox(height: 16),
          Divider(color: _rim, height: 1),
          const SizedBox(height: 16),

          // Quick stats row
          Row(
            children: [
              Expanded(
                child: _QuickStat(
                  label: 'STATUT',
                  value: prediction?.status_predict?.toUpperCase() ?? '—',
                  color: color,
                ),
              ),
              Container(width: 0.5, height: 32, color: _rim),
              Expanded(
                child: _QuickStat(
                  label: 'SCORE',
                  value: risk.toStringAsFixed(2),
                  color: color,
                ),
              ),
              Container(width: 0.5, height: 32, color: _rim),
              Expanded(
                child: _QuickStat(label: 'POLLING', value: '5s', color: _cyan),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Metric card ────────────────────────────────────────────────────────────
  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _rim),
      ),
      child: Row(
        children: [
          // Animated icon bubble
          SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                RotationTransition(
                  turns: _ringCtrl,
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: CustomPaint(
                      painter: _DashedRingPainter(
                        color: color.withOpacity(0.2),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: color.withOpacity(0.1),
                    border: Border.all(color: color.withOpacity(0.25)),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: _pale,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable sub-widgets ─────────────────────────────────────────────────────

class _NavBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.onTap});

  @override
  State<_NavBtn> createState() => _NavBtnState();
}

class _NavBtnState extends State<_NavBtn> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: widget.onTap,
    onTapDown: (_) => setState(() => _pressed = true),
    onTapUp: (_) => setState(() => _pressed = false),
    onTapCancel: () => setState(() => _pressed = false),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: _pressed ? _glass : _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _pressed ? _cyan : _rim),
      ),
      child: Icon(widget.icon, color: _pressed ? _cyan : _pale, size: 20),
    ),
  );
}

class _LiveBadge extends StatelessWidget {
  final AnimationController blink;
  const _LiveBadge({required this.blink});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: blink,
    builder: (_, __) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _teal.withOpacity(0.08),
        border: Border.all(color: _teal.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _teal.withOpacity(0.4 + blink.value * 0.6),
              boxShadow: [
                BoxShadow(
                  color: _teal.withOpacity(blink.value * 0.5),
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
              color: _teal,
              letterSpacing: 1.5,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    ),
  );
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  const _StatusPill({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.35)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            fontFamily: 'monospace',
          ),
        ),
      ],
    ),
  );
}

class _QuickStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _QuickStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: TextStyle(
          fontSize: 14,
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
          color: _muted,
          letterSpacing: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

class _PillButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _PillButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    ),
  );
}

class _RiskBar extends StatelessWidget {
  final double progress;
  final Color color;
  const _RiskBar({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Faible', style: TextStyle(color: _muted, fontSize: 10)),
          Text('Critique', style: TextStyle(color: _muted, fontSize: 10)),
        ],
      ),
      const SizedBox(height: 6),
      Stack(
        children: [
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: _rim,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          FractionallySizedBox(
            widthFactor: progress,
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.6), color],
                ),
                boxShadow: [
                  BoxShadow(color: color.withOpacity(0.4), blurRadius: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

// ─── Background layers ────────────────────────────────────────────────────────

class _Starfield extends StatefulWidget {
  const _Starfield();
  @override
  State<_Starfield> createState() => _StarfieldState();
}

class _StarfieldState extends State<_Starfield>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _rng = math.Random();
  late List<_Star> stars;

  @override
  void initState() {
    super.initState();
    stars = List.generate(40, (_) => _Star(_rng));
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
  _Star(math.Random r)
    : x = r.nextDouble(),
      y = r.nextDouble(),
      size = r.nextDouble() * 1.5 + 0.5,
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
      final opacity = (0.06 + math.sin((t + s.phase) * math.pi) * 0.25).clamp(
        0.0,
        1.0,
      );
      paint.color = Color.fromRGBO(0, 200, 232, opacity);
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
      ..color = const Color(0x04002040)
      ..strokeWidth = 2;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter _) => false;
}

// ─── Custom Painters ──────────────────────────────────────────────────────────

class _ArcPainter extends CustomPainter {
  final double progress, pulse;
  final Color color;
  const _ArcPainter({
    required this.progress,
    required this.color,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final r = size.width / 2 - 10;

    // Track
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      math.pi * 0.75,
      math.pi * 1.5,
      false,
      Paint()
        ..color = _rim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );

    if (progress <= 0) return;

    // Glow
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      math.pi * 0.75,
      math.pi * 1.5 * progress,
      false,
      Paint()
        ..color = color.withOpacity(0.25 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Fill
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      math.pi * 0.75,
      math.pi * 1.5 * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );

    // Tip dot
    final angle = math.pi * 0.75 + math.pi * 1.5 * progress;
    final dx = cx + r * math.cos(angle), dy = cy + r * math.sin(angle);
    canvas.drawCircle(Offset(dx, dy), 5, Paint()..color = color);
    canvas.drawCircle(
      Offset(dx, dy),
      8,
      Paint()
        ..color = color.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.pulse != pulse;
}

class _HexPainter extends CustomPainter {
  final Color color;
  const _HexPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    _drawHex(canvas, size, 0.02, paint);
    paint.strokeWidth = 0.4;
    _drawHex(canvas, size, 0.10, paint);
  }

  void _drawHex(Canvas canvas, Size size, double inset, Paint paint) {
    final cx = size.width / 2, cy = size.height / 2;
    final r = size.width / 2 * (1 - inset);
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final a = math.pi / 180 * (60 * i - 30);
      final x = cx + r * math.cos(a), y = cy + r * math.sin(a);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HexPainter _) => false;
}

class _DashedRingPainter extends CustomPainter {
  final Color color;
  const _DashedRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = size.width / 2 - 1;
    final circumference = 2 * math.pi * r;
    const dashLen = 4.0, total = 8.0;
    final count = (circumference / total).floor();
    final angle = 2 * math.pi / count;
    for (int i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: r,
        ),
        i * angle,
        angle * (dashLen / total),
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter _) => false;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x0E1A2235)
      ..strokeWidth = 0.5;
    const step = 40.0;
    for (double x = 0; x < size.width; x += step)
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    for (double y = 0; y < size.height; y += step)
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
  }

  @override
  bool shouldRepaint(_GridPainter _) => false;
}
