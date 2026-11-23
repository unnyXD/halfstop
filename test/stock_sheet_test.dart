import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halfstop/design.dart';
import 'package:halfstop/stock_catalog.dart';
import 'package:halfstop/stock_sheet.dart';

Stock _film(
  String id,
  String name, {
  String type = 'negative',
  String use = 'still',
  String channel = 'color',
}) {
  return Stock(
    id: id,
    name: name,
    stage: 'filming',
    support: 'film',
    category: StockCategory.shootFilm,
    type: type,
    channelModel: channel,
    use: use,
  );
}

const _paper = Stock(
  id: 'kodak_portra_endura',
  name: 'Kodak Professional Portra Endura',
  stage: 'printing',
  support: 'paper',
  category: StockCategory.paper,
);

final _stocks = <Stock>[
  _film('fujifilm_c200', 'Fujifilm C200'),
  _film('fujifilm_provia_100f', 'Fujifilm Provia 100F', type: 'positive'),
  _film('kodak_portra_400', 'Kodak Portra 400'),
  _film('kodak_portra_800', 'Kodak Portra 800'),
  _film('kodak_vision3_500t', 'Kodak Vision3 500T', use: 'cine'),
  _film('kodak_verita_200d', 'Kodak Verita 200D', use: 'cine'),
  _film('ilford_hp5_plus', 'Ilford HP5 Plus'),
  _paper,
];

/// A system CJK face, so a rendered preview is legible: the test font draws
/// every glyph as a box.
Future<void> _loadCjk() async {
  const candidates = [
    r'C:\Windows\Fonts\simhei.ttf',
    r'C:\Windows\Fonts\Deng.ttf',
    r'C:\Windows\Fonts\simfang.ttf',
  ];
  for (final path in candidates) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    final loader = FontLoader('CJK')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
    return;
  }
}

Widget _harness({bool filmShelf = true}) {
  final base = ThemeData.dark(useMaterial3: true);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: base.copyWith(
      scaffoldBackgroundColor: Spk.background,
      colorScheme: base.colorScheme.copyWith(
        primary: Spk.tint,
        surface: Spk.sheet,
        onSurface: Spk.label,
      ),
      textTheme: base.textTheme.apply(fontFamily: 'CJK'),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Spk.sheet,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: Spk.tertiaryLabel,
      ),
    ),
    home: Scaffold(
      backgroundColor: Spk.background,
      body: StockSheet(
        stocks: _stocks,
        selectedId: filmShelf ? 'kodak_portra_400' : 'kodak_portra_endura',
        showFilm: filmShelf,
        printLuts: const {
          'kodak_portra_endura': {'paired_film': 'kodak_portra_400'},
        },
        nameOf: (id) => _stocks
            .firstWhere(
              (stock) => stock.id == id,
              orElse: () => _paper,
            )
            .name,
        glyphOf: (stock, width) => Container(
          width: width,
          height: width * 54 / 44,
          decoration: BoxDecoration(
            color: const Color(0xFFE9A81C),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0x33000000), width: 0.7),
          ),
        ),
      ),
    ),
  );
}

void main() {
  test('a stock reads as the shelf describes it', () {
    final portra = _film('kodak_portra_400', 'Kodak Portra 400');
    expect(portra.kindLabel, '彩色负片');
    expect(portra.speedLabel, '400');
    expect(portra.metaLabel, '彩色负片 · ISO 400');
    expect(
      _film('k', 'Kodak Vision3 500T', use: 'cine').metaLabel,
      '彩色电影负片 · ISO 500T',
    );
    expect(
      _film('k', 'Fujifilm Provia 100F', type: 'positive').kindLabel,
      '彩色反转片',
    );
    expect(_film('k', 'Ilford HP5 Plus').speedLabel, isNull);
    expect(_paper.metaLabel, '相纸');
  });

  testWidgets('the sheet lists a shelf and returns the tapped stock',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    String? picked;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  picked = await StockSheet.show(
                    context,
                    stocks: _stocks,
                    selectedId: 'kodak_portra_400',
                    showFilm: true,
                    printLuts: const {},
                    nameOf: (id) => id,
                    glyphOf: (stock, width) => const SizedBox.square(
                      dimension: 34,
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('胶片'), findsWidgets);
    expect(find.text('Kodak Vision3 500T'), findsOneWidget);
    expect(find.text('彩色电影负片 · ISO 500T'), findsOneWidget);
    expect(find.text('Kodak Professional Portra Endura'), findsNothing);

    await tester.tap(find.text('Kodak Vision3 500T'));
    await tester.pumpAndSettle();
    expect(picked, 'kodak_vision3_500t');
  });

  for (final filmShelf in [true, false]) {
    testWidgets('renders the ${filmShelf ? 'film' : 'paper'} shelf preview',
        (tester) async {
      await tester.runAsync(_loadCjk);
      await tester.binding.setSurfaceSize(const Size(412, 900));
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: key, child: _harness(filmShelf: filmShelf)),
      );
      await tester.pumpAndSettle();

      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      final out = File(
        '.workbuddy/tmp/preview_stock_${filmShelf ? 'film' : 'paper'}.png',
      );
      out.parent.createSync(recursive: true);
      out.writeAsBytesSync(bytes!);
      expect(out.lengthSync(), greaterThan(1000));
    });
  }
}
