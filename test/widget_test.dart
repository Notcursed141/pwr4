import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zametki/main.dart';

void main() {
  testWidgets('заметку можно сохранить, открыть, отметить, изменить и удалить', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Заметок пока нет'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Купить хлеб');
    await tester.tap(find.text('Сохранить'));
    await tester.pump();

    expect(find.text('Купить хлеб'), findsOneWidget);

    print('before tap ${tester.binding.clock.now()}');
    await tester.tap(find.byType(ListTile));
    print('after tap ${tester.binding.clock.now()}');
    await tester.pump(const Duration(milliseconds: 300));
    print('after pump ${tester.binding.clock.now()}');
    expect(find.text('Закрыть'), findsOneWidget);
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Купить хлеб'));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(find.text('Купить хлеб'));
    await tester.pump();
    expect(find.text('⭐'), findsOneWidget);
    expect(find.text('Закрыть'), findsNothing);

    await tester.longPress(find.text('Купить хлеб'));
    await tester.pump();
    expect(find.text('Редактируется заметка 1'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Купить молоко');
    await tester.tap(find.text('Сохранить'));
    await tester.pump();

    expect(find.text('Купить молоко'), findsOneWidget);
    expect(find.text('Купить хлеб'), findsNothing);
    expect(find.text('⭐'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('⭐'), findsNothing);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Заметок пока нет'), findsOneWidget);
  });
}
