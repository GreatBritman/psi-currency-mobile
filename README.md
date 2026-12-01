# Курс валют

Лабораторная работа №4 по PSI (семинары), Британ Д., гр. TI-235.

Android-приложение на Flutter: конвертер по официальному курсу Национального банка
Молдовы и сравнение курса пары за неделю и за месяц. Отчёт — [REPORT.md](REPORT.md).

## Запуск

Нужны Flutter 3.47+ и устройство или эмулятор Android.

```powershell
flutter pub get
flutter run
```

## Тесты

```powershell
flutter test
```

## Проверка без сети

1. Запустить приложение с сетью и дождаться загрузки.
2. Включить режим полёта: `adb shell cmd connectivity airplane-mode enable`.
3. Закрыть и снова открыть приложение: данные на месте, видна их дата.
4. Выключить режим полёта: `adb shell cmd connectivity airplane-mode disable`.
