import 'package:flutter_test/flutter_test.dart';
import 'package:nexed/features/admin/upload_students/data/bulk_upload_service.dart';

void main() {
  test('reads the server import report', () {
    // Shape from the API docs (BulkUserUploadReport).
    final report = BulkUploadReport.fromJson({
      'summary': {
        'sheetsProcessed': 1,
        'totalRows': 2,
        'successfullyAdded': 1,
        'failedRows': 1,
      },
      'successfullyAddedUsers': [
        {
          'sheet': 'users',
          'row': 3,
          'user': {
            'id': 1,
            'name': 'Alex Doe',
            'email': 'alex@example.com',
            'role': 'student',
          },
        },
      ],
      'problematicRows': [
        {
          'sheet': 'users',
          'row': 4,
          'user': {'name': 'Sam', 'email': 'sam@example.com'},
          'message': 'Phone number must be 11 digits and start with 01',
        },
      ],
    });

    expect(report.totalRows, 2);
    expect(report.added.single.name, 'Alex Doe');
    expect(report.added.single.row, 3);
    expect(report.problems.single.row, 4);
    expect(report.problems.single.message, contains('Phone number'));
  });
}
