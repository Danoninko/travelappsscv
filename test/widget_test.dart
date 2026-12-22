import 'dart:convert';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/main.dart';

/// 1x1 transparent PNG so map tests never hit the network.
final Uint8List _kTransparentPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

class _OfflineTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_kTransparentPng);
  }
}

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MojaAplikacija(mapTileProvider: _OfflineTileProvider()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Screen 1 renders Atrakcije, categories, featured card, nearby, and tab bar',
      (tester) async {
    await pumpApp(tester);

    expect(find.text('Atrakcije'), findsWidgets);
    expect(find.text('Sve'), findsOneWidget);
    expect(find.text('Historija'), findsWidgets);
    expect(find.text('Priroda'), findsOneWidget);
    expect(find.text('Kultura'), findsOneWidget);
    expect(find.text('Avantura'), findsOneWidget);
    expect(find.text('Izdvojeno'), findsOneWidget);
    expect(find.text('Stari most'), findsWidgets);
    expect(find.text('Popularno u blizini'), findsOneWidget);
    expect(find.text('Baščaršija'), findsWidgets);
    expect(find.text('Vodopad Kravica'), findsWidgets);
    expect(find.text('Otkrij'), findsOneWidget);
    expect(find.text('Mapa'), findsOneWidget);
  });

  testWidgets('Screen 2 opens Stari most, Mostar with floating tab bar visible',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Izdvojeno'));
    await tester.pumpAndSettle();

    expect(find.text('Stari most, Mostar'), findsOneWidget);
    expect(find.text('Historijski spomenik'), findsOneWidget);
    expect(find.text('UNESCO Svjetska baština'), findsOneWidget);
    expect(find.text('Stari grad, 88000 Mostar'), findsOneWidget);
    expect(find.text('55 km'), findsOneWidget);
    expect(find.text('Prikaži na mapi'), findsOneWidget);
    // Floating Liquid Glass Tab Bar remains visible
    expect(find.text('Otkrij'), findsOneWidget);
    expect(find.text('Mapa'), findsOneWidget);
    expect(find.text('Historija'), findsWidgets);
  });

  testWidgets('Screen 3 shows map sheet and Screen 4 dismisses it via close button',
      (tester) async {
    await pumpApp(tester);

    // Go to Mapa tab (centered on Sarajevo showing Skakavac 4.4 and Vrelo Bosne 4.7)
    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();

    // Screen 3: map sheet open behind floating tab bar
    expect(find.text('Vodopad Skakavac'), findsWidgets);
    expect(find.text('Vrelo Bosne'), findsWidgets);
    expect(find.byTooltip('Zatvori listu atrakcija'), findsOneWidget);

    // Close sheet -> Screen 4
    await tester.tap(find.byTooltip('Zatvori listu atrakcija'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Zatvori listu atrakcija'), findsNothing);
    // Map rating markers remain visible around Sarajevo
    expect(find.text('4.4'), findsOneWidget);
    expect(find.text('4.7'), findsWidgets);
  });

  testWidgets('Prikaži na mapi switches from Screen 2 to Mapa tab and focuses attraction',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Izdvojeno'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Prikaži na mapi'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Zatvori listu atrakcija'), findsOneWidget);
    expect(find.text('Stari most'), findsWidgets);
  });

  testWidgets('Screen 5 guest view transitions to Screen 6 after signing in',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Historija').last);
    await tester.pumpAndSettle();

    // Screen 5: guest prompt
    expect(find.text('Profil'), findsOneWidget);
    expect(
      find.text('Za pristup informacija kreirajte račun'),
      findsOneWidget,
    );
    expect(find.text('Prijavi se'), findsOneWidget);
    expect(find.text('Registriraj se'), findsOneWidget);

    // Open sign-in sheet and authenticate
    await tester.tap(find.text('Prijavi se'));
    await tester.pumpAndSettle();

    final fields = find.byType(CupertinoTextField);
    await tester.enterText(fields.at(0), 'admin');
    await tester.enterText(fields.at(1), '2026');
    await tester.tap(find.text('Nastavi'));
    await tester.pumpAndSettle();

    // Screen 6: segmented control + cards
    expect(find.text('Zabilježeno'), findsOneWidget);
    expect(find.text('Baščaršija'), findsWidgets);
    expect(find.text('Vodopad Kravica'), findsWidgets);
  });
}
