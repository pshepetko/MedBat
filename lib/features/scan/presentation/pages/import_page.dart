import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/core/services/external_files_service.dart';
import 'package:medbat/core/theme/app_text_style.dart';
import 'package:medbat/core/utils/logger.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/features/scan/domain/entity/document_bytes_input.dart';
import 'package:medbat/features/scan/domain/entity/processing_session.dart';
import 'package:medbat/features/scan/presentation/helpers/local_file_access.dart';
import 'package:medbat/features/scan/presentation/widgets/session_list.dart';
import 'package:medbat/gen/assets.gen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:medbat/core/widgets/custom_app_bar.dart';
import 'package:medbat/features/scan/presentation/bloc/scan_bloc.dart';
import 'package:medbat/features/scan/presentation/widgets/dialog_helper.dart';
import 'package:medbat/features/scan/presentation/widgets/fhir_file_import_dialog.dart';
import 'package:medbat/features/scan/presentation/widgets/import_actions.dart';
import 'package:medbat/features/scan/presentation/helpers/document_handler.dart';
import 'package:medbat/features/scan/presentation/helpers/scanner_support.dart';
import 'package:medbat/features/dashboard/presentation/helpers/page_view_navigation_controller.dart';
import 'package:medbat/core/utils/responsive.dart';

@RoutePage()
class ImportPage extends StatelessWidget {
  const ImportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ImportView();
  }
}

class ImportView extends StatefulWidget {
  const ImportView({super.key});

  @override
  State<ImportView> createState() => _ImportViewState();
}

class _ImportViewState extends State<ImportView> with DocumentHandler {
  late final PageViewNavigationController _navigationController;

  @override
  void initState() {
    super.initState();
    _navigationController = getIt<PageViewNavigationController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _processExternalFiles();
    });
  }

  void _processExternalFiles() {
    final externalFileService = getIt<ExternalFilesService>();

    if (externalFileService.hasPendingFiles) {
      final paths = externalFileService.consumeFilePaths();
      if (paths.isNotEmpty) {
        context.read<ScanBloc>().add(
          DocumentImported(filePaths: paths.toList()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: context.l10n.importLabel,
        automaticallyImplyLeading: false,
        extraTopPadding: context.isTablet ? 16 : 0,
      ),
      body: BlocConsumer<ScanBloc, ScanState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status case SessionCreated(:final session)) {
            if (session.origin == ProcessingOrigin.import) {
              navigateToFhirMapper(context, session);
            }
          }
        },
        builder: (context, state) {
          List<ProcessingSession> importSessions = state.sessions
              .where((element) => element.origin == ProcessingOrigin.import)
              .toList();

          return Padding(
            padding: EdgeInsets.only(
              left: context.screenHorizontalPadding,
              right: context.screenHorizontalPadding,
              top: context.isTablet ? 24.0 : 16.0,
              bottom: 16.0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                if (importSessions.isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.activeImportSessions,
                          style: AppTextStyle.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.onlyOneSessionAtTime,
                          style: AppTextStyle.bodySmall,
                        ),
                        const SizedBox(height: 24),
                        Expanded(child: SessionList(sessions: importSessions)),
                        const SizedBox(height: 16),
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).padding.bottom + 76,
                          ),
                          child: ImportActions(
                            onImportFile: () => _handleImportFile(context),
                            onImportDocument: () =>
                                _handleImportDocument(context),
                            onPickImage: () => _handlePickImage(context),
                            onScanDocument: () => _navigateToScanTab(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (importSessions.isEmpty)
                  if (context.isTablet)
                    Expanded(
                      child: Align(
                        alignment: const Alignment(0, -0.3),
                        child: SingleChildScrollView(
                          child: _buildEmptyState(context),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: _buildEmptyState(context),
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Assets.images.emptyScan.svg(),
          const SizedBox(height: 36),
          Text(
            context.l10n.noImportsYet,
            style: AppTextStyle.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.importOrScanDocuments,
            style: AppTextStyle.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: ImportActions(
              onImportFile: () => _handleImportFile(context),
              onImportDocument: () => _handleImportDocument(context),
              onPickImage: () => _handlePickImage(context),
              onScanDocument: () => _navigateToScanTab(context),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToScanTab(BuildContext context) {
    if (kIsWeb) {
      _captureWebCameraAndOpenScanTab(context);
      return;
    }

    _navigationController.navigateToPage(2);
    // Trigger auto-scan after navigation settles
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (context.mounted) {
          _triggerScan(context);
        }
      });
    });
  }

  Future<void> _captureWebCameraAndOpenScanTab(BuildContext context) async {
    final scanBloc = context.read<ScanBloc>();
    final document = await captureWebCameraBytes(context);
    if (document == null) return;

    await _navigationController.navigateToPage(2);
    scanBloc.add(
      DocumentBytesImported(
        documents: [document],
        origin: ProcessingOrigin.scan,
      ),
    );
  }

  Future<void> _triggerScan(BuildContext context) async {
    if (!isDocumentScannerSupported) {
      showScannerUnsupportedMessage(context);
      return;
    }

    final cameraStatus = await Permission.camera.request();

    if (cameraStatus.isGranted) {
      if (context.mounted) {
        context.read<ScanBloc>().add(const ScanButtonPressed());
      }
    } else if (cameraStatus.isPermanentlyDenied) {
      if (context.mounted) {
        DialogHelper.showPermissionDeniedDialog(context);
      }
    } else {
      if (context.mounted) {
        DialogHelper.showPermissionRequiredDialog(
          context,
          () => _triggerScan(context),
        );
      }
    }
  }

  Future<void> _handleImportFile(BuildContext context) async {
    await FhirFileImportDialog.show(context);
  }

  Future<void> _handleImportDocument(BuildContext context) async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        allowCompression: false,
        withData: kIsWeb,
        withReadStream: false,
        readSequential: kIsWeb,
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'jpg',
          'jpeg',
          'png',
          'gif',
          'bmp',
          'webp',
          'tiff',
        ],
      );

      if (result == null || result.files.isEmpty) return;

      if (kIsWeb) {
        final payload = <DocumentBytesInput>[];

        for (final file in result.files) {
          final bytes = file.bytes;
          if (bytes == null || bytes.isEmpty) continue;

          payload.add(
            DocumentBytesInput(
              name: file.name,
              mimeType: _mimeTypeForFileName(file.name),
              bytes: bytes,
            ),
          );
        }

        _handlePreparedWebPayload(payload);
        return;
      }

      final validPaths = await existingFilePaths(
        result.files
            .map((file) => file.path)
            .whereType<String>()
            .where((path) => path.isNotEmpty),
      );

      if (validPaths.isNotEmpty && context.mounted) {
        context.read<ScanBloc>().add(DocumentImported(filePaths: validPaths));
      }
    } catch (e, stackTrace) {
      logger.e('Failed to import documents', e, stackTrace);
      if (context.mounted) {
        _showMessage(context, context.l10n.failedToImportDocuments);
      }
    }
  }

  Future<void> _handlePickImage(BuildContext context) async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));

      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage(
        maxWidth: kIsWeb ? 2400 : null,
        maxHeight: kIsWeb ? 2400 : null,
        imageQuality: kIsWeb ? 85 : null,
      );

      if (images.isEmpty) return;

      if (kIsWeb) {
        final payload = <DocumentBytesInput>[];

        for (final image in images) {
          try {
            final bytes = await image.readAsBytes();
            if (bytes.isEmpty) continue;

            payload.add(
              DocumentBytesInput(
                name: image.name,
                mimeType: _resolveMimeType(image.mimeType, image.name),
                bytes: bytes,
              ),
            );
          } catch (e, stackTrace) {
            logger.w(
              'Failed to read selected image ${image.name}',
              e,
              stackTrace,
            );
          }
        }

        _handlePreparedWebPayload(payload);
        return;
      }

      final validPaths = await existingFilePaths(
        images.map((image) => image.path),
      );

      if (validPaths.isNotEmpty && context.mounted) {
        context.read<ScanBloc>().add(DocumentImported(filePaths: validPaths));
      }
    } catch (e, stackTrace) {
      logger.e('Failed to import images', e, stackTrace);
      if (context.mounted) {
        _showMessage(context, context.l10n.failedToImportImages);
      }
    }
  }

  void _handlePreparedWebPayload(List<DocumentBytesInput> payload) {
    if (!mounted) return;

    if (payload.isEmpty) {
      _showMessage(context, context.l10n.noReadableFilesSelected);
      return;
    }

    final summary = payload
        .map(
          (file) => '${file.name} (${file.mimeType}, ${file.bytes.length} B)',
        )
        .join(', ');
    logger.i('Dispatching web import payload: $summary');
    context.read<ScanBloc>().add(DocumentBytesImported(documents: payload));
  }

  String _mimeTypeForFileName(String fileName) {
    final normalized = fileName.toLowerCase();
    if (normalized.endsWith('.pdf')) return 'application/pdf';
    if (normalized.endsWith('.png')) return 'image/png';
    if (normalized.endsWith('.gif')) return 'image/gif';
    if (normalized.endsWith('.bmp')) return 'image/bmp';
    if (normalized.endsWith('.webp')) return 'image/webp';
    if (normalized.endsWith('.tif') || normalized.endsWith('.tiff')) {
      return 'image/tiff';
    }
    return 'image/jpeg';
  }

  String _resolveMimeType(String? reportedMimeType, String fileName) {
    final trimmed = reportedMimeType?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return _mimeTypeForFileName(fileName);
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
