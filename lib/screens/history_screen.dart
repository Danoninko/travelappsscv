import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoIcons, CupertinoTextField, showCupertinoModalPopup;
import 'package:material_ui/material_ui.dart';
import '../liquid_glass.dart';
import '../models/attraction.dart';
import '../widgets/attraction_card.dart';

/// Screens 5 & 6 (`Historija`): switches between the guest `Profil` CTA view
/// and the authenticated `Historija | Zabilježeno` segmented list.
class HistoryScreen extends StatefulWidget {
  final bool isLoggedIn;
  final List<Attraction> history;
  final List<Attraction> savedAttractions;
  final VoidCallback onLoginSuccess;
  final VoidCallback onLogout;
  final ValueChanged<Attraction> onOpenAttraction;

  const HistoryScreen({
    super.key,
    required this.isLoggedIn,
    required this.history,
    required this.savedAttractions,
    required this.onLoginSuccess,
    required this.onLogout,
    required this.onOpenAttraction,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const Color _iosBlue = Color(0xFF007AFF);
  static const Color _iosLabel = Color(0xFF1C1C1E);
  static const Color _iosSecondary = Color(0xFF6E6E73);

  int _segmentIndex = 0;

  void _openAuthSheet({required bool isRegister}) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) {
        return _AuthLiquidGlassSheet(
          isRegister: isRegister,
          onAuthenticated: () {
            Navigator.of(sheetContext).pop();
            widget.onLoginSuccess();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: widget.isLoggedIn
            ? _buildSignedInView()
            : _buildGuestView(),
      ),
    );
  }

  Widget _buildGuestView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Historija',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.7,
              color: _iosLabel,
            ),
          ),
          const Spacer(flex: 3),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E5EA),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.person,
                    size: 24,
                    color: _iosLabel,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Profil',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: _iosLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Za pristup informacija kreirajte račun',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
              color: _iosLabel,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              'Kreirajte račun da biste pristupili zabilježenim i prethodno posjećenim lokacijama.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: _iosSecondary,
              ),
            ),
          ),
          const Spacer(flex: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: LiquidGlassButton(
              label: 'Prijavi se',
              prominent: false,
              height: 50,
              tintColor: const Color(0xFFF2F2F7),
              tintOpacity: 0.90,
              borderRadius: 999,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
              onPressed: () => _openAuthSheet(isRegister: false),
              child: const Center(
                child: Text(
                  'Prijavi se',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: _iosLabel,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: LiquidGlassButton(
              label: 'Registriraj se',
              prominent: true,
              height: 50,
              tintColor: _iosBlue,
              tintOpacity: 0.92,
              darkStyle: true,
              borderRadius: 999,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shadows: [
                BoxShadow(
                  color: _iosBlue.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
              onPressed: () => _openAuthSheet(isRegister: true),
              child: const Center(
                child: Text(
                  'Registriraj se',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignedInView() {
    final items =
        _segmentIndex == 0 ? widget.history : widget.savedAttractions;

    return ListView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 118),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Historija',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.7,
                color: _iosLabel,
              ),
            ),
            LiquidGlassIconButton(
              icon: CupertinoIcons.person_crop_circle,
              sfSymbol: 'person.crop.circle',
              iconSize: 22,
              size: 40,
              tooltip: 'Odjavi se',
              onPressed: widget.onLogout,
            ),
          ],
        ),
        const SizedBox(height: 14),
        LiquidGlassSegmentedControl(
          labels: const ['Historija', 'Zabilježeno'],
          selectedIndex: _segmentIndex,
          fullWidth: true,
          onChanged: (index) => setState(() => _segmentIndex = index),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(
                  _segmentIndex == 0
                      ? CupertinoIcons.clock
                      : CupertinoIcons.bookmark,
                  size: 36,
                  color: _iosSecondary,
                ),
                const SizedBox(height: 10),
                Text(
                  _segmentIndex == 0
                      ? 'Još niste otvorili nijednu atrakciju.'
                      : 'Još niste zabilježili nijednu atrakciju.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: _iosSecondary),
                ),
              ],
            ),
          )
        else
          ...items.map(
            (item) => AttractionListCard(
              attraction: item,
              onTap: () => widget.onOpenAttraction(item),
            ),
          ),
      ],
    );
  }
}

class _AuthLiquidGlassSheet extends StatefulWidget {
  final bool isRegister;
  final VoidCallback onAuthenticated;

  const _AuthLiquidGlassSheet({
    required this.isRegister,
    required this.onAuthenticated,
  });

  @override
  State<_AuthLiquidGlassSheet> createState() => _AuthLiquidGlassSheetState();
}

class _AuthLiquidGlassSheetState extends State<_AuthLiquidGlassSheet> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _acceptedTerms = true;
  String _error = '';

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _submit() {
    final user = _userController.text.trim();
    final pass = _passController.text.trim();

    if (user.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Unesite korisničko ime i lozinku.');
      return;
    }
    if (!_acceptedTerms) {
      setState(() => _error = 'Morate prihvatiti uslove korištenja.');
      return;
    }
    widget.onAuthenticated();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
        child: LiquidGlassSurface(
          borderRadius: 32,
          blurSigma: 30,
          tintColor: Colors.white,
          tintOpacity: 0.86,
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    LiquidGlassIconButton(
                      icon: CupertinoIcons.xmark,
                      sfSymbol: 'xmark',
                      iconSize: 16,
                      size: 36,
                      tooltip: 'Zatvori',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        widget.isRegister ? 'Registriraj se' : 'Prijavi se',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1C1C1E),
                        ),
                      ),
                    ),
                    const SizedBox(width: 36),
                  ],
                ),
                const SizedBox(height: 16),
                CupertinoTextField(
                  controller: _userController,
                  placeholder: 'Korisničko ime (npr. admin)',
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(height: 10),
                CupertinoTextField(
                  controller: _passController,
                  placeholder: 'Lozinka (npr. 2026)',
                  obscureText: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    'Prihvatam uslove korištenja',
                    style: TextStyle(fontSize: 13.5, color: Color(0xFF1C1C1E)),
                  ),
                  value: _acceptedTerms,
                  onChanged: (v) =>
                      setState(() => _acceptedTerms = v ?? false),
                ),
                if (_error.isNotEmpty) ...[
                  Text(
                    _error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFFF3B30),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 8),
                LiquidGlassButton(
                  label: widget.isRegister ? 'Kreiraj račun' : 'Nastavi',
                  prominent: true,
                  height: 50,
                  tintColor: const Color(0xFF007AFF),
                  tintOpacity: 0.92,
                  darkStyle: true,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onPressed: _submit,
                  child: Center(
                    child: Text(
                      widget.isRegister ? 'Kreiraj račun' : 'Nastavi',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
