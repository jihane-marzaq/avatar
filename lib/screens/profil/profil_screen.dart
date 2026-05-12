import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/login_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/user_model.dart';
import '../../services/supabase_service.dart';

// ── Design tokens ────────────────────────────────────────────────────────────
class AvatarTheme {
  static const ink = Color(0xFF0A0D16);
  static const deep = Color(0xFF0F1420);
  static const card = Color(0xFF151C2E);
  static const glass = Color(0xFF1A2440);
  static const rim = Color(0xFF1F2D4A);
  static const cyan = Color(0xFF00C8E8);
  static const teal = Color(0xFF00E5A0);
  static const violet = Color(0xFF7B68EE);
  static const ember = Color(0xFFFF6B6B);
  static const muted = Color(0xFF4A5880);
  static const pale = Color(0xFF8A9BBF);
  static const white = Color(0xFFE8EEFF);
}

// ── Entry point ───────────────────────────────────────────────────────────────
class ProfilScreen extends StatefulWidget {
  final int userId;
  const ProfilScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen>
    with TickerProviderStateMixin {
  final service = SupabaseService();
  UserModel? user;
  bool isLoading = true;
  String? errorMessage;

  // Animations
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
      duration: const Duration(seconds: 10),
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
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    loadUser();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    _blinkCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void loadUser() async {
    try {
      final data = await service.getUserById(widget.userId);
      setState(() {
        user = data;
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

  String getGenderLabel(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
      case 'homme':
        return '♂ Homme';
      case 'female':
      case 'femme':
        return '♀ Femme';
      default:
        return gender ?? 'Non renseigné';
    }
  }

  // Initiales
  String get initials {
    final f = (user?.first_name.isNotEmpty ?? false)
        ? user!.first_name[0]
        : '?';
    final l = (user?.last_name.isNotEmpty ?? false) ? user!.last_name[0] : '?';
    return '$f$l';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 77, 2, 83),
      body: Stack(
        children: [
          // ── Starfield background ──
          const _Starfield(),
          // ── Scanline overlay ──
          const _Scanlines(),
          // ── Content ──
          SafeArea(
            child: isLoading
                ? const _LoadingView()
                : errorMessage != null
                ? _ErrorView(message: errorMessage!, onRetry: loadUser)
                : user == null
                ? const _EmptyView()
                : FadeTransition(opacity: _fadeAnim, child: _buildBody()),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        _buildNav(),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHero(),
                const SizedBox(height: 20),
                _buildSectionHeader('INFORMATIONS PERSONNELLES'),
                const SizedBox(height: 10),
                _buildInfoGrid(),
                const SizedBox(height: 20),
                _buildSectionHeader('SUIVI MÉDICAL'),
                const SizedBox(height: 10),
                _buildMedCard(),
                const SizedBox(height: 20),
                _buildSectionHeader('SESSION'),
                const SizedBox(height: 10),
                _buildLogoutCard(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Nav bar ────────────────────────────────────────────────────────────────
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
                  'PROFIL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AvatarTheme.cyan,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'PATIENT · AVATAR OS',
                  style: TextStyle(
                    fontSize: 10,
                    color: AvatarTheme.muted,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          _NavBtn(
            icon: Icons.logout_rounded,
            color: AvatarTheme.ember,
            borderColor: AvatarTheme.ember.withOpacity(0.4),
            bgColor: AvatarTheme.ember.withOpacity(0.08),
            onTap: _showLogoutDialog,
          ),
        ],
      ),
    );
  }

  // ── Hero ───────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: BoxDecoration(
        color: AvatarTheme.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AvatarTheme.rim),
      ),
      child: Stack(
        children: [
          // Rotating hex background
          Positioned(
            top: -40,
            right: -40,
            child: RotationTransition(
              turns: _ringCtrl,
              child: SizedBox(
                width: 180,
                height: 180,
                child: CustomPaint(painter: _HexPainter()),
              ),
            ),
          ),
          Column(
            children: [
              // Avatar cluster
              SizedBox(
                height: 110,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Glow pulse
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (_, __) => Transform.scale(
                        scale: 0.8 + _pulseCtrl.value * 0.3,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AvatarTheme.cyan.withOpacity(
                                  0.25 * _pulseCtrl.value,
                                ),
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
                        width: 110,
                        height: 110,
                        child: CustomPaint(
                          painter: _DashedCirclePainter(
                            color: AvatarTheme.cyan.withOpacity(0.2),
                            dash: 4,
                          ),
                        ),
                      ),
                    ),
                    // Inner ring with dots
                    RotationTransition(
                      turns: Tween(begin: 0.0, end: 1.0).animate(
                        AnimationController(
                          vsync: this,
                          duration: const Duration(seconds: 8),
                        )..repeat(),
                      ),
                      child: SizedBox(
                        width: 90,
                        height: 90,
                        child: CustomPaint(
                          painter: _DashedCirclePainter(
                            color: AvatarTheme.cyan.withOpacity(0.35),
                            dash: 100,
                            dotted: true,
                          ),
                        ),
                      ),
                    ),
                    // Core
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0x330000C8E8), Color(0x337B68EE)],
                        ),
                        border: Border.all(
                          color: AvatarTheme.cyan.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AvatarTheme.cyan,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Name
              Text(
                '${user!.first_name} ${user!.last_name}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AvatarTheme.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user!.email,
                style: TextStyle(
                  fontSize: 12,
                  color: AvatarTheme.muted,
                  fontFamily: 'monospace',
                ),
              ),

              const SizedBox(height: 16),

              // Pills
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _StatusPill(
                    label: 'DOSSIER ACTIF',
                    color: AvatarTheme.teal,
                    blink: _blinkCtrl,
                  ),
                  _IdPill(label: 'ID #00142'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Section header ─────────────────────────────────────────────────────────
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

  // ── Info grid ──────────────────────────────────────────────────────────────
  Widget _buildInfoGrid() {
    final memberSince =
        '${user!.createdAt.day.toString().padLeft(2, '0')} / '
        '${user!.createdAt.month.toString().padLeft(2, '0')} / '
        '${user!.createdAt.year}';
    final days = DateTime.now().difference(user!.createdAt).inDays;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _InfoTileCard(
                  icon: Icons.person_outline_rounded,
                  accentColor: AvatarTheme.cyan,
                  label: 'NOM COMPLET',
                  value: '${user!.first_name}\n${user!.last_name}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTileCard(
                  icon: Icons.cake_outlined,
                  accentColor: AvatarTheme.violet,
                  label: 'ÂGE',
                  value: '${user!.age} ans',
                  valueLarge: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _InfoTileCard(
                  icon: Icons.wc_rounded,
                  accentColor: AvatarTheme.teal,
                  label: 'GENRE',
                  value: getGenderLabel(user!.gender),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTileCard(
                  icon: Icons.phone_outlined,
                  accentColor: AvatarTheme.ember,
                  label: 'TÉLÉPHONE',
                  value: user!.phone,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Full-width member since tile
          _FullInfoTile(
            icon: Icons.calendar_today_outlined,
            label: 'MEMBRE DEPUIS',
            value: memberSince,
            trailing: '$days jours',
          ),
        ],
      ),
    );
  }

  // ── Medical card ───────────────────────────────────────────────────────────
  Widget _buildMedCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AvatarTheme.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AvatarTheme.cyan.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Animated orbit icon
                SizedBox(
                  width: 66,
                  height: 66,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RotationTransition(
                        turns: _ringCtrl,
                        child: SizedBox(
                          width: 66,
                          height: 66,
                          child: CustomPaint(
                            painter: _DashedCirclePainter(
                              color: AvatarTheme.cyan.withOpacity(0.25),
                              dash: 100,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: AvatarTheme.cyan.withOpacity(0.1),
                          border: Border.all(
                            color: AvatarTheme.cyan.withOpacity(0.3),
                          ),
                        ),
                        child: Icon(
                          Icons.medical_services_outlined,
                          color: AvatarTheme.cyan,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MALADIE SUIVIE',
                      style: TextStyle(
                        fontSize: 10,
                        color: AvatarTheme.muted,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Asthme chronique',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AvatarTheme.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AvatarTheme.teal.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AvatarTheme.teal.withOpacity(0.25),
                        ),
                      ),
                      child: Text(
                        'ACTIF',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AvatarTheme.teal,
                          letterSpacing: 1.5,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),
            Divider(color: AvatarTheme.rim, height: 1),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _MedStat(value: '98%', label: 'SpO₂'),
                ),
                Expanded(
                  child: _MedStat(value: '112', label: 'BPM'),
                ),
                Expanded(
                  child: _MedStat(value: '22', label: 'RPM'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Logout card ────────────────────────────────────────────────────────────
  Widget _buildLogoutCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AvatarTheme.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AvatarTheme.ember.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AvatarTheme.ember.withOpacity(0.1),
                border: Border.all(color: AvatarTheme.ember.withOpacity(0.3)),
              ),
              child: Icon(
                Icons.logout_rounded,
                color: AvatarTheme.ember,
                size: 22,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Déconnexion',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AvatarTheme.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Voulez-vous vraiment vous déconnecter de votre session AVATAR ?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AvatarTheme.muted,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _AvatarButton(
                    label: 'Annuler',
                    color: AvatarTheme.pale,
                    bg: AvatarTheme.glass,
                    borderColor: AvatarTheme.rim,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _AvatarButton(
                    label: 'Déconnecter',
                    color: AvatarTheme.ember,
                    bg: AvatarTheme.ember.withOpacity(0.12),
                    borderColor: AvatarTheme.ember.withOpacity(0.4),
                    onTap: _showLogoutDialog,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Logout dialog ──────────────────────────────────────────────────────────
  void _showLogoutDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AvatarTheme.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AvatarTheme.ember.withOpacity(0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AvatarTheme.ember.withOpacity(0.1),
                  border: Border.all(color: AvatarTheme.ember.withOpacity(0.3)),
                ),
                child: Icon(Icons.logout_rounded, color: AvatarTheme.ember),
              ),
              const SizedBox(height: 14),
              Text(
                'Déconnexion',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AvatarTheme.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Voulez-vous vraiment vous déconnecter ?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AvatarTheme.muted),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _AvatarButton(
                      label: 'Annuler',
                      color: AvatarTheme.pale,
                      bg: AvatarTheme.glass,
                      borderColor: AvatarTheme.rim,
                      onTap: () => Navigator.pop(context, false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _AvatarButton(
                      label: 'Déconnecter',
                      color: AvatarTheme.ember,
                      bg: AvatarTheme.ember.withOpacity(0.12),
                      borderColor: AvatarTheme.ember.withOpacity(0.4),
                      onTap: () => Navigator.pop(context, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm == true) {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      }
    }
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _NavBtn extends StatefulWidget {
  final IconData icon;
  final Color color;
  final Color borderColor;
  final Color? bgColor;
  final VoidCallback onTap;
  const _NavBtn({
    required this.icon,
    required this.color,
    required this.borderColor,
    this.bgColor,
    required this.onTap,
  });

  @override
  State<_NavBtn> createState() => _NavBtnState();
}

class _NavBtnState extends State<_NavBtn> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _hovered = true),
      onTapUp: (_) => setState(() => _hovered = false),
      onTapCancel: () => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color:
              widget.bgColor ??
              (_hovered ? AvatarTheme.glass : AvatarTheme.card),
          border: Border.all(
            color: _hovered ? widget.color : widget.borderColor,
          ),
        ),
        child: Icon(
          widget.icon,
          color: _hovered ? widget.color : widget.color.withOpacity(0.7),
          size: 18,
        ),
      ),
    );
  }
}

class _InfoTileCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String label, value;
  final bool valueLarge;
  const _InfoTileCard({
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.value,
    this.valueLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AvatarTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AvatarTheme.rim),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: accentColor.withOpacity(0.1),
              border: Border.all(color: accentColor.withOpacity(0.2)),
            ),
            child: Icon(icon, color: accentColor, size: 15),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: AvatarTheme.muted,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: valueLarge ? 15 : 13,
              fontWeight: FontWeight.w700,
              color: AvatarTheme.white,
              fontFamily: 'monospace',
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _FullInfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value, trailing;
  const _FullInfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AvatarTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AvatarTheme.rim),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: AvatarTheme.cyan.withOpacity(0.1),
              border: Border.all(color: AvatarTheme.cyan.withOpacity(0.2)),
            ),
            child: Icon(icon, color: AvatarTheme.cyan, size: 15),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: AvatarTheme.muted,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AvatarTheme.white,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            trailing,
            style: TextStyle(
              fontSize: 10,
              color: AvatarTheme.muted,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

class _MedStat extends StatelessWidget {
  final String value, label;
  const _MedStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AvatarTheme.cyan,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: AvatarTheme.muted,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final AnimationController blink;
  const _StatusPill({
    required this.label,
    required this.color,
    required this.blink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: color.withOpacity(0.08),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: blink,
            builder: (_, __) => Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.4 + blink.value * 0.6),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(blink.value * 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.8,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

class _IdPill extends StatelessWidget {
  final String label;
  const _IdPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: AvatarTheme.cyan.withOpacity(0.08),
        border: Border.all(color: AvatarTheme.cyan.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.badge_outlined, size: 11, color: AvatarTheme.cyan),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AvatarTheme.cyan,
              letterSpacing: 0.8,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  final String label;
  final Color color, bg, borderColor;
  final VoidCallback onTap;
  const _AvatarButton({
    required this.label,
    required this.color,
    required this.bg,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

// ── State views ───────────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return Center(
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
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 48, color: AvatarTheme.ember),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(color: AvatarTheme.ember, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _AvatarButton(
            label: 'Réessayer',
            color: AvatarTheme.cyan,
            bg: AvatarTheme.cyan.withOpacity(0.08),
            borderColor: AvatarTheme.cyan.withOpacity(0.3),
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Utilisateur introuvable',
        style: TextStyle(color: AvatarTheme.muted),
      ),
    );
  }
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
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: _StarPainter(stars, _ctrl.value),
        child: const SizedBox.expand(),
      ),
    );
  }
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
    final paint = Paint()..color = const Color(0xFF00C8E8);
    for (final s in stars) {
      final cycle = ((t + s.phase) % 1.0);
      final opacity = 0.08 + sin(cycle * pi) * 0.37;
      paint.color = Color.fromRGBO(0, 200, 232, opacity);
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => true;
}

class _Scanlines extends StatelessWidget {
  const _Scanlines();
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScanlinePainter(),
      child: const SizedBox.expand(),
    );
  }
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

class _HexPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00C8E8).withOpacity(0.04)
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
      final a = pi / 180 * (60 * i - 30);
      final x = cx + r * cos(a), y = cy + r * sin(a);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HexPainter _) => false;
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  final double dash;
  final bool dotted;
  const _DashedCirclePainter({
    required this.color,
    required this.dash,
    this.dotted = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = dotted ? 1.5 : 1;

    final r = size.width / 2 - 1;
    if (dash >= 100) {
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), r, paint);
      if (dotted) {
        final dotPaint = Paint()..color = color;
        canvas.drawCircle(Offset(size.width / 2, 1), 3, dotPaint);
        canvas.drawCircle(Offset(size.width / 2, size.height - 1), 3, dotPaint);
      }
      return;
    }

    final circumference = 2 * pi * r;
    final dashCount = circumference / (dash * 2);
    final angle = 2 * pi / dashCount;
    for (int i = 0; i < dashCount.floor(); i++) {
      final startAngle = i * angle;
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: r,
        ),
        startAngle,
        angle * 0.5,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter _) => false;
}
