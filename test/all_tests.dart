import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:practical_part2/task1/search_history_service.dart';
import 'package:practical_part2/task1/search_screen.dart';
import 'package:practical_part2/task3/users_repository.dart';
import 'package:practical_part2/task4/cart.dart';

void main() {
  // 1. Unit-тести для Cart (4+ тестів, включаючи перевірку помилки)
  group('Cart unit tests', () {
    late Cart cart;

    setUp(() {
      cart = Cart();
    });

    test('порожній кошик має count == 0', () {
      expect(cart.count, 0);
    });

    test('add додає товар із кількістю за замовчуванням 1', () {
      cart.add('apple');
      expect(cart.count, 1);
    });

    test('add сумує кількість однакових та різних товарів', () {
      cart.add('apple', 2);
      cart.add('banana', 3);
      cart.add('apple', 1);
      expect(cart.count, 6);
    });

    test('remove видаляє товар із кошика', () {
      cart.add('apple', 2);
      cart.add('banana', 3);
      cart.remove('apple');
      expect(cart.count, 3);
    });

    test('add кидає ArgumentError при qty <= 0', () {
      expect(() => cart.add('apple', 0), throwsArgumentError);
      expect(() => cart.add('apple', -5), throwsArgumentError);
    });
  });

  // 2. Widget-тест екрана з Завдання 1
  testWidgets('введений запит зʼявляється в історії пошуку', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = SearchHistoryService(prefs);

    await tester.pumpWidget(
      MaterialApp(home: SearchScreen(service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Історія пошуку порожня'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search_input')), 'Flutter');
    await tester.tap(find.byKey(const Key('search_button')));
    await tester.pumpAndSettle();

    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Історія пошуку порожня'), findsNothing);
  });

  // 3. Тести UsersRepository із MockClient (200 та 500)
  group('UsersRepository tests', () {
    test('успішна відповідь (200) повертає список користувачів', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final mockClient = MockClient((request) async {
        final body = jsonEncode([
          {
            'id': 1,
            'name': 'Leanne Graham',
            'email': 'Sincere@april.biz',
            'address': {
              'street': 'Kulas Light',
              'suite': 'Apt. 556',
              'city': 'Gwenborough',
              'zipcode': '92998-3874',
            },
          }
        ]);
        return http.Response(body, 200);
      });

      final repo = UsersRepository(client: mockClient, prefs: prefs);
      final result = await repo.fetchUsers();

      expect(result.isFromCache, isFalse);
      expect(result.users.length, 1);
      expect(result.users.first.name, 'Leanne Graham');
      expect(result.users.first.address.city, 'Gwenborough');
    });

    test('статус 500 кидає UsersFetchException', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final repo = UsersRepository(client: mockClient, prefs: prefs);

      expect(
        () => repo.fetchUsers(),
        throwsA(isA<UsersFetchException>()),
      );
    });
  });
}
