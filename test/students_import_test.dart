import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexed/features/admin/upload_students/data/students_upload_service.dart';

Uint8List _sheet(List<List<CellValue?>> rows) {
  final excel = Excel.createExcel();
  final sheet = excel[excel.getDefaultSheet()!];
  for (final row in rows) {
    sheet.appendRow(row);
  }
  return Uint8List.fromList(excel.encode()!);
}

TextCellValue _t(String s) => TextCellValue(s);

void main() {
  final service = StudentsImportService();
  final header = [
    _t('name'),
    _t('email'),
    _t('password'),
    _t('national_id'),
    _t('phonenumber'),
    _t('birth_date'),
  ];

  test('reads real Excel date cells instead of failing the file', () {
    final result = service.parse(
      _sheet([
        header,
        [
          _t('Sara Ali'),
          _t('sara@uni.edu'),
          _t('password123'),
          _t('29801011234567'),
          IntCellValue(1012345678),
          const DateCellValue(year: 2004, month: 5, day: 21),
        ],
      ]),
    );

    expect(result.invalid, isEmpty);
    final request = result.valid.single.request!;
    expect(request.birthDay, 21);
    expect(request.birthMonth, 5);
    expect(request.birthYear, 2004);
    expect(request.phoneNumber, '01012345678');
  });

  test('accepts d/m/yyyy text dates and rejects impossible ones', () {
    final result = service.parse(
      _sheet([
        header,
        [
          _t('Omar Adel'),
          _t('omar@uni.edu'),
          _t('password123'),
          _t('29801011234568'),
          _t('01012345679'),
          _t('3/2/2003'),
        ],
        [
          _t('Mona Hany'),
          _t('mona@uni.edu'),
          _t('password123'),
          _t('29801011234569'),
          _t('01012345670'),
          _t('31/2/2003'),
        ],
      ]),
    );

    expect(result.valid.single.request!.birthMonth, 2);
    expect(result.invalid.single.error, contains('birth_date'));
  });

  test('flags rows that repeat an earlier email or national ID', () {
    List<CellValue?> row(String email, String nid) => [
      _t('Student Name'),
      _t(email),
      _t('password123'),
      _t(nid),
      _t('01012345678'),
      null,
    ];
    final result = service.parse(
      _sheet([
        header,
        row('a@uni.edu', '29801011234560'),
        row('A@uni.edu', '29801011234561'),
        row('b@uni.edu', '29801011234560'),
      ]),
    );

    expect(result.valid, hasLength(1));
    expect(result.invalid.map((r) => r.error), [
      'email: same as row 2',
      'national_id: same as row 2',
    ]);
  });
}
