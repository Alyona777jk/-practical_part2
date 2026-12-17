# Частина 2. Практичні завдання (Flutter)

У цьому репозиторії реалізовано всі 4 практичні завдання.

## Структура проєкту

```text
lib/
├── main.dart                     # Головне меню для запуску екранів завдань 1 і 3
├── task1/
│   ├── search_history_service.dart  # Сервіс історії пошуку на SharedPreferences
│   └── search_screen.dart           # Екран із полем пошуку та списком історії
├── task2/
│   ├── note.dart                    # Модель Note (toJson / fromJson)
│   └── notes_repository.dart        # Збереження/завантаження нотаток у JSON-файлі
├── task3/
│   ├── user.dart                    # Моделі User та Address (fromJson / toJson)
│   ├── users_repository.dart        # Запити до API, таймаут 5с, кешування в SharedPreferences
│   └── users_screen.dart            # Екран списку користувачів (4 стани + офлайн-банер)
└── task4/
    └── cart.dart                    # Клас Cart для unit-тестування
test/
└── all_tests.dart                   # Unit-, widget- та mock-тести (8 тестів)
Опис завдань
Завдання 1 — Історія пошуку (lib/task1/)

SearchHistoryService на SharedPreferences: методи getAll(), add(), remove(), clear().

Обробка крайніх випадків: порожні рядки ігноруються, дублікати (без урахування регістру) піднімаються вгору, ліміт — 10 записів.

SearchScreen: поле введення, кнопка пошуку, список історії, видалення окремих елементів та очищення всієї історії.

Завдання 2 — Нотатки у файлі (lib/task2/)

Модель Note (id, title, body, updatedAt) з toJson() / fromJson().

NotesRepository: збереження у notes.json в директорії документів (path_provider).

Відсутній або порожній файл повертає []; пошкоджений JSON кидає NotesStorageException.

Завдання 3 — Мережа та офлайн-режим (lib/task3/)

Завантаження користувачів з https://jsonplaceholder.typicode.com/users.

Таймаут запиту 5 секунд і перевірка статус-коду (200).

Остання успішна відповідь кешується у SharedPreferences і показується в офлайн-режимі.

Стани на UsersScreen: завантаження, помилка з кнопкою «Повторити», порожній список, дані.

Завдання 4 — Тести (test/all_tests.dart)

5 unit-тестів для Cart (зокрема перевірка ArgumentError при qty <= 0).

1 widget-тест для SearchScreen.

2 тести для UsersRepository із MockClient (статус 200 та статус 500).

Запуск і перевірка
Bash
flutter pub get
flutter analyze
flutter test test/all_tests.dart
flutter run
