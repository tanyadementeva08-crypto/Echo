# Автоматическая сборка APK

В проект добавлены `export_presets.cfg` и GitHub Actions workflow.

## Как получить APK
1. Создайте пустой репозиторий GitHub.
2. Загрузите в него всё содержимое проекта, включая скрытую папку `.github`.
3. Откройте вкладку Actions и запустите Build Android APK через Run workflow (или отправьте push в main/master).
4. Дождитесь завершения job.
5. Скачайте artifact `EchoBeyond-Android-APK` — внутри будет `EchoBeyond.apk`.

## Важно
APK в этой среде не был собран и не прошёл тестирование: здесь отсутствуют Godot и Android SDK.
Workflow использует контейнер Godot CI 4.3.0 с Android-инструментами. Если экспортёр сообщит о несовпадении версии export templates, обновите версию контейнера и шаблонов согласованно.
Перед публикацией в Google Play настройте release-подпись и замените package name `com.example.echobeyond` на уникальный идентификатор.
