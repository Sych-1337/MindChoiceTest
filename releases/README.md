# Android APK для тестирования

| Файл | Сборка | Размер | Для каких устройств |
|------|--------|--------|---------------------|
| `mindchoices-1.0.0-debug.apk` | debug, armeabi-v7a | ~79 MB | Большинство Android-телефонов (ARM 32/64-bit) |

## Установка

1. Скачайте `mindchoices-1.0.0-debug.apk` на телефон.
2. Разрешите установку из неизвестных источников (Настройки → Безопасность).
3. Откройте файл и установите.

Либо с компьютера:

```bash
adb install mindchoices-1.0.0-debug.apk
```

## Что проверить

Welcome → Current Chapter → Shape Heroine → About You → Meet Heroine → Home.  
Recovery: Welcome → «I already have one» → 6-символьный код.

Для AI нужен интернет и `USE_MOCK_AI=false` в Firebase Remote Config.

## Пересборка

```bash
flutter build apk --debug --split-per-abi
cp build/app/outputs/flutter-apk/app-armeabi-v7a-debug.apk releases/mindchoices-1.0.0-debug.apk
```
