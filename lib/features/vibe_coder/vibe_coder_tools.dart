// lib/features/vibe_coder/vibe_coder_tools.dart
// Stage 5 Offline Vibe-Coder Utilities (0 MB idle, pure Dart):
//   - AI Prompt Vault {{var}} extractor & compiler
//   - JSON Formatter / Minifier
//   - JWT Offline Header & Payload Decoder
//   - Live Regex Matcher
//   - Keyed Stream Cipher for local .env secrets vault

import 'dart:convert';
import 'dart:typed_data';

class JwtDecoded {
  const JwtDecoded({
    required this.headerJson,
    required this.payloadJson,
    this.expiresAt,
    this.isExpired = false,
  });

  final String headerJson;
  final String payloadJson;
  final DateTime? expiresAt;
  final bool isExpired;
}

class RegexMatchSpan {
  const RegexMatchSpan({
    required this.start,
    required this.end,
    required this.value,
  });

  final int start;
  final int end;
  final String value;
}

abstract final class VibeCoderTools {
  static final _varRegex = RegExp(r'\{\{\s*([a-zA-Z0-9_.\-]+)\s*\}\}');

  static List<String> extractPromptVars(String template) {
    final seen = <String>{};
    final out = <String>[];
    for (final m in _varRegex.allMatches(template)) {
      final name = m.group(1)!;
      if (seen.add(name)) out.add(name);
    }
    return out;
  }

  static String compilePrompt(String template, Map<String, String> values) {
    return template.replaceAllMapped(_varRegex, (m) {
      final key = m.group(1)!;
      final val = values[key];
      return (val != null && val.isNotEmpty) ? val : '{{$key}}';
    });
  }

  static String formatJson(String input) {
    final decoded = jsonDecode(input);
    return const JsonEncoder.withIndent('  ').convert(decoded);
  }

  static String minifyJson(String input) {
    final decoded = jsonDecode(input);
    return jsonEncode(decoded);
  }

  static JwtDecoded decodeJwt(String token) {
    final parts = token.trim().split('.');
    if (parts.length < 2) {
      throw const FormatException('Invalid JWT: expected at least 2 segments.');
    }
    String decodePart(String seg) {
      final normalized = base64Url.normalize(seg);
      final jsonStr = utf8.decode(base64Url.decode(normalized));
      final obj = jsonDecode(jsonStr);
      return const JsonEncoder.withIndent('  ').convert(obj);
    }

    final header = decodePart(parts[0]);
    final payload = decodePart(parts[1]);
    final payloadMap = jsonDecode(payload) as Map<String, dynamic>;
    final exp = payloadMap['exp'];
    DateTime? expiresAt;
    var expired = false;
    if (exp is num) {
      expiresAt = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
      expired = expiresAt.isBefore(DateTime.now());
    }
    return JwtDecoded(
      headerJson: header,
      payloadJson: payload,
      expiresAt: expiresAt,
      isExpired: expired,
    );
  }

  static List<RegexMatchSpan> runRegex(
    String pattern,
    String target, {
    bool caseSensitive = true,
    bool multiLine = false,
  }) {
    if (pattern.isEmpty) return const [];
    final rx = RegExp(
      pattern,
      caseSensitive: caseSensitive,
      multiLine: multiLine,
    );
    return [
      for (final m in rx.allMatches(target))
        RegexMatchSpan(start: m.start, end: m.end, value: m.group(0) ?? ''),
    ];
  }

  static String applyTextSnippets(
    String text,
    Map<String, String> triggerToExpansion,
  ) {
    var out = text;
    for (final entry in triggerToExpansion.entries) {
      if (entry.key.isNotEmpty) {
        out = out.replaceAll(entry.key, entry.value);
      }
    }
    return out;
  }

  /// Keyed stream cipher + integrity tag for storing .env secrets in SQLite.
  static String encryptSecret(String plainText, String passphrase) {
    final data = utf8.encode(plainText);
    final key = _deriveKeyBytes(passphrase);
    final out = Uint8List(data.length);
    var acc = 0x5A;
    for (var i = 0; i < data.length; i++) {
      final k = key[i % key.length] ^ ((i * 31 + acc) & 0xFF);
      out[i] = data[i] ^ k;
      acc = (acc + out[i] + k) & 0xFF;
    }
    final mac = _fnv1a(out, key);
    return '$mac:${base64Encode(out)}';
  }

  static String decryptSecret(String cipherPayload, String passphrase) {
    final sep = cipherPayload.indexOf(':');
    if (sep <= 0) throw const FormatException('Malformed cipher payload');
    final expectedMac = cipherPayload.substring(0, sep);
    final raw = base64Decode(cipherPayload.substring(sep + 1));
    final key = _deriveKeyBytes(passphrase);
    if (_fnv1a(raw, key) != expectedMac) {
      throw const FormatException('Invalid vault passphrase');
    }
    final out = Uint8List(raw.length);
    var acc = 0x5A;
    for (var i = 0; i < raw.length; i++) {
      final k = key[i % key.length] ^ ((i * 31 + acc) & 0xFF);
      out[i] = raw[i] ^ k;
      acc = (acc + raw[i] + k) & 0xFF;
    }
    return utf8.decode(out);
  }

  static Uint8List _deriveKeyBytes(String passphrase) {
    final seed = utf8.encode(passphrase.isEmpty ? 'mxcro-default' : passphrase);
    final key = Uint8List(32);
    var h = 0x811C9DC5;
    for (var i = 0; i < 32; i++) {
      h ^= seed[i % seed.length] + i;
      h = (h * 0x01000193) & 0xFFFFFFFF;
      key[i] = (h >> ((i % 4) * 8)) & 0xFF;
    }
    return key;
  }

  static String _fnv1a(Uint8List data, Uint8List key) {
    var h = 0x811C9DC5;
    for (final b in key) {
      h ^= b;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    for (final b in data) {
      h ^= b;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }
}
