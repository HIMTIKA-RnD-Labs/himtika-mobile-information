import 'package:flutter_test/flutter_test.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/quill_slide_splitter.dart';

void main() {
  group('QuillSlideSplitter', () {
    test('splits V2 chapter into Pengantar + 6 sub-bab slides and strips duplicate header & breadcrumb', () {
      final delta = <dynamic>[
        {'insert': 'Chapter 0: Kenalan Dulu dengan Git'},
        {'insert': '\n', 'attributes': {'header': 1}},
        {'insert': 'HICODE, Kelas Web Dev, Materi Git dan GitHub'},
        {'insert': '\n'},
        {'insert': 'Pernah punya file bernama tugas_final?\n'},
        {'insert': '0.1 Konsep: Apa Itu Git?'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Git adalah alat pencatat riwayat kode.\n'},
        {'insert': '0.2 Perjalanan Belajar'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Kita mulai dari dasar.\n'},
        {'insert': '0.3 Persiapan'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Install Git.\n'},
        {'insert': '0.4 Contoh Ilustrasi'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'git init'},
        {'insert': '\n', 'attributes': {'code-block': true}},
        {'insert': '0.5 Jebakan Umum'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Lupa commit.\n'},
        {'insert': '0.6 Latihan Mandiri'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Pasang Git dan cek versinya.'},
        {'insert': '\n', 'attributes': {'list': 'ordered'}},
      ];

      final slides = QuillSlideSplitter.split(
        delta,
        chapterTitle: 'Chapter 0: Kenalan Dulu dengan Git',
      );

      expect(slides.length, 7);
      // Slide 0 = Pengantar (without duplicate Chapter 0 header or HICODE breadcrumb)
      final slide0Text = slides.first.map((op) => op['insert']).join();
      expect(slide0Text, contains('Pernah punya file bernama tugas_final?'));
      expect(slide0Text, isNot(contains('HICODE, Kelas Web Dev')));
      expect(slide0Text, isNot(contains('Chapter 0: Kenalan Dulu dengan Git')));

      // Slide 1 starts with 0.1 heading
      expect(slides[1].first['insert'], '0.1 Konsep: Apa Itu Git?');
      expect(slides[1][1]['attributes'], {'header': 2});

      // Last slide starts with 0.6 heading
      expect(slides.last.first['insert'], '0.6 Latihan Mandiri');

      // Every slide must end with a newline
      for (final s in slides) {
        expect(s.isNotEmpty, isTrue);
        expect((s.last['insert'] as String).endsWith('\n'), isTrue);
      }
    });

    test('keeps short Kata Pengantar as a single slide', () {
      final delta = <dynamic>[
        {'insert': 'Kata Pengantar'},
        {'insert': '\n', 'attributes': {'header': 1}},
        {'insert': 'Selamat datang di kelas Arduino Dasar.\n'},
        {'insert': 'Mari belajar bersama dari nol.\n'},
      ];

      final slides = QuillSlideSplitter.split(
        delta,
        chapterTitle: 'Kata Pengantar',
      );

      expect(slides.length, 1);
      final text = slides.first.map((op) => op['insert']).join();
      expect(text, contains('Selamat datang di kelas Arduino Dasar.'));
    });

    test('splits long V1 plain-text chapter without headings and preserves image embeds and code blocks', () {
      final longPara = 'HTML adalah bahasa markup standar untuk membangun struktur halaman web yang rapi dan semantik di browser modern. ' * 2;
      final delta = <dynamic>[
        {'insert': '$longPara\n'},
        {'insert': '$longPara\n'},
        {'insert': '$longPara\n'},
        {'insert': {'image': 'https://example.com/html-diagram.png'}},
        {'insert': '\n'},
        {'insert': '<h1>Halo Dunia</h1>'},
        {'insert': '\n', 'attributes': {'code-block': true}},
        {'insert': '<p>Paragraf contoh</p>'},
        {'insert': '\n', 'attributes': {'code-block': true}},
        {'insert': '$longPara\n'},
        {'insert': '$longPara\n'},
        {'insert': '$longPara\n'},
      ];

      final slides = QuillSlideSplitter.split(delta, chapterTitle: 'Pengantar HTML');

      expect(slides.length, greaterThanOrEqualTo(2));
      // Image embed must be preserved intact
      final hasImage = slides.any(
        (s) => s.any((op) => op['insert'] is Map && (op['insert'] as Map)['image'] == 'https://example.com/html-diagram.png'),
      );
      expect(hasImage, isTrue);

      // Both consecutive code-block lines must stay together on the same slide
      final slidesWithCode = slides.where(
        (s) => s.any((op) => op['attributes'] is Map && (op['attributes'] as Map)['code-block'] == true),
      );
      expect(slidesWithCode.length, 1);
    });

    test('handles empty input safely without throwing', () {
      final slides = QuillSlideSplitter.split([]);
      expect(slides.length, 1);
      expect((slides.first.last['insert'] as String).endsWith('\n'), isTrue);
    });

    test('round-trips extractEditableSections and composeEditableSections preserving headings, code, and images', () {
      final original = <dynamic>[
        {'insert': 'Chapter 0: Kenalan Dulu dengan Git'},
        {'insert': '\n', 'attributes': {'header': 1}},
        {'insert': 'HICODE, Kelas Web Dev, Materi Git dan GitHub'},
        {'insert': '\n'},
        {'insert': 'Paragraf pengantar.\n'},
        {'insert': '0.1 Konsep Dasar'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Penjelasan konsep.\n'},
        {'insert': {'image': 'https://example.com/diagram.png'}},
        {'insert': '\n'},
        {'insert': '0.2 Contoh Kode'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'git init'},
        {'insert': '\n', 'attributes': {'code-block': true}},
      ];

      final sections = QuillSlideSplitter.extractEditableSections(
        original,
        chapterTitle: 'Chapter 0: Kenalan Dulu dengan Git',
      );
      expect(sections.length, 3);
      expect(sections[0].isIntro, isTrue);
      expect(sections[1].heading, '0.1 Konsep Dasar');
      expect(sections[2].heading, '0.2 Contoh Kode');

      final composed = QuillSlideSplitter.composeEditableSections(sections);
      final readerSlides = QuillSlideSplitter.split(
        composed,
        chapterTitle: 'Chapter 0: Kenalan Dulu dengan Git',
      );
      expect(readerSlides.length, 3);
      // Image embed preserved on Slide 1
      expect(
        readerSlides[1].any((op) =>
            op['insert'] is Map &&
            (op['insert'] as Map)['image'] == 'https://example.com/diagram.png'),
        isTrue,
      );
      // Code block preserved on Slide 2
      expect(
        readerSlides[2].any((op) =>
            op['attributes'] is Map &&
            (op['attributes'] as Map)['code-block'] == true),
        isTrue,
      );
    });

    test('splits V1 chapters (HTML/CSS/JS/C++) by bold numbered subheadings like 2.1, 2.2, 2.1., 2.2.', () {
      final delta = <dynamic>[
        {'insert': 'Bab 2: Memformat Konten\r', 'attributes': {'bold': true}},
        {'insert': '\n', 'attributes': {'header': 3}},
        {'insert': '\nParagraf pembuka bab 2.\n\n'},
        {'insert': '2.1 Konsep: HTML Semantik\r', 'attributes': {'bold': true}},
        {'insert': '\n\nPenjelasan 2.1.\n\n'},
        {'insert': '2.2 Judul dan Paragraf\r', 'attributes': {'bold': true}},
        {'insert': '\n\nPenjelasan 2.2.\n\n'},
        {'insert': '2.3. Latihan Bab 2\r', 'attributes': {'bold': true}},
        {'insert': '\n\nInstruksi latihan.\n'},
      ];

      final slides = QuillSlideSplitter.split(delta, chapterTitle: 'Bab 2');
      expect(slides.length, 4); // Pengantar + 2.1 + 2.2 + 2.3.
      expect(slides[1].map((op) => op['insert']).join(), contains('2.1 Konsep: HTML Semantik'));
      expect(slides[1].map((op) => op['insert']).join(), isNot(contains('2.2 Judul dan Paragraf')));
      expect(slides[2].map((op) => op['insert']).join(), contains('2.2 Judul dan Paragraf'));
      expect(slides[3].map((op) => op['insert']).join(), contains('2.3. Latihan Bab 2'));
    });

    test('splits missed plain numbered subheading (e.g. Arduino 2.3) alongside H2 subheadings', () {
      final delta = <dynamic>[
        {'insert': 'Intro chapter.\n'},
        {'insert': '2.1 Konsep'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Isi 2.1.\n'},
        {'insert': '2.2 Struktur'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Isi 2.2.\n'},
        {'insert': '2.3 Persiapan Lingkungan Kerja'},
        {'insert': '\n'},
        {'insert': 'Isi 2.3.\n'},
        {'insert': '2.4 Contoh Kode'},
        {'insert': '\n', 'attributes': {'header': 2}},
        {'insert': 'Isi 2.4.\n'},
      ];

      final slides = QuillSlideSplitter.split(delta, chapterTitle: 'Chapter 2');
      expect(slides.length, 5); // Intro + 2.1 + 2.2 + 2.3 + 2.4
      expect(slides[3].map((op) => op['insert']).join(), contains('2.3 Persiapan Lingkungan Kerja'));
      expect(slides[2].map((op) => op['insert']).join(), isNot(contains('2.3 Persiapan Lingkungan Kerja')));
    });
  });
}
