import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/explore/data/terms_repository.dart';
import 'package:codeatlas_mobile/features/glossary/presentation/turkish_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/learning_app.dart';

const _terms = [
  Term(
    id: 1,
    name: 'İndeks',
    definition: 'Aramayı hızlandırır.',
    category: 'Veritabanı',
    level: 'Orta',
  ),
  Term(
    id: 2,
    name: 'Constructor',
    definition: 'Nesneyi başlatır.',
    category: 'OOP',
    level: 'Başlangıç',
    area: 'Java',
    example: 'Kitap k = new Kitap();',
    analogy: 'Kurulum adımı.',
  ),
  Term(
    id: 3,
    name: 'Class ve Object',
    definition: 'Kalıp ve örnek.',
    category: 'OOP',
    level: 'Başlangıç',
  ),
  Term(
    id: 4,
    name: 'Çoklu iş parçacığı',
    definition: 'Aynı anda yürütme.',
    category: 'Performans',
    level: 'İleri',
  ),
];

void main() {
  late LearningApp app;
  setUp(() {
    app = LearningApp();
    app.terms.onTerms = () async => _terms;
  });

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  test('Türk alfabesi sırası ve harf başlığı', () {
    final names = ['Zip', 'İndeks', 'Çoklu', 'Cache', 'Ismi', 'Şema', 'Sınıf']
      ..sort(compareTurkish);
    expect(names, ['Cache', 'Çoklu', 'Ismi', 'İndeks', 'Sınıf', 'Şema', 'Zip']);
    expect(initialOf('indeks'), 'İ');
    expect(initialOf('N+1'), 'N');
    expect(initialOf('3 katman'), '#');
  });

  test('terim JSON alanları okunur, boş olanlar yok sayılır', () {
    final term = Term.fromJson({
      'id': 1,
      'ad': 'API',
      'basitTanim': 'Arayüz.',
      'alan': 'Backend',
      'kodOrnegi': 'GET /x',
      'benzetme': '  ',
    });
    expect(term.area, 'Backend');
    expect(term.example, 'GET /x');
    expect(term.analogy, isNull);
  });

  testWidgets('A-Z gruplanır', (tester) async {
    await app.pump(tester, path: '/glossary');
    for (final letter in ['C', 'Ç', 'İ']) {
      expect(find.byKey(ValueKey('letter-$letter')), findsOneWidget);
    }
    expect(
      top(tester, 'Class ve Object'),
      lessThan(top(tester, 'Constructor')),
    );
    expect(
      top(tester, 'Constructor'),
      lessThan(top(tester, 'Çoklu iş parçacığı')),
    );
    expect(top(tester, 'Çoklu iş parçacığı'), lessThan(top(tester, 'İndeks')));
  });

  testWidgets('arama Türkçe harfe duyarsız; filtreler birlikte çalışır', (
    tester,
  ) async {
    await app.pump(tester, path: '/glossary');
    await tester.enterText(find.byType(TextField), 'INDEKS');
    await tester.pumpAndSettle();
    expect(find.text('İndeks'), findsOneWidget);
    expect(find.text('Constructor'), findsNothing);
    await tapAndSettle(tester, find.byTooltip('Aramayı temizle'));

    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'OOP'));
    expect(find.text('Constructor'), findsOneWidget);
    expect(find.text('İndeks'), findsNothing);

    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'İleri'));
    expect(find.text('Eşleşen terim yok.'), findsOneWidget);

    await tapAndSettle(tester, find.text('Tüm kategoriler'));
    expect(find.text('Çoklu iş parçacığı'), findsOneWidget);
  });

  testWidgets('detay yalnızca var olan alanları gösterir', (tester) async {
    await app.pump(tester, path: '/glossary');
    await tapAndSettle(tester, find.text('Constructor'));
    for (final text in [
      'Tanım',
      'Nesneyi başlatır.',
      'OOP',
      'Başlangıç',
      'Java',
      'Örnek',
      'Kitap k = new Kitap();',
      'Benzetme',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Teknik açıklama'), findsNothing);
    expect(find.textContaining('İlgili'), findsNothing);

    await tapAndSettle(tester, find.byTooltip('Geri'));
    await tapAndSettle(tester, find.text('İndeks'));
    expect(find.text('Örnek'), findsNothing);
  });

  testWidgets('hata, boş ve bulunamayan terim', (tester) async {
    app.terms.onTerms = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/glossary');
    expect(find.text('Sunucuya ulaşılamıyor.'), findsOneWidget);

    app.terms.onTerms = () async => [];
    await tapAndSettle(tester, find.text('Tekrar Dene'));
    expect(find.text('Henüz terim eklenmemiş.'), findsOneWidget);
  });

  testWidgets('olmayan terim açıklanır', (tester) async {
    await app.pump(tester, path: '/glossary/99');
    expect(find.text('Bu terim bulunamadı.'), findsOneWidget);
  });
}
