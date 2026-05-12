import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/register_page.dart';
import 'package:flutter_application_1/screens/auth/signup.dart';
import 'package:flutter_application_1/screens/dashboard/dashboard.dart';
import 'dart:math' as math;

// ─── Palette AVATAR OS ────────────────────────────────────────────────────────
const _ink = Color(0xFF0A0D16);
const _card = Color(0xFF151C2E);
const _glass = Color(0xFF1A2440);
const _rim = Color(0xFF1F2D4A);
const _cyan = Color(0xFF00C8E8);
const _teal = Color(0xFF00E5A0);
const _ember = Color(0xFFFF6B6B);
const _muted = Color(0xFF4A5880);
const _pale = Color(0xFF8A9BBF);
const _white = Color(0xFFE8EEFF);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final authService = AuthService();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _obscurePass = true;
  bool _isLoading = false;

  late AnimationController _ringCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _blinkCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    _blinkCtrl.dispose();
    _fadeCtrl.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnack('Veuillez remplir tous les champs', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await authService.signInWithEmailPassword(email, password);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DashboardScreen()),
        );
      }
    } catch (e) {
      if (mounted) _showSnack('Erreur de connexion : $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    final color = isError ? _ember : _teal;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: color.withOpacity(0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withOpacity(0.4)),
        ),
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: color,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: color, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ink,
      body: Stack(
        children: [
          const _Starfield(),
          const _Scanlines(),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildBrand(),
                    const SizedBox(height: 32),
                    _buildHero(),
                    const SizedBox(height: 28),
                    _buildSectionHeader('CONNEXION'),
                    const SizedBox(height: 12),
                    _buildForm(),
                    const SizedBox(height: 20),
                    _buildLoginButton(),
                    const SizedBox(height: 20),
                    _buildDivider(),
                    const SizedBox(height: 20),
                    _buildRegisterLink(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Brand header ───────────────────────────────────────────────────────────
  Widget _buildBrand() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AVATAR',
              style: TextStyle(
                color: _cyan,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: 5,
              ),
            ),
            Text(
              'MONITORING SYSTEM',
              style: TextStyle(fontSize: 10, color: _muted, letterSpacing: 2),
            ),
          ],
        ),
        // Live badge
        AnimatedBuilder(
          animation: _blinkCtrl,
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
                    color: _teal.withOpacity(0.4 + _blinkCtrl.value * 0.6),
                    boxShadow: [
                      BoxShadow(
                        color: _teal.withOpacity(_blinkCtrl.value * 0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'SECURE',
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
        ),
      ],
    );
  }

  // ── Hero ───────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return SizedBox(
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Hex bg
          RotationTransition(
            turns: _ringCtrl,
            child: SizedBox(
              width: 180,
              height: 180,
              child: CustomPaint(painter: _HexPainter()),
            ),
          ),
          // Glow pulse
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Transform.scale(
              scale: 0.8 + _pulseCtrl.value * 0.3,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _cyan.withOpacity(0.2 * _pulseCtrl.value),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Outer dashed ring
          RotationTransition(
            turns: Tween(begin: 0.0, end: -1.0).animate(_ringCtrl),
            child: SizedBox(
              width: 120,
              height: 120,
              child: CustomPaint(
                painter: _DashedRingPainter(color: _cyan.withOpacity(0.2)),
              ),
            ),
          ),
          // Mid ring
          RotationTransition(
            turns: _ringCtrl,
            child: SizedBox(
              width: 95,
              height: 95,
              child: CustomPaint(
                painter: _DashedRingPainter(
                  color: _cyan.withOpacity(0.35),
                  solid: true,
                ),
              ),
            ),
          ),
          // Dots on mid ring
          _RingDots(ctrl: _ringCtrl, radius: 47.5, color: _cyan),
          // Core
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0x3300C8E8), Color(0x337B68EE)],
              ),
              border: Border.all(color: _cyan.withOpacity(0.5), width: 2),
            ),
            child: const Icon(Icons.shield_outlined, color: _cyan, size: 28),
          ),
        ],
      ),
    );
  }

  // ── Section header ─────────────────────────────────────────────────────────
  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: _cyan),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: _muted,
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 0.5, color: _rim)),
      ],
    );
  }

  // ── Form ───────────────────────────────────────────────────────────────────
  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _rim),
      ),
      child: Column(
        children: [
          _AvatarField(
            controller: emailController,
            label: 'ADRESSE EMAIL',
            hint: 'patient@avatar.os',
            icon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _AvatarField(
            controller: passwordController,
            label: 'MOT DE PASSE',
            hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: _obscurePass,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePass
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _muted,
                size: 18,
              ),
              onPressed: () => setState(() => _obscurePass = !_obscurePass),
            ),
          ),
          const SizedBox(height: 6),

          // Forgot password
        ],
      ),
    );
  }

  // ── Login button ───────────────────────────────────────────────────────────
  Widget _buildLoginButton() {
    return GestureDetector(
      onTap: _isLoading ? null : login,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: _isLoading
                ? [_muted.withOpacity(0.3), _muted.withOpacity(0.3)]
                : [_cyan.withOpacity(0.9), _cyan],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: _isLoading
              ? []
              : [
                  BoxShadow(
                    color: _cyan.withOpacity(0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Center(
          child: _isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: _ink),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.login_rounded, color: _ink, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'SE CONNECTER',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ── Divider ────────────────────────────────────────────────────────────────
  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Container(height: 0.5, color: _rim)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'OU',
            style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 2),
          ),
        ),
        Expanded(child: Container(height: 0.5, color: _rim)),
      ],
    );
  }

  // ── Register link ──────────────────────────────────────────────────────────
  Widget _buildRegisterLink() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RegisterPage()),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _rim),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Pas encore de compte ?  ',
              style: TextStyle(color: _muted, fontSize: 13),
            ),
            Text(
              'Créer un compte',
              style: TextStyle(
                color: _cyan,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: _cyan.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Ring dots widget ─────────────────────────────────────────────────────────
class _RingDots extends StatelessWidget {
  final AnimationController ctrl;
  final double radius;
  final Color color;
  const _RingDots({
    required this.ctrl,
    required this.radius,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) => SizedBox(
        width: radius * 2 + 6,
        height: radius * 2 + 6,
        child: CustomPaint(
          painter: _RingDotsPainter(ctrl.value, radius, color),
        ),
      ),
    );
  }
}

class _RingDotsPainter extends CustomPainter {
  final double t, radius;
  final Color color;
  _RingDotsPainter(this.t, this.radius, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final paint = Paint()..color = color;
    for (int i = 0; i < 2; i++) {
      final angle = math.pi * 2 * t + math.pi * i;
      canvas.drawCircle(
        Offset(cx + radius * math.cos(angle), cy + radius * math.sin(angle)),
        3,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingDotsPainter _) => true;
}

// ─── Field widget (identique RegisterPage) ────────────────────────────────────
class _AvatarField extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final Color accentColor;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  const _AvatarField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.accentColor = _cyan,
    this.obscure = false,
    this.suffixIcon,
    this.keyboardType,
  });

  @override
  State<_AvatarField> createState() => _AvatarFieldState();
}

class _AvatarFieldState extends State<_AvatarField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = _focused ? widget.accentColor : _muted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: _glass,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _focused ? widget.accentColor.withOpacity(0.6) : _rim,
              width: _focused ? 1.5 : 1,
            ),
            boxShadow: _focused
                ? [
                    BoxShadow(
                      color: widget.accentColor.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ]
                : [],
          ),
          child: Focus(
            onFocusChange: (v) => setState(() => _focused = v),
            child: TextField(
              controller: widget.controller,
              obscureText: widget.obscure,
              keyboardType: widget.keyboardType,
              style: const TextStyle(
                color: _white,
                fontSize: 14,
                fontFamily: 'monospace',
              ),
              cursorColor: _cyan,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(
                  color: _muted.withOpacity(0.6),
                  fontSize: 13,
                ),
                prefixIcon: Icon(widget.icon, color: color, size: 18),
                suffixIcon: widget.suffixIcon,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Background ────────────────────────────────────────────────────────────────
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
  _Star(math.Random r)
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
    final p = Paint();
    for (final s in stars) {
      final o = (0.08 + math.sin((t + s.phase) * math.pi) * 0.37).clamp(
        0.0,
        1.0,
      );
      p.color = Color.fromRGBO(0, 200, 232, o);
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.size, p);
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
    final p = Paint()
      ..color = const Color(0x03002040)
      ..strokeWidth = 2;
    for (double y = 0; y < size.height; y += 4)
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }

  @override
  bool shouldRepaint(_ScanlinePainter _) => false;
}

// ─── Painters ─────────────────────────────────────────────────────────────────
class _HexPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    void hex(double inset, double w) {
      final p = Paint()
        ..color = _cyan.withOpacity(0.05)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w;
      final cx = size.width / 2, cy = size.height / 2;
      final r = size.width / 2 * (1 - inset);
      final path = Path();
      for (int i = 0; i < 6; i++) {
        final a = math.pi / 180 * (60 * i - 30);
        final x = cx + r * math.cos(a), y = cy + r * math.sin(a);
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      path.close();
      canvas.drawPath(path, p);
    }

    hex(0.02, 0.8);
    hex(0.10, 0.4);
  }

  @override
  bool shouldRepaint(_HexPainter _) => false;
}

class _DashedRingPainter extends CustomPainter {
  final Color color;
  final bool solid;
  const _DashedRingPainter({required this.color, this.solid = false});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = size.width / 2 - 1;
    final center = Offset(size.width / 2, size.height / 2);
    if (solid) {
      canvas.drawCircle(center, r, p);
      return;
    }
    final circ = 2 * math.pi * r;
    const dash = 4.0, total = 8.0;
    final count = (circ / total).floor();
    final angle = 2 * math.pi / count;
    for (int i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        i * angle,
        angle * (dash / total),
        false,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter _) => false;
}
