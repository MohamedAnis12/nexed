import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/features/admin/upload_students/data/bulk_upload_service.dart';
import 'package:nexed/shared/widgets/custom_button.dart';
import 'package:nexed/shared/widgets/custom_text.dart';
import 'package:url_launcher/url_launcher.dart';

class UploadStudentsView extends StatefulWidget {
  const UploadStudentsView({super.key, this.service});

  /// Injected in tests; defaults to the real server.
  final BulkUploadService? service;

  @override
  State<UploadStudentsView> createState() => _UploadStudentsViewState();
}

class _UploadStudentsViewState extends State<UploadStudentsView> {
  static const int _maxListed = 50;

  late final BulkUploadService _service = widget.service ?? BulkUploadService();

  String? _fileName;
  Uint8List? _bytes;
  bool _isDownloading = false;
  bool _isUploading = false;
  BulkUploadReport? _report;

  Future<void> _downloadTemplate() async {
    setState(() => _isDownloading = true);
    try {
      if (kIsWeb) {
        // The browser downloads it straight from the server.
        final opened = await launchUrl(BulkUploadService.templateUrl);
        if (!opened) {
          _showMessage('Could not open the template.', isError: true);
        }
        return;
      }
      final bytes = await _service.downloadTemplate();
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save the template',
        fileName: BulkUploadService.templateFileName,
        type: FileType.custom,
        allowedExtensions: const ['xlsx'],
        bytes: bytes,
      );
      if (path != null) _showMessage('Template saved.');
    } on ApiException catch (e) {
      _showMessage(e.message, isError: true);
    } catch (_) {
      _showMessage('Could not save the template.', isError: true);
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['xlsx'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      if (!file.name.toLowerCase().endsWith('.xlsx')) {
        _showMessage('Please choose the .xlsx template.', isError: true);
        return;
      }
      if (file.bytes == null) {
        _showMessage('Could not read the selected file.', isError: true);
        return;
      }
      setState(() {
        _fileName = file.name;
        _bytes = file.bytes;
        _report = null;
      });
    } catch (_) {
      _showMessage('Could not open the file.', isError: true);
    }
  }

  Future<void> _upload() async {
    final bytes = _bytes;
    final name = _fileName;
    if (bytes == null || name == null || _isUploading) return;

    setState(() => _isUploading = true);
    try {
      final report = await _service.upload(bytes, name);
      if (!mounted) return;
      setState(() {
        _report = report;
        // The server already created these accounts: require a new file
        // before uploading again, so nothing is submitted twice.
        _bytes = null;
      });
      final failed = report.problems.length;
      _showMessage(
        failed == 0
            ? 'All ${report.added.length} accounts were registered.'
            : '${report.added.length} registered, $failed failed.',
        isError: failed > 0,
      );
    } on ApiException catch (e) {
      _showMessage(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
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
    final report = _report;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: CustomText(text: 'Bulk upload users', fontSize: 20),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Step(
                number: 1,
                title: 'Download the template',
                subtitle:
                    'Fill in one row per user. Columns: name, email, password, '
                    'phonenumber, national_id, address, gender, birth date, '
                    'role. Keep the column names as they are.',
                child: CustomButton(
                  text: 'DOWNLOAD TEMPLATE',
                  outlined: true,
                  isLoading: _isDownloading,
                  onTap: _downloadTemplate,
                ),
              ),
              const Gap(20),
              _Step(
                number: 2,
                title: 'Choose the filled-in file',
                child: _DropZone(
                  fileName: _fileName,
                  onTap: _isUploading ? null : _pickFile,
                ),
              ),
              const Gap(20),
              _Step(
                number: 3,
                title: 'Upload',
                subtitle:
                    'The server checks every row, creates the valid accounts '
                    'and lists the rows it could not add.',
                child: CustomButton(
                  text: 'UPLOAD AND REGISTER',
                  isLoading: _isUploading,
                  onTap: _bytes == null ? null : _upload,
                ),
              ),
              if (report != null) ...[
                const Gap(24),
                _Summary(report: report),
                if (report.problems.isNotEmpty) ...[
                  const Gap(12),
                  _RowList(
                    title: 'Not added. Fix these rows and upload them again',
                    color: AppColor.errorColor,
                    lines: [
                      for (final r in report.problems.take(_maxListed))
                        'Row ${r.row}${r.name.isEmpty ? '' : ' (${r.name})'}: '
                            '${r.message ?? 'Invalid row'}',
                      if (report.problems.length > _maxListed)
                        '+ ${report.problems.length - _maxListed} more',
                    ],
                  ),
                ],
                if (report.added.isNotEmpty) ...[
                  const Gap(12),
                  _RowList(
                    title: 'Registered',
                    color: AppColor.successColor,
                    lines: [
                      for (final r in report.added.take(_maxListed))
                        'Row ${r.row}: ${r.name} · ${r.email}'
                            '${r.role == null ? '' : ' · ${r.role}'}',
                      if (report.added.length > _maxListed)
                        '+ ${report.added.length - _maxListed} more',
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

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final int number;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: '$number. $title',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        if (subtitle != null) ...[
          const Gap(4),
          CustomText(
            text: subtitle!,
            fontSize: 13,
            color: AppColor.textSecondaryColor,
          ),
        ],
        const Gap(10),
        child,
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.report});

  final BulkUploadReport report;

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
        chip('${report.totalRows} rows', AppColor.textSecondaryColor),
        chip('${report.added.length} registered', AppColor.successColor),
        if (report.problems.isNotEmpty)
          chip('${report.problems.length} failed', AppColor.errorColor),
      ],
    );
  }
}

class _RowList extends StatelessWidget {
  const _RowList({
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
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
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
                size: 40,
                color: hasFile
                    ? AppColor.successColor
                    : AppColor.appPrimaryColor,
              ),
              const Gap(8),
              CustomText(
                text: hasFile ? fileName! : 'Tap to choose the .xlsx file',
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
