import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:interntrack_flutter/main.dart';

void main() {
  testWidgets('InternTrack signs in and shows HomeScreen', (
    WidgetTester tester,
  ) async {
    // 1. Подменяем нативный Keychain/Keystore пустой памятью для теста
    FlutterSecureStorage.setMockInitialValues({});

    // 2. Запускаем приложение и ждём, пока завершится restore()
    await tester.pumpWidget(const InternTrackApp());
    await tester.pumpAndSettle();

    // 3. Проверяем, что неавторизованный пользователь попал на LoginScreen
    expect(find.text('Welcome to InternTrack'), findsOneWidget);
    expect(find.text('Sign in'), findsNWidgets(2)); // заголовок AppBar и кнопка

    // 4. Вводим email и пароль в два поля TextFormField
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'altynai@example.com');
    await tester.enterText(fields.at(1), 'secret123');

    // 5. Нажимаем кнопку входа и ждём окончания анимаций/запроса
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    // 6. Проверяем, что AuthGate переключил нас на HomeScreen с нашим email
    expect(find.text('InternTrack'), findsOneWidget);
    expect(find.text('Welcome, altynai@example.com!'), findsOneWidget);
  });
}
