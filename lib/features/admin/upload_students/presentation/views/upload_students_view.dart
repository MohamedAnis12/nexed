import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/features/admin/upload_students/data/students_upload_service.dart';
import 'package:nexed/shared/widgets/custom_button.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class UploadStudentsView extends StatefulWidget {
  const UploadStudentsView({super.key});

  @override
  State<UploadStudentsView> createState() => _UploadStudentsViewState();
}

class _UploadStudentsViewState extends State<UploadStudentsView> {
  static const int _previewRows = 5;
  static const int _maxListed = 10;

  final _service = StudentsImportService();

  String? _fileName;
  ExcelImport? _import;
  bool _isUploading = false;
  int _done = 0;
  int _total = 0;
  List<ImportResult>? _results;

  /// Rows of the current file that still need to be sent: all valid rows
  /// before the first upload, then only the ones that failed. Rows already
  /// registered are never sent twice.
  List<ImportRow> _pending = const [];

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        // The excel package reads .xlsx only (not the old .xls format).
        allowedExtensions: const ['xlsx'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      if (!file.name.toLowerCase().endsWith('.xlsx')) {
        _showMessage(
          'Please choose an .xlsx file. Old .xls files must be saved as .xlsx first.',
          isError: true,
        );
        return;
      }
      final bytes = file.bytes;
      if (bytes == null) {
        _showMessage('Could not read the selected file.', isError: true);
        return;
      }

      final parsed = _service.parse(bytes);
      setState(() {
        _fileName = file.name;
        _import = parsed;
        _pending = parsed.valid;
        _results = null;
        _done = 0;
        _total = 0;
      });
    } on ApiException catch (e) {
      _showMessage(e.message, isError: true);
    } catch (_) {
      _showMessage('Could not open the file.', isError: true);
    }
  }

  Future<void> _upload() async {
    if (_isUploading || _pending.isEmpty) return;

    final rows = _pending;
    setState(() {
      _isUploading = true;
      _done = 0;
      _total = rows.length;
      _results = null;
    });

    final results = await _service.upload(
      rows,
      onProgress: (done, total) {
        if (mounted) setState(() => _done = done);
      },
    );
    if (!mounted) return;

    final failedRows = {
      for (final r in results.where((r) => !r.success)) r.rowNumber,
    };
    setState(() {
      _isUploading = false;
      _results = results;
      _pending = rows.where((r) => failedRows.contains(r.rowNumber)).toList();
    });
    final failed = failedRows.length;
    _showMessage(
      failed == 0
          ? 'All ${results.length} accounts were registered.'
          : '${results.length - failed} registered, $failed failed.',
      isError: failed > 0,
    );
  }

  void _showMessage(String text, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError
              ? AppColor.errorColor
              : AppColor.successColor,
          content: Text(text),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final data = _import;
    final results = _results;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: CustomText(text: 'Bulk upload students', fontSize: 20),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ColumnsHint(),
              const Gap(16),
              _DropZone(
                fileName: _fileName,
                onTap: _isUploading ? null : _pickFile,
              ),
              if (data != null) ...[
                const Gap(20),
                _Summary(
                  valid: data.valid.length,
                  invalid: data.invalid.length,
                ),
                if (data.invalid.isNotEmpty) ...[
                  const Gap(12),
                  _IssueList(
                    title: 'Rows with errors (will be skipped)',
                    color: AppColor.errorColor,
                    lines: [
                      for (final r in data.invalid.take(_maxListed))
                        'Row ${r.rowNumber}: ${r.error}',
                      if (data.invalid.length > _maxListed)
                        '+ ${data.invalid.length - _maxListed} more',
                    ],
                  ),
                ],
                if (data.valid.isNotEmpty) ...[
                  const Gap(12),
                  _PreviewTable(rows: data.valid.take(_previewRows).toList()),
                  if (data.valid.length > _previewRows) ...[
                    const Gap(6),
                    CustomText(
                      text: 'Showing first $_previewRows rows',
                      fontSize: 12,
                      color: AppColor.textMutedColor,
                    ),
                  ],
                  const Gap(20),
                  if (_isUploading) ...[
                    LinearProgressIndicator(
                      value: _total == 0 ? null : _done / _total,
                      color: AppColor.appPrimaryColor,
                      backgroundColor: AppColor.borderColor,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    const Gap(8),
                    CustomText(
                      text: 'Registering $_done / $_total ...',
                      fontSize: 14,
                      color: AppColor.textSecondaryColor,
                    ),
                    const Gap(12),
                  ],
                  if (_isUploading || _pending.isNotEmpty)
                    CustomButton(
                      text: results == null
                          ? 'REGISTER ${_pending.length} '
                                '${_pending.length == 1 ? 'ACCOUNT' : 'ACCOUNTS'}'
                          : 'RETRY ${_pending.length} FAILED',
                      isLoading: _isUploading,
                      onTap: _upload,
                    )
                  else
                    CustomText(
                      text: 'Done. Choose another file to register more.',
                      fontSize: 14,
                      color: AppColor.textSecondaryColor,
                    ),
                ],
              ],
              if (results != null) ...[
                const Gap(20),
                _Summary(
                  valid: results.where((r) => r.success).length,
                  invalid: results.where((r) => !r.success).length,
                  validLabel: 'registered',
                  invalidLabel: 'failed',
                ),
                if (results.any((r) => !r.success)) ...[
                  const Gap(12),
                  _IssueList(
                    title: 'Failed',
                    color: AppColor.errorColor,
                    lines: [
                      for (final r in results.where((r) => !r.success).take(20))
                        'Row ${r.rowNumber} (${r.name}): ${r.message}',
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ColumnsHint extends StatelessWidget {
  const _ColumnsHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffEFF6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: 'Each row becomes a new account (same as Sign Up).',
            fontSize: 14,
            color: AppColor.appPrimaryColor,
          ),
          const Gap(6),
          CustomText(
            text:
                'Excel .xlsx files only. First row = column names.\nRequired: ${StudentsImportService.requiredColumns.join(', ')}\nOptional: ${StudentsImportService.optionalColumns.join(', ')} (role defaults to student)',
            fontSize: 13,
            color: AppColor.textSecondaryColor,
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.valid,
    required this.invalid,
    this.validLabel = 'ready',
    this.invalidLabel = 'with errors',
  });

  final int valid;
  final int invalid;
  final String validLabel;
  final String invalidLabel;

  @override
  Widget build(BuildContext context) {
    Widget chip(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CustomText(text: text, fontSize: 14, color: color),
    );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        chip('$valid $validLabel', AppColor.successColor),
        if (invalid > 0) chip('$invalid $invalidLabel', AppColor.errorColor),
      ],
    );
  }
}

class _IssueList extends StatelessWidget {
  const _IssueList({
    required this.title,
    required this.color,
    required this.lines,
  });

  final String title;
  final Color color;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(text: title, fontSize: 14, color: color),
          const Gap(6),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColor.textPrimaryColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DropZone extends StatelessWidget {
  const _DropZone({required this.fileName, required this.onTap});

  final String? fileName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasFile = fileName != null;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasFile ? AppColor.successColor : AppColor.borderColor,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                hasFile ? Icons.check_circle_outline : Icons.upload_file,
                size: 44,
                color: hasFile
                    ? AppColor.successColor
                    : AppColor.appPrimaryColor,
              ),
              const Gap(10),
              CustomText(
                text: hasFile
                    ? fileName!
                    : 'Tap to choose an Excel (.xlsx) file',
                fontSize: 16,
              ),
              if (hasFile) ...[
                const Gap(4),
                CustomText(
                  text: 'Tap to change file',
                  fontSize: 13,
                  color: AppColor.textSecondaryColor,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewTable extends StatelessWidget {
  const _PreviewTable({required this.rows});

  final List<ImportRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStatePropertyAll(
            AppColor.appPrimaryColor.withValues(alpha: 0.08),
          ),
          columns: const [
            DataColumn(label: Text('Row')),
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Email')),
            DataColumn(label: Text('Phone')),
            DataColumn(label: Text('Role')),
          ],
          rows: [
            for (final r in rows)
              DataRow(
                cells: [
                  DataCell(Text('${r.rowNumber}')),
                  DataCell(Text(r.name)),
                  DataCell(Text(r.email)),
                  DataCell(Text(r.phone)),
                  DataCell(Text(r.request!.role.name)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
