import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';
import 'atrakcije_screen.dart';

void main() {
  runApp(const MojaAplikacija());
}

class MojaAplikacija extends StatelessWidget {
  const MojaAplikacija({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PocetniEkran(),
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
      appBar: AppBar(
        title: const Text('Moja aplikacija'),
        backgroundColor: Colors.blue,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            // SLIKA
            Image.asset(
              'lib/assets/dd.png',
              width: 200,
              height: 150,
              fit: BoxFit.contain,
            ),


            // RAZMAK IZMEĐU SLIKE I DUGMETA
            const SizedBox(height: 20),

            // DUGME ZA OTVARANJE DRUGOG EKRANA
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const PrijavaEkran(),
                  ),
                );
              },
              child: const Text('Klikni'),
            ),

          ],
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
  State<PrijavaEkran> createState() =>
      _PrijavaEkranState();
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
      } else if (korisnik == 'admin' &&
          lozinka == '2026') {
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
      appBar: AppBar(
        title: const Text('Prijava korisnika'),
        backgroundColor: Colors.blue,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // NASLOV
              const Text(
                'Prijavite se',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 20),

              // KORISNIČKO IME
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 300,
                ),
                child: TextField(
                  controller: korisnikController,
                  decoration: const InputDecoration(
                    labelText: 'Korisničko ime',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // LOZINKA
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 300,
                ),
                child: TextField(
                  controller: lozinkaController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Lozinka',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // PRIHVATANJE USLOVA
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 300,
                ),
                child: CheckboxListTile(
                  title: const Text(
                    'Prihvatam uslove korištenja',
                  ),
                  value: prihvaceniUslovi,
                  onChanged: (novaVrijednost) {
                    setState(() {
                      prihvaceniUslovi =
                          novaVrijednost ?? false;
                    });
                  },
                ),
              ),

              const SizedBox(height: 20),

              // DUGME ZA PRIJAVU
              ElevatedButton(
                onPressed: provjeriPrijavu,
                child: const Text('Prijavi se'),
              ),

              const SizedBox(height: 20),

              // PORUKA O PRIJAVI
              Text(
                poruka,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.red,
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}