FreeArc-обёртка для ODF (расширение .oxt)
=========================================

Что это:
  Пакет добавляет в меню "Сохранить как" варианты ODF-документов,
  упакованных FreeArc (расширения .odtarc, .odsarc, .odparc, .odgarc,
  .odfarc, .odcarc, .odbarc; шаблоны .ottarc, .otsarc, .otparc, .otgarc).

  Внутри контейнера .odfarc лежат обычные файлы ODF-пакета
  (content.xml, styles.xml, meta.xml, META-INF/manifest.xml и т.д.),
  но сжатые FreeArc напрямую — а не перепакованный zip.

Требования:
  OpenOffice 4.x с URE, Windows (Arc.exe — Windows-бинарник).

Установка:
  1. Установить пакет: Сервис → Управление расширениями → Добавить.
  2. При первом сохранении в .odtarc и т.п. фильтр ищет Arc.exe:
     - по переменной окружения FREARC_PATH; или
     - рядом с soffice.bin (program/Arc.exe); или
     - в ../FreeArc/bin/Arc.exe, ./FreeArc/bin/Arc.exe.
  3. Для удобства можно положить Arc.exe + facompress*.dll + arc.ini + arc.groups
     прямо рядом с soffice.bin.

Состав:
  freearc.dll      — UNO-компонент com.sun.star.comp.filter.FreeArcFilter
  Arc.exe          — консольный архиватор FreeArc 0.666
  facompress*.dll  — нужны для работы Arc.exe
  arc.ini / arc.groups — настройки FreeArc
  unarc.exe        — утилита распаковки
  TypeDetection-Types.xcu  — типы (.odtarc, .odsarc, ...)
  TypeDetection-Filter.xcu — фильтры (FreeArcFilter, *.ui)

Сборка:
  Требуется OOo SDK. Соберите freearc.dll из aoo/main/filter/source/freearc/,
  скопируйте dll и файлы FreeArc в корень oxt-freearc/, затем:
    zip -r freearc.oxt *   (внутри oxt-freearc/)
  или используйте unzip/7z.

Параметры сжатия по умолчанию:
  -mx -ld1600m -rr18 -r
  (-rr18 — recovery record 18%, а не -r18)

ЛИЦЕНЗИИ
========

1) Код плагина (FreeArcFilter.hxx/.cxx, genericfilter.cxx,
   freearc.component, *.xcu, build*.ps1, build-dll.bat):
   Copyright (c) 2026, KillLock. All rights reserved.
   Communism Code License 1.0 (пятипунктная).
   Полный текст — в LICENSE.txt.

2) Arc.exe, unarc.exe, facompress.dll, facompress_mt.dll, arc.ini, arc.groups:
   FreeArc 0.666 — сторонний архиватор, распространяется под собственной
   лицензией FreeArc (см. документацию FreeArc). Плагин лишь вызывает его
   как внешний процесс.

3) Сам Apache OpenOffice, с которым работает плагин, — под Apache License 2.0;
   плагин его код не включает и не изменяет.
