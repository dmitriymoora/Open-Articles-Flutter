# Открытые статьи (Flutter)

Каталог научных статей открытого доступа. Приложение показывает список статей, поиск, карточку детали, связанные материалы, переключение темы и языка.

**Источник данных:** [DOAJ](https://doaj.org) API (`https://doaj.org/api`).  
**Курс:** «Кроссплатформенная разработка», группа ПИН-252т.  
**Ветка:** `feature/lab-6_storage` — хранилище и работа с платформой (ЛР6) поверх сетевой ЛР3.

## Запуск

```bash
flutter pub get
flutter run -d chrome --web-port 8080
flutter run -d windows
# Android с запущенным эмулятором
flutter devices
flutter run -d emulator-5554
```

Для Windows нужна Visual Studio с компонентом «Desktop development with C++».
Для Android подставьте идентификатор из `flutter devices`, если он отличается от примера.
Для браузера используйте один и тот же порт: локальные данные привязаны к адресу сайта.

После правки DTO:

```bash
dart run build_runner build
```

Проверка ARB:

```bash
dart run tool/check_arb.dart
```

## Сеть

Цепочка: `Dio` → `ArticleApi` → `NetworkArticleDataSource` → `ArticleRepository` → Cubit/Bloc → экран.

У DOAJ есть CORS, поэтому работает и в браузере.

## Хранилище и платформа

- Тема и язык читаются до первого кадра. Избранное хранит карточки целиком и доступно офлайн.
- Чтобы проверить офлайн, сначала дождитесь загрузки каталога и отметьте статью звездой. В Chrome DevTools заблокируйте запросы к `*doaj.org/*` и обновите страницу. Flutter продолжит получать файлы приложения от локального сервера, а данные каталога прочитает из кэша. На Android можно отключить сеть и перезапустить приложение.
- Если сохранённых данных нет, каталог показывает ошибку с кнопкой «Повторить». Ответы сервера с ошибкой показываются как ошибки.
- При ширине больше 840 логических пикселей список и деталь показаны рядом.
- Избранное экспортируется в `open-articles-favorites.json`. Браузер скачивает файл, на Windows и Android приложение показывает путь к записанному файлу.

## Структура

```
lib/
  app.dart, main.dart
  common/        navigation, theme, settings, network (Dio, LoadException), widgets
  features/article/
    data/          api/, dto/, data_sources/, mappers/, repository
    domain/        ArticleModel, ArticlePage, IArticleRepository
    presentation/  bloc/, view/, utils/
  l10n/
tool/check_arb.dart
```
