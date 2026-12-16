import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';
import 'atrakcije_screen.dart';
import 'liquid_glass.dart';

void main() {
  runApp(const MojaAplikacija());
}

class MojaAplikacija extends StatelessWidget {
  const MojaAplikacija({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF007AFF),
      ),
      home: const PocetniEkran(),
    );
  }
}

/// Soft luminous backdrop so Liquid Glass panels refract subtle color depth.
class _LiquidGlassBackdrop extends StatelessWidget {
  final Widget child;

  const _LiquidGlassBackdrop({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFEAF3FF),
            Color(0xFFF6F8FC),
            Color(0xFFE6EEFF),
          ],
        ),
      ),
      child: child,
    );
  }
}

// =====================================
// PRVI EKRAN - SLIKA I DUGME
// =====================================

class PocetniEkran extends StatelessWidget {
  const PocetniEkran({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Moja aplikacija',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1C1C1E),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: _LiquidGlassBackdrop(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: LiquidGlassSurface(
                  borderRadius: 32,
                  blurSigma: 28,
                  tintOpacity: 0.64,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 34,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // SLIKA
                      Image.asset(
                        'lib/assets/dd.png',
                        width: 200,
                        height: 150,
                        fit: BoxFit.contain,
                      ),

                      // RAZMAK IZMEĐU SLIKE I DUGMETA
                      const SizedBox(height: 28),

                      // DUGME ZA OTVARANJE DRUGOG EKRANA
                      LiquidGlassButton(
                        tintColor: const Color(0xFF007AFF),
                        tintOpacity: 0.82,
                        darkStyle: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 42,
                          vertical: 14,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (context) => const PrijavaEkran(),
                            ),
                          );
                        },
                        child: const Text(
                          'Klikni',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================
// DRUGI EKRAN - PRIJAVA KORISNIKA
// =====================================

class PrijavaEkran extends StatefulWidget {
  const PrijavaEkran({super.key});

  @override
  State<PrijavaEkran> createState() => _PrijavaEkranState();
}

class _PrijavaEkranState extends State<PrijavaEkran> {
  final korisnikController = TextEditingController();
  final lozinkaController = TextEditingController();

  String poruka = '';
  bool prihvaceniUslovi = false;

  // PROVJERA PRIJAVE
  void provjeriPrijavu() {
    String korisnik = korisnikController.text;
    String lozinka = lozinkaController.text;

    bool uspjesnaPrijava = false;

    setState(() {
      if (korisnik.isEmpty && lozinka.isEmpty) {
        poruka = 'Unesite korisničko ime i lozinku!';
      } else if (korisnik.isEmpty) {
        poruka = 'Korisničko ime je obavezno!';
      } else if (lozinka.isEmpty) {
        poruka = 'Lozinka je obavezna!';
      } else if (!prihvaceniUslovi) {
        poruka = 'Morate prihvatiti uslove korištenja!';
      } else if (korisnik == 'admin' && lozinka == '2026') {
        poruka = '';
        uspjesnaPrijava = true;
      } else {
        poruka = 'Pogrešni podaci za prijavu!';
      }
    });

    if (uspjesnaPrijava) {
      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => const AtrakcijeScreen(),
        ),
      );
    }
  }

  @override
  void dispose() {
    korisnikController.dispose();
    lozinkaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Prijava korisnika',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1C1C1E),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: _LiquidGlassBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: LiquidGlassSurface(
                  borderRadius: 32,
                  blurSigma: 28,
                  tintOpacity: 0.66,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // NASLOV
                      const Text(
                        'Prijavite se',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1C1C1E),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // KORISNIČKO IME
                      TextField(
                        controller: korisnikController,
                        decoration: InputDecoration(
                          labelText: 'Korisničko ime',
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.72),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.black.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // LOZINKA
                      TextField(
                        controller: lozinkaController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Lozinka',
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.72),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.black.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // PRIHVATANJE USLOVA
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Prihvatam uslove korištenja',
                          style: TextStyle(fontSize: 14),
                        ),
                        value: prihvaceniUslovi,
                        onChanged: (novaVrijednost) {
                          setState(() {
                            prihvaceniUslovi = novaVrijednost ?? false;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      // DUGME ZA PRIJAVU
                      LiquidGlassButton(
                        tintColor: const Color(0xFF007AFF),
                        tintOpacity: 0.84,
                        darkStyle: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 42,
                          vertical: 14,
                        ),
                        onPressed: provjeriPrijavu,
                        child: const Text(
                          'Prijavi se',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      if (poruka.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          poruka,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
