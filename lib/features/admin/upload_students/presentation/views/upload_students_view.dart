import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/features/admin/upload_students/data/bulk_upload_service.dart';
import 'package:nexed/shared/widgets/p_button.dart';
import 'package:nexed/shared/widgets/p_text.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nexed/shared/widgets/custom_app_bar.dart';
import 'package:nexed/shared/widgets/toasters_util.dart';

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
    if (isError) {
      ToastersUtil.showFailed(msg: text, context: context);
    } else {
      ToastersUtil.showSuccess(msg: text, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Bulk upload users',
        isBackButton: true,
        backgroundColor: Constants.backgroundColor,
        hasElevation: false,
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
                child: PButton(
                  title: 'DOWNLOAD TEMPLATE',
                  onPressed: _downloadTemplate,
                  style: PStyle.secondary,
                  isFitWidth: true,
                  isLoading: _isDownloading,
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
                child: PButton(
                  title: 'UPLOAD AND REGISTER',
                  onPressed: _bytes == null ? null : _upload,
                  isDisabled: _bytes == null,
                  style: PStyle.primary,
                  isFitWidth: true,
                  isLoading: _isUploading,
                ),
              ),
              if (report != null) ...[
                const Gap(24),
                _Summary(report: report),
                if (report.problems.isNotEmpty) ...[
                  const Gap(12),
                  _RowList(
                    title: 'Not added. Fix these rows and upload them again',
                    color: Constants.errorColor,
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
                    color: Constants.successColor,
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
        PText(
          title: '$number. $title',
          customFontSize: 16,
          fontColor: Constants.textPrimaryColor,
          fontWeight: FontWeight.w600,
        ),
        if (subtitle != null) ...[
          const Gap(4),
          PText(
            title: subtitle!,
            customFontSize: 13,
            fontColor: Constants.textSecondaryColor,
            fontWeight: FontWeight.w400,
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
      child: PText(
        title: text,
        customFontSize: 14,
        fontColor: color,
        fontWeight: FontWeight.w400,
      ),
    );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        chip('${report.totalRows} rows', Constants.textSecondaryColor),
        chip('${report.added.length} registered', Constants.successColor),
        if (report.problems.isNotEmpty)
          chip('${report.problems.length} failed', Constants.errorColor),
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
          PText(
            title: title,
            customFontSize: 14,
            fontColor: color,
            fontWeight: FontWeight.w400,
          ),
          const Gap(6),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: const TextStyle(
                  fontSize: 13,
                  color: Constants.textPrimaryColor,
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
              color: hasFile ? Constants.successColor : Constants.borderColor,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                hasFile ? Icons.check_circle_outline : Icons.upload_file,
                size: 40,
                color: hasFile
                    ? Constants.successColor
                    : Constants.appPrimaryColor,
              ),
              const Gap(8),
              PText(
                title: hasFile ? fileName! : 'Tap to choose the .xlsx file',
                customFontSize: 16,
                fontColor: Constants.textPrimaryColor,
                fontWeight: FontWeight.w400,
              ),
              if (hasFile) ...[
                const Gap(4),
                PText(
                  title: 'Tap to change file',
                  customFontSize: 13,
                  fontColor: Constants.textSecondaryColor,
                  fontWeight: FontWeight.w400,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
