/// Model satu bagian slide/sub-bab yang dipakai saat mengedit chapter di Admin Panel.
/// Jika [heading] kosong, bagian ini dianggap sebagai slide Pengantar; jika terisi,
/// akan disimpan sebagai `Heading 2` diikuti konten [bodyDelta].
class EditableSlideSection {
  final String heading;
  final List<Map<String, dynamic>> bodyDelta;

  const EditableSlideSection({
    required this.heading,
    required this.bodyDelta,
  });

  bool get isIntro => heading.trim().isEmpty;
}

/// Mengonversi dokumen Quill Delta JSON menjadi daftar slide baca dan
/// sebaliknya (ekstrak & gabung sub-bab untuk editor admin).
class QuillSlideSplitter {
  QuillSlideSplitter._();

  static const int _longContentMinChars = 650;
  static const int _longContentMinLines = 6;
  static const int _targetSlideChars = 550;
  static const int _maxFallbackSlides = 8;
  static final RegExp _numberedSubheadingRe = RegExp(r'^\d+\.\d+\.?\s+[A-Za-z<]');

  /// Memecah konten Quill Delta dari database menjadi daftar slide untuk halaman baca.
  /// Urutan aturan pemecahan: `Heading 2` -> `Heading 1/3` (minimal 2 heading) ->
  /// pengelompokan paragraf jika teks panjang tanpa heading -> 1 slide utuh jika pendek.
  static List<List<Map<String, dynamic>>> split(
    List<dynamic> contentJson, {
    String? chapterTitle,
  }) {
    if (contentJson.isEmpty) {
      return [
        [
          {'insert': 'Konten belum tersedia.\n'}
        ]
      ];
    }

    try {
      final rawLines = _parseIntoLines(contentJson);
      if (rawLines.isEmpty) {
        return [
          [
            {'insert': 'Konten belum tersedia.\n'}
          ]
        ];
      }

      final lines = _stripLeadingRedundantLines(rawLines, chapterTitle);
      final effectiveLines = lines.isNotEmpty ? lines : rawLines;

      final h2Indices = _findHeadingSplitIndices(effectiveLines);
      if (h2Indices.isNotEmpty) {
        final groups = _splitAtIndices(effectiveLines, h2Indices);
        final slides = _groupsToDeltas(groups);
        if (slides.isNotEmpty) return slides;
      }

      final altHeadingIndices = <int>[];
      for (int i = 0; i < effectiveLines.length; i++) {
        final h = effectiveLines[i].headerLevel;
        if ((h == 1 || h == 3) && !effectiveLines[i].isBlank) {
          altHeadingIndices.add(i);
        }
      }
      if (altHeadingIndices.length >= 2) {
        final groups = _splitAtIndices(effectiveLines, altHeadingIndices);
        final slides = _groupsToDeltas(groups);
        if (slides.isNotEmpty) return slides;
      }

      final nonBlankLines = effectiveLines.where((l) => !l.isBlank).toList();
      final totalChars =
          nonBlankLines.fold<int>(0, (sum, l) => sum + l.plainText.length);
      if (nonBlankLines.length > _longContentMinLines &&
          totalChars > _longContentMinChars) {
        final groups = _groupLongPlainLines(effectiveLines);
        final slides = _groupsToDeltas(groups);
        if (slides.isNotEmpty) return slides;
      }

      final singleSlide = _linesToDelta(_trimBlankLines(effectiveLines));
      return [singleSlide];
    } catch (_) {
      return [_ensureValidDelta(contentJson)];
    }
  }

  /// Memecah Quill Delta chapter menjadi daftar [EditableSlideSection] berdasarkan
  /// `Heading 2`: konten sebelum H2 pertama menjadi Pengantar, dan setiap H2 beserta
  /// baris di bawahnya menjadi satu sub-bab terpisah di editor admin.
  static List<EditableSlideSection> extractEditableSections(
    List<dynamic> contentJson, {
    String? chapterTitle,
  }) {
    if (contentJson.isEmpty) {
      return const [
        EditableSlideSection(
          heading: '',
          bodyDelta: [
            {'insert': '\n'}
          ],
        ),
      ];
    }

    final rawLines = _parseIntoLines(contentJson);
    if (rawLines.isEmpty) {
      return const [
        EditableSlideSection(
          heading: '',
          bodyDelta: [
            {'insert': '\n'}
          ],
        ),
      ];
    }

    final lines = _stripLeadingRedundantLines(rawLines, chapterTitle);
    final effectiveLines = lines.isNotEmpty ? lines : rawLines;

    final h2Indices = _findHeadingSplitIndices(effectiveLines);

    if (h2Indices.isEmpty) {
      final cleaned = _trimBlankLines(effectiveLines);
      return [
        EditableSlideSection(
          heading: '',
          bodyDelta: cleaned.isEmpty
              ? const [
                  {'insert': '\n'}
                ]
              : _linesToDelta(cleaned),
        ),
      ];
    }

    final sections = <EditableSlideSection>[];

    if (h2Indices.first > 0) {
      final introLines = _trimBlankLines(effectiveLines.sublist(0, h2Indices.first));
      if (introLines.isNotEmpty) {
        sections.add(EditableSlideSection(
          heading: '',
          bodyDelta: _linesToDelta(introLines),
        ));
      }
    }

    for (int i = 0; i < h2Indices.length; i++) {
      final h2Idx = h2Indices[i];
      final nextIdx =
          (i + 1 < h2Indices.length) ? h2Indices[i + 1] : effectiveLines.length;
      final headingText = effectiveLines[h2Idx].plainText.trim();
      final bodyLines = _trimBlankLines(
        h2Idx + 1 < nextIdx ? effectiveLines.sublist(h2Idx + 1, nextIdx) : [],
      );
      sections.add(EditableSlideSection(
        heading: headingText,
        bodyDelta: bodyLines.isEmpty
            ? const [
                {'insert': '\n'}
              ]
            : _linesToDelta(bodyLines),
      ));
    }

    return sections.isNotEmpty
        ? sections
        : const [
            EditableSlideSection(
              heading: '',
              bodyDelta: [
                {'insert': '\n'}
              ],
            ),
          ];
  }

  /// Menggabungkan daftar [EditableSlideSection] dari form admin kembali menjadi
  /// satu Quill Delta JSON dengan menyisipkan setiap judul sub-bab sebagai `header: 2`
  /// sebelum isi paragraf/kode/gambarnya, lalu memastikan diakhiri `\n`.
  static List<Map<String, dynamic>> composeEditableSections(
    List<EditableSlideSection> sections,
  ) {
    final ops = <Map<String, dynamic>>[];

    for (final section in sections) {
      final trimmedHeading = section.heading.trim();
      final parsedBodyLines = _trimBlankLines(_parseIntoLines(section.bodyDelta));
      final hasBody = parsedBodyLines.isNotEmpty;

      if (trimmedHeading.isEmpty && !hasBody) {
        continue;
      }

      if (trimmedHeading.isNotEmpty) {
        ops.add({'insert': trimmedHeading});
        ops.add({
          'insert': '\n',
          'attributes': {'header': 2},
        });
      }

      if (hasBody) {
        ops.addAll(_linesToDelta(parsedBodyLines));
      }
    }

    if (ops.isEmpty) {
      return [
        {'insert': '\n'}
      ];
    }

    final lastInsert = ops.last['insert'];
    if (lastInsert is! String || !lastInsert.endsWith('\n')) {
      ops.add({'insert': '\n'});
    }
    return ops;
  }

  /// Memisahkan array op Quill Delta mentah menjadi baris-baris logis (`_QuillLine`)
  /// dengan memisahkan atribut inline (bold/italic/code) dari atribut blok pada `\n`
  /// serta menjaga embed gambar/video tetap utuh.
  static List<_QuillLine> _parseIntoLines(List<dynamic> contentJson) {
    final lines = <_QuillLine>[];
    var currentInlineOps = <Map<String, dynamic>>[];

    for (final rawOp in contentJson) {
      if (rawOp is! Map) continue;
      final insert = rawOp['insert'];
      final rawAttrs = rawOp['attributes'];
      final attrs = rawAttrs is Map
          ? Map<String, dynamic>.from(rawAttrs)
          : null;

      if (insert is String) {
        if (!insert.contains('\n')) {
          if (insert.isNotEmpty) {
            currentInlineOps.add(_makeOp(insert, attrs));
          }
        } else {
          final parts = insert.split('\n');
          for (int i = 0; i < parts.length; i++) {
            final segment = parts[i];
            if (segment.isNotEmpty) {
              final inlineAttrs = _extractInlineAttributes(attrs);
              currentInlineOps.add(_makeOp(segment, inlineAttrs));
            }
            if (i < parts.length - 1) {
              final blockAttrs = _extractBlockAttributes(attrs);
              lines.add(_QuillLine(
                inlineOps: List<Map<String, dynamic>>.from(currentInlineOps),
                blockAttributes: blockAttrs,
              ));
              currentInlineOps = <Map<String, dynamic>>[];
            }
          }
        }
      } else if (insert is Map) {
        currentInlineOps.add(_makeOp(Map<String, dynamic>.from(insert), attrs));
      }
    }

    if (currentInlineOps.isNotEmpty) {
      lines.add(_QuillLine(
        inlineOps: currentInlineOps,
        blockAttributes: null,
      ));
    }

    return lines;
  }

  /// Membuang baris `Heading 1` di awal konten jika sama dengan [chapterTitle]
  /// serta baris metadata `HICODE, Kelas ...` agar judul tidak tampil dobel di bawah header.
  static List<_QuillLine> _stripLeadingRedundantLines(
    List<_QuillLine> lines,
    String? chapterTitle,
  ) {
    var start = 0;

    while (start < lines.length && lines[start].isBlank) {
      start++;
    }

    final normalizedTitle = _normalize(chapterTitle ?? '');
    final chapterPrefixRe = RegExp(r'^chapter\s+\d+\s*[:—–-]', caseSensitive: false);
    final breadcrumbRe = RegExp(r'^hicode\s*,\s*kelas\s+', caseSensitive: false);

    for (int step = 0; step < 2 && start < lines.length; step++) {
      final line = lines[start];
      final text = line.plainText.trim();
      final isDuplicateHeader = line.headerLevel == 1 &&
          ((normalizedTitle.isNotEmpty &&
                  _normalize(text) == normalizedTitle) ||
              chapterPrefixRe.hasMatch(text));
      final isBreadcrumb = breadcrumbRe.hasMatch(text);

      if (isDuplicateHeader || isBreadcrumb) {
        start++;
        while (start < lines.length && lines[start].isBlank) {
          start++;
        }
      } else {
        break;
      }
    }

    if (start >= lines.length) {
      return lines;
    }
    return lines.sublist(start);
  }

  /// Menemukan indeks baris pemisah slide per sub-bab:
  /// 1. Semua baris `Heading 2` (+ baris sub-bab bernomor `X.Y ...` yang kebetulan
  ///    kehilangan atribut H2, misalnya pada materi Arduino Dasar `2.3`/`3.3`).
  /// 2. Jika tidak ada `Heading 2` sama sekali (misalnya materi V1 HTML/CSS/JS/C++),
  ///    mendeteksi sub-bab bernomor tebal seperti `2.1 ...` atau `2.1. ...` (minimal 2).
  static List<int> _findHeadingSplitIndices(List<_QuillLine> lines) {
    final h2Indices = <int>[];
    var hasNumberedH2 = false;
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.headerLevel == 2 && !line.isBlank) {
        h2Indices.add(i);
        if (line.isNumberedSubheading) {
          hasNumberedH2 = true;
        }
      }
    }

    if (h2Indices.isNotEmpty) {
      if (!hasNumberedH2) return h2Indices;
      final merged = <int>{...h2Indices};
      for (int i = 0; i < lines.length; i++) {
        if (lines[i].isNumberedSubheading) {
          merged.add(i);
        }
      }
      final sorted = merged.toList()..sort();
      return sorted;
    }

    final numberedBoldIndices = <int>[];
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.isNumberedSubheading && line.startsWithBold) {
        numberedBoldIndices.add(i);
      }
    }
    if (numberedBoldIndices.length >= 2) {
      return numberedBoldIndices;
    }

    return const [];
  }

  /// Memotong daftar baris menjadi beberapa kelompok berdasarkan daftar indeks pemisah [splitIndices].
  static List<List<_QuillLine>> _splitAtIndices(
    List<_QuillLine> lines,
    List<int> splitIndices,
  ) {
    final groups = <List<_QuillLine>>[];

    if (splitIndices.first > 0) {
      final intro = _trimBlankLines(lines.sublist(0, splitIndices.first));
      if (intro.isNotEmpty) {
        groups.add(intro);
      }
    }

    for (int i = 0; i < splitIndices.length; i++) {
      final from = splitIndices[i];
      final to = (i + 1 < splitIndices.length)
          ? splitIndices[i + 1]
          : lines.length;
      final section = _trimBlankLines(lines.sublist(from, to));
      if (section.isNotEmpty) {
        groups.add(section);
      }
    }

    return groups;
  }

  /// Mengelompokkan baris teks panjang tanpa heading menjadi beberapa slide dengan
  /// target panjang karakter seimbang, sambil menjaga blok kode dan daftar bullet
  /// yang berurutan tetap berada pada slide yang sama.
  static List<List<_QuillLine>> _groupLongPlainLines(List<_QuillLine> lines) {
    final trimmed = _trimBlankLines(lines);
    if (trimmed.isEmpty) return [];

    final chunks = <List<_QuillLine>>[];
    int i = 0;
    while (i < trimmed.length) {
      final cur = trimmed[i];
      if (cur.isCodeBlock) {
        final run = <_QuillLine>[cur];
        i++;
        while (i < trimmed.length && trimmed[i].isCodeBlock) {
          run.add(trimmed[i]);
          i++;
        }
        chunks.add(run);
      } else if (cur.isList) {
        final run = <_QuillLine>[cur];
        i++;
        while (i < trimmed.length && trimmed[i].isList) {
          run.add(trimmed[i]);
          i++;
        }
        chunks.add(run);
      } else {
        chunks.add([cur]);
        i++;
      }
    }

    final totalChars = trimmed.fold<int>(0, (s, l) => s + l.plainText.length);
    final desiredSlides =
        (totalChars / _targetSlideChars).ceil().clamp(2, _maxFallbackSlides);
    final charsPerSlide = (totalChars / desiredSlides).ceil();

    final groups = <List<_QuillLine>>[];
    var currentGroup = <_QuillLine>[];
    var currentChars = 0;

    for (final chunk in chunks) {
      final chunkChars = chunk.fold<int>(0, (s, l) => s + l.plainText.length);
      final shouldBreak = currentGroup.isNotEmpty &&
          groups.length < desiredSlides - 1 &&
          currentChars + chunkChars > charsPerSlide &&
          currentChars >= 220;

      if (shouldBreak) {
        final cleaned = _trimBlankLines(currentGroup);
        if (cleaned.isNotEmpty) groups.add(cleaned);
        currentGroup = <_QuillLine>[];
        currentChars = 0;
      }

      currentGroup.addAll(chunk);
      currentChars += chunkChars;
    }

    final lastCleaned = _trimBlankLines(currentGroup);
    if (lastCleaned.isNotEmpty) {
      groups.add(lastCleaned);
    }

    return groups;
  }

  static List<List<Map<String, dynamic>>> _groupsToDeltas(
    List<List<_QuillLine>> groups,
  ) {
    final slides = <List<Map<String, dynamic>>>[];
    for (final g in groups) {
      final cleaned = _trimBlankLines(g);
      if (cleaned.isEmpty) continue;
      slides.add(_linesToDelta(cleaned));
    }
    return slides;
  }

  static List<Map<String, dynamic>> _linesToDelta(List<_QuillLine> lines) {
    final ops = <Map<String, dynamic>>[];
    for (final line in lines) {
      for (final inlineOp in line.inlineOps) {
        ops.add(inlineOp);
      }
      if (line.blockAttributes != null && line.blockAttributes!.isNotEmpty) {
        ops.add({'insert': '\n', 'attributes': line.blockAttributes});
      } else {
        ops.add({'insert': '\n'});
      }
    }

    if (ops.isEmpty) {
      return [
        {'insert': 'Konten belum tersedia.\n'}
      ];
    }
    return ops;
  }

  static List<_QuillLine> _trimBlankLines(List<_QuillLine> lines) {
    int start = 0;
    int end = lines.length;
    while (start < end && lines[start].isBlank) {
      start++;
    }
    while (end > start && lines[end - 1].isBlank) {
      end--;
    }
    return lines.sublist(start, end);
  }

  static Map<String, dynamic> _makeOp(
    dynamic insert,
    Map<String, dynamic>? attrs,
  ) {
    if (attrs != null && attrs.isNotEmpty) {
      return {'insert': insert, 'attributes': attrs};
    }
    return {'insert': insert};
  }

  static const Set<String> _blockAttrKeys = {
    'header',
    'list',
    'code-block',
    'blockquote',
    'align',
    'indent',
    'direction',
  };

  static Map<String, dynamic>? _extractInlineAttributes(
    Map<String, dynamic>? attrs,
  ) {
    if (attrs == null || attrs.isEmpty) return null;
    final out = <String, dynamic>{};
    attrs.forEach((k, v) {
      if (!_blockAttrKeys.contains(k)) out[k] = v;
    });
    return out.isEmpty ? null : out;
  }

  static Map<String, dynamic>? _extractBlockAttributes(
    Map<String, dynamic>? attrs,
  ) {
    if (attrs == null || attrs.isEmpty) return null;
    final out = <String, dynamic>{};
    attrs.forEach((k, v) {
      if (_blockAttrKeys.contains(k)) out[k] = v;
    });
    return out.isEmpty ? null : out;
  }

  static String _normalize(String s) {
    return s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
  }

  static List<Map<String, dynamic>> _ensureValidDelta(List<dynamic> raw) {
    final out = raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (out.isEmpty) {
      return [
        {'insert': 'Konten belum tersedia.\n'}
      ];
    }
    final lastInsert = out.last['insert'];
    if (lastInsert is! String || !lastInsert.endsWith('\n')) {
      out.add({'insert': '\n'});
    }
    return out;
  }
}

class _QuillLine {
  final List<Map<String, dynamic>> inlineOps;
  final Map<String, dynamic>? blockAttributes;

  const _QuillLine({
    required this.inlineOps,
    required this.blockAttributes,
  });

  int? get headerLevel {
    final h = blockAttributes?['header'];
    return h is int ? h : null;
  }

  bool get isCodeBlock => blockAttributes?['code-block'] == true;

  bool get isList => blockAttributes?['list'] != null;

  bool get hasEmbed => inlineOps.any((op) => op['insert'] is Map);

  String get plainText {
    final buf = StringBuffer();
    for (final op in inlineOps) {
      final ins = op['insert'];
      if (ins is String) buf.write(ins);
    }
    return buf.toString();
  }

  bool get isBlank => !hasEmbed && plainText.trim().isEmpty;

  bool get startsWithBold {
    for (final op in inlineOps) {
      final ins = op['insert'];
      if (ins is! String) return false;
      if (ins.trim().isEmpty) continue;
      final attrs = op['attributes'];
      return attrs is Map && attrs['bold'] == true;
    }
    return false;
  }

  bool get isNumberedSubheading {
    if (isBlank || isCodeBlock || isList || hasEmbed) return false;
    final text = plainText.trim();
    if (text.length > 120) return false;
    return QuillSlideSplitter._numberedSubheadingRe.hasMatch(text);
  }
}
