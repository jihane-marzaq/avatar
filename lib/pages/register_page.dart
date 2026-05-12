import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/auth/signup.dart';
import 'dart:math' as math;

// ─── Palette AVATAR OS ────────────────────────────────────────────────────────
const _ink = Color(0xFF0A0D16);
const _card = Color(0xFF151C2E);
const _glass = Color(0xFF1A2440);
const _rim = Color(0xFF1F2D4A);
const _cyan = Color(0xFF00C8E8);
const _teal = Color(0xFF00E5A0);
const _muted = Color(0xFF4A5880);
const _pale = Color(0xFF8A9BBF);
const _white = Color(0xFFE8EEFF);

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with TickerProviderStateMixin {
  final authService = AuthService();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  late AnimationController _ringCtrl;
  late AnimationController _pulseCtrl;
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
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    _fadeCtrl.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void signUp() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (password != confirmPassword) {
      _showSnack('Les mots de passe ne correspondent pas', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await authService.signUpWithEmailPassword(email, password);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _showSnack('Échec de l\'inscription : $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    final color = isError ? const Color(0xFFFF6B6B) : _teal;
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
              child: Column(
                children: [
                  _buildNav(),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                      child: Column(
                        children: [
                          _buildHero(),
                          const SizedBox(height: 24),
                          _buildSectionHeader('CRÉER UN COMPTE'),
                          const SizedBox(height: 12),
                          _buildForm(),
                          const SizedBox(height: 20),
                          _buildSignUpButton(),
                          const SizedBox(height: 20),
                          _buildLoginLink(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Nav ────────────────────────────────────────────────────────────────────
  Widget _buildNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          _NavBtn(onTap: () => Navigator.maybePop(context)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'INSCRIPTION',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _cyan,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'NOUVEAU COMPTE · AVATAR OS',
                  style: TextStyle(
                    fontSize: 10,
                    color: _muted,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero ───────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return SizedBox(
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _ringCtrl,
            child: SizedBox(
              width: 160,
              height: 160,
              child: CustomPaint(painter: _HexPainter()),
            ),
          ),
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Transform.scale(
              scale: 0.8 + _pulseCtrl.value * 0.25,
              child: Container(
                width: 110,
                height: 110,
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
          RotationTransition(
            turns: Tween(begin: 0.0, end: -1.0).animate(_ringCtrl),
            child: SizedBox(
              width: 100,
              height: 100,
              child: CustomPaint(
                painter: _DashedRingPainter(color: _cyan.withOpacity(0.2)),
              ),
            ),
          ),
          RotationTransition(
            turns: _ringCtrl,
            child: SizedBox(
              width: 78,
              height: 78,
              child: CustomPaint(
                painter: _DashedRingPainter(
                  color: _cyan.withOpacity(0.35),
                  solid: true,
                ),
              ),
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0x3300C8E8), Color(0x337B68EE)],
              ),
              border: Border.all(color: _cyan.withOpacity(0.5), width: 1.5),
            ),
            child: const Icon(
              Icons.person_add_outlined,
              color: _cyan,
              size: 24,
            ),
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
          const SizedBox(height: 14),
          _AvatarField(
            controller: confirmPasswordController,
            label: 'CONFIRMER LE MOT DE PASSE',
            hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            accentColor: _teal,
            obscure: _obscureConfirm,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _muted,
                size: 18,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
        ],
      ),
    );
  }

  // ── Button ─────────────────────────────────────────────────────────────────
  Widget _buildSignUpButton() {
    return GestureDetector(
      onTap: _isLoading ? null : signUp,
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
                    color: _cyan.withOpacity(0.3),
                    blurRadius: 20,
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
                  children: [
                    const Icon(Icons.person_add_rounded, color: _ink, size: 18),
                    const SizedBox(width: 8),
                    const Text(
                      'CRÉER MON COMPTE',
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

  // ── Login link ─────────────────────────────────────────────────────────────
  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Déjà un compte ?  ',
          style: TextStyle(color: _muted, fontSize: 13),
        ),
        GestureDetector(
          onTap: () => Navigator.maybePop(context),
          child: Text(
            'Se connecter',
            style: TextStyle(
              color: _cyan,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              decoration: TextDecoration.underline,
              decorationColor: _cyan.withOpacity(0.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Field widget ──────────────────────────────────────────────────────────────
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

// ─── Nav button ────────────────────────────────────────────────────────────────
class _NavBtn extends StatefulWidget {
  final VoidCallback onTap;
  const _NavBtn({required this.onTap});
  @override
  State<_NavBtn> createState() => _NavBtnState();
}

class _NavBtnState extends State<_NavBtn> {
  bool _p = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: widget.onTap,
    onTapDown: (_) => setState(() => _p = true),
    onTapUp: (_) => setState(() => _p = false),
    onTapCancel: () => setState(() => _p = false),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: _p ? _glass : _card,
        border: Border.all(color: _p ? _cyan : _rim),
      ),
      child: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: _p ? _cyan : _pale,
        size: 18,
      ),
    ),
  );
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
