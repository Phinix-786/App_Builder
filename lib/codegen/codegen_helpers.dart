// ─────────────────────────────────────────────────────────────
//  Codegen helpers — shared utility functions used by
//  TextCodegen and ButtonCodegen.
// ─────────────────────────────────────────────────────────────
import 'dart:ui';

String codegenSnakeCase(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');

String codegenClassName(String s) =>
    s.trim().split(RegExp(r'[\s_\-]+')).map((w) {
      if (w.isEmpty) return '';
      return w[0].toUpperCase() + w.substring(1).toLowerCase();
    }).join('');

String codegenColorToHex(Color c) =>
    c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase();

String codegenTextAlignDart(TextAlign a) {
  switch (a) {
    case TextAlign.left:    return 'TextAlign.left';
    case TextAlign.center:  return 'TextAlign.center';
    case TextAlign.right:   return 'TextAlign.right';
    case TextAlign.justify: return 'TextAlign.justify';
    default:                return 'TextAlign.left';
  }
}

/// Converts a font family name like "Source Code Pro" or "Roboto Mono"
/// into the camelCase method name GoogleFonts expects: sourceCodePro, robotoMono.
String codegenFontMethodName(String family) {
  final words = family.trim().split(RegExp(r'[\s_-]+'));
  if (words.isEmpty) return 'inter';
  final first = words.first.toLowerCase();
  final rest = words.skip(1).map((w) =>
      w.isEmpty ? '' : w[0].toUpperCase() + w.substring(1).toLowerCase());
  return first + rest.join();
}

/// Escapes characters so the string is safe to embed inside a
/// generated Dart single-quoted string literal.
String codegenEscapeString(String s) =>
    s
        .replaceAll(r'\\', r'\\\\')
        .replaceAll("'", r"\'")
        .replaceAll(r'$', r'\$')
        .replaceAll('\r\n', r'\n')
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\n');