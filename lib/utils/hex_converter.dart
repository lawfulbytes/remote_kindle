class HexConverter {
  /// Converts a multiline hexdump (like the one from Kindle's /dev/input/eventX)
  /// into a printf command string that can be sent back via SSH.
  /// Example output: printf "\x00\x00..." > /dev/input/eventX
  static String convertToPrintfCommand(String hexdump, String eventTarget) {
    if (hexdump.trim().isEmpty) return '';

    final lines = hexdump.split('\n');
    final allBytes = <String>[];

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      // 1. Remove offset at the beginning (8 hex chars + space)
      final offsetRegex = RegExp(r'^[0-9a-fA-F]{8}\s+');
      var contentOnly = line.replaceAll(offsetRegex, '');

      // 2. Remove ASCII representation after '|'
      if (contentOnly.contains('|')) {
        contentOnly = contentOnly.split('|')[0];
      }

      // 3. Extract all 2-char hex bytes
      final hexRegex = RegExp(r'[0-9a-fA-F]{2}');
      final matches = hexRegex.allMatches(contentOnly);
      for (var match in matches) {
        allBytes.add(match.group(0)!);
      }
    }

    if (allBytes.isNotEmpty) {
      final formattedHex = allBytes.map((b) => '\\x${b.toLowerCase()}').join('');
      return 'printf "$formattedHex" > /dev/input/$eventTarget';
    }

    return '';
  }
}
