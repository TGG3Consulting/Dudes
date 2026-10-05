// Вахтёр дизайна. Запуск из корня проекта:  dart run tool/design_gate.dart
// Красный выход (код 1) = работа не принята. Правила взяты из design/PROMPT_FOR_DEV.md.
import 'dart:io';

class Hit {
  final String file, rule, line, why;
  final int no;
  Hit(this.file, this.no, this.line, this.rule, this.why);
}

final hits = <Hit>[];
final warns = <Hit>[];

void main() {
  final lib = Directory('lib');
  if (!lib.existsSync()) {
    stderr.writeln('Запускай из корня flutter-проекта (рядом с lib/).');
    exit(2);
  }

  final files = lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  final screens = <File>[];

  for (final f in files) {
    final rel = f.path.replaceAll('\\', '/');
    final isTheme = rel.contains('lib/theme/');
    final isSplash = rel.endsWith('splash_screen.dart');
    final lines = f.readAsLinesSync();

    if (rel.contains('/ui/') && rel.endsWith('_screen.dart')) screens.add(f);

    for (var i = 0; i < lines.length; i++) {
      final l = lines[i];
      final t = l.trim();
      if (t.startsWith('//') || t.startsWith('///')) continue;
      void bad(String rule, String why) => hits.add(Hit(rel, i + 1, t, rule, why));
      void warn(String rule, String why) => warns.add(Hit(rel, i + 1, t, rule, why));

      // 1. Цвета только из токенов
      if (!isTheme && RegExp(r'Color\(0x').hasMatch(l)) {
        final splashOk = isSplash && l.contains('0xFF0A0A0A');
        if (!splashOk) bad('цвет мимо токенов', 'используй context.c.<токен>');
      }
      if (!isTheme && RegExp(r'Colors\.(?!transparent)').hasMatch(l)) {
        bad('палитра Material', 'Colors.* запрещены, бери context.c.<токен>');
      }

      // 2. Размеры шрифта только из AppText
      if (!isTheme && RegExp(r'fontSize\s*:').hasMatch(l)) {
        bad('размер шрифта руками', 'бери AppText.<стиль>');
      }
      if (!isTheme && RegExp(r'fontWeight\s*:\s*FontWeight').hasMatch(l) &&
          !l.contains('AppText')) {
        warn('начертание руками', 'обычно уже задано в AppText.<стиль>');
      }

      // 3. Вторая копия темы
      if (l.contains('core/theme')) {
        bad('вторая тема', 'источник токенов один: lib/theme/');
      }

      // 4. Material-дефолты
      for (final w in const [
        'FloatingActionButton',
        'ListTile(',
        'SnackBar(',
        'Divider(',
        'CircularProgressIndicator',
        'LinearProgressIndicator',
      ]) {
        if (l.contains(w)) bad('Material-дефолт $w', 'собери по макету');
      }
      if (RegExp(r'\bCard\(').hasMatch(l)) {
        bad('Material Card', 'карточка по макету: bgRaised + граница line + radiusLg');
      }
      if (RegExp(r'\bAppBar\(').hasMatch(l)) {
        bad('Material AppBar', 'шапка 56px по макету, с переключателем темы справа');
      }

      // 5. Отступы и радиусы из токенов
      if (!isTheme &&
          RegExp(r'EdgeInsets\.(all|symmetric|only|fromLTRB)\([^)]*\d').hasMatch(l) &&
          !l.contains('AppSpace')) {
        bad('отступ числом', 'бери AppSpace.space<N>');
      }
      if (!isTheme &&
          RegExp(r'BorderRadius\.circular\(\s*\d').hasMatch(l) &&
          !l.contains('AppRadius')) {
        bad('радиус числом', 'бери AppRadius.radius<N>');
      }

      // 6. Валюта
      if (l.contains('Դ')) {
        bad('знак драма', 'нужен ֏ (U+058F), а не армянская буква Դ');
      }

      // 7. Эмодзи
      if (RegExp('[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true).hasMatch(l)) {
        bad('эмодзи', 'в интерфейсе их нет: иконка из набора макета');
      }

      // 8. Заглушка вместо экрана
      if (rel.contains('lib/features/') && l.contains('PlaceholderScreen')) {
        bad('экран-заглушка', 'PlaceholderScreen вместо вёрстки по макету');
      }

      // 8b. Мок-данные в features
      if (rel.contains('lib/features/') &&
          RegExp(r'_mock[A-Z]').hasMatch(l)) {
        bad('мок-данные', 'замени на реальный провайдер');
      }

      // 8c. Имитация запроса вместо обращения к базе
      if (rel.contains('lib/features/') &&
          !isSplash &&
          l.contains('Future.delayed')) {
        bad('имитация запроса',
            'Future.delayed вместо записи в базу: действие ничего не меняет');
      }
      if (rel.contains('lib/features/') && RegExp(r'\bTODO\b').hasMatch(l)) {
        warn('TODO', 'незакрытый хвост в экране');
      }

      // 9. Тени у карточек
      if (!isTheme && l.contains('BoxShadow') && !rel.contains('sheet') &&
          !rel.contains('modal') && !rel.contains('banner')) {
        warn('тень', 'глубину даёт граница line; тень только у всплывающих слоёв');
      }
    }
  }

  // 10. Переключатель темы в каждом экране, кроме заставки
  for (final f in screens) {
    final rel = f.path.replaceAll('\\', '/');
    if (rel.endsWith('splash_screen.dart')) continue;
    final src = f.readAsStringSync();
    if (!src.contains('ThemeToggleButton')) {
      hits.add(Hit(rel, 0, '', 'нет переключателя темы',
          'ThemeToggleButton в шапку, крайним справа'));
    }
  }

  // 10b. Админский экран обязан ходить за данными
  for (final f in screens) {
    final rel = f.path.replaceAll('\\', '/');
    if (!rel.contains('lib/features/admin/')) continue;
    final src = f.readAsStringSync();
    final reads = src.contains('Provider') ||
        src.contains("rpc(") ||
        src.contains('Supabase.instance.client');
    if (!reads) {
      hits.add(Hit(rel, 0, '', 'экран без данных',
          'ни провайдера, ни rpc: экран показывает выдумку'));
    }
  }

  // 11. Тема подключена один раз и правильно
  final main = File('lib/main.dart');
  if (main.existsSync()) {
    final src = main.readAsStringSync();
    if (!src.contains('AppTheme.light') || !src.contains('AppTheme.dark')) {
      hits.add(Hit('lib/main.dart', 0, '', 'тема не подключена',
          'theme: AppTheme.light, darkTheme: AppTheme.dark'));
    }
  }

  void dump(String title, List<Hit> list) {
    if (list.isEmpty) return;
    stdout.writeln('\n$title (${list.length})');
    final byFile = <String, List<Hit>>{};
    for (final h in list) {
      byFile.putIfAbsent(h.file, () => []).add(h);
    }
    for (final e in byFile.entries) {
      stdout.writeln('\n  ${e.key}');
      for (final h in e.value.take(12)) {
        final where = h.no > 0 ? ':${h.no}' : '';
        stdout.writeln('    $where  ${h.rule} — ${h.why}');
        if (h.line.isNotEmpty) {
          stdout.writeln('        ${h.line.length > 92 ? '${h.line.substring(0, 92)}…' : h.line}');
        }
      }
      if (e.value.length > 12) stdout.writeln('    … и ещё ${e.value.length - 12}');
    }
  }

  dump('НАРУШЕНИЯ', hits);
  dump('ПРЕДУПРЕЖДЕНИЯ', warns);

  stdout.writeln('\n' + '─' * 60);
  if (hits.isEmpty) {
    stdout.writeln('ВАХТЁР: чисто. Нарушений ${hits.length}, предупреждений ${warns.length}.');
    exit(0);
  }
  stdout.writeln('ВАХТЁР: ${hits.length} нарушений. Экран не принят, правь и запускай снова.');
  exit(1);
}
