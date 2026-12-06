import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:xml/xml.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/core/utils/url_helper.dart';
import 'package:cse_pathfinder/data/services/supabase_storage_service.dart';
import 'package:cse_pathfinder/providers/document_provider.dart';

/// Unified in-app viewer and downloader for documents, images, code/text,
/// Office files, and project archives accessible to both Teachers and Students.
class DocumentViewerScreen extends StatefulWidget {
  final String filePathOrUrl;
  final String? fileName;
  final String? title;
  final String? documentId;
  final Uint8List? initialBytes;

  const DocumentViewerScreen({
    super.key,
    required this.filePathOrUrl,
    this.fileName,
    this.title,
    this.documentId,
    this.initialBytes,
  });

  @override
  State<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends State<DocumentViewerScreen> {
  late final String _resolvedName;
  late final String _ext;
  late final String _kind;

  bool _isLoading = true;
  bool _isDownloading = false;
  String? _errorMessage;
  Uint8List? _bytes;
  String? _signedUrl;

  // Office preview state
  WebViewController? _webViewController;
  bool _webViewUnavailable = false;
  bool _showOfficeTextFallback = false;
  String? _officeExtractedText;

  // ZIP archive browser state
  Archive? _zipArchive;
  String _zipSearchQuery = '';

  // PDF error tracking
  String? _pdfLoadError;

  @override
  void initState() {
    super.initState();
    _resolvedName = SupabaseStorageService.displayFileName(
      (widget.fileName != null && widget.fileName!.trim().isNotEmpty)
          ? widget.fileName!
          : widget.filePathOrUrl,
    );
    final extFromName = SupabaseStorageService.extractExtension(_resolvedName);
    _ext = extFromName.isNotEmpty
        ? extFromName
        : SupabaseStorageService.extractExtension(widget.filePathOrUrl);
    _kind = SupabaseStorageService.classifyExtension(_ext);
    _loadDocument();
  }

  Future<void> _loadDocument() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _pdfLoadError = null;
    });

    try {
      Uint8List? bytes = widget.initialBytes;
      String? signedUrl;

      if (bytes == null && widget.filePathOrUrl.trim().isNotEmpty) {
        bytes = await SupabaseStorageService.downloadFileBytes(
          widget.filePathOrUrl,
        );
      }

      if (widget.filePathOrUrl.trim().isNotEmpty &&
          widget.initialBytes == null) {
        try {
          signedUrl = await SupabaseStorageService.getSignedUrl(
            widget.filePathOrUrl,
          );
        } catch (_) {}
      }

      Archive? decodedZip;
      String? officeText;
      if (bytes != null) {
        if (_kind == 'ZIP') {
          try {
            decodedZip = ZipDecoder().decodeBytes(bytes);
          } catch (_) {}
        } else if (_kind == 'OFFICE') {
          officeText = _extractOfficeText(bytes, _ext);
        }
      }

      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _signedUrl = signedUrl;
        _zipArchive = decodedZip;
        _officeExtractedText = officeText;
        _isLoading = false;
        if (bytes == null && (signedUrl == null || !signedUrl.startsWith('http'))) {
          _errorMessage = 'Unable to load file content.';
        }
      });

      if (_kind == 'OFFICE') {
        _initOfficeWebViewIfPossible(signedUrl);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _initOfficeWebViewIfPossible(String? url) {
    if (url == null ||
        (!url.startsWith('http://') && !url.startsWith('https://'))) {
      setState(() {
        _webViewUnavailable = true;
        _showOfficeTextFallback = true;
      });
      return;
    }
    try {
      final viewerUrl =
          'https://docs.google.com/gview?embedded=true&url=${Uri.encodeComponent(url)}';
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onWebResourceError: (_) {
              if (mounted) {
                setState(() => _showOfficeTextFallback = true);
              }
            },
          ),
        )
        ..loadRequest(Uri.parse(viewerUrl));
      if (mounted) {
        setState(() {
          _webViewController = controller;
          _webViewUnavailable = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _webViewController = null;
          _webViewUnavailable = true;
          _showOfficeTextFallback = true;
        });
      }
    }
  }

  String? _extractOfficeText(Uint8List bytes, String ext) {
    if (ext == 'doc' || ext == 'ppt' || ext == 'xls') {
      return null;
    }
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      if (ext == 'docx') {
        return _extractDocxText(archive);
      }
      if (ext == 'pptx') {
        return _extractPptxText(archive);
      }
      if (ext == 'xlsx') {
        return _extractXlsxText(archive);
      }
    } catch (_) {}
    return null;
  }

  String? _extractDocxText(Archive archive) {
    final docFile = archive.findFile('word/document.xml');
    if (docFile == null) return null;
    final xmlStr = utf8.decode(docFile.content as List<int>, allowMalformed: true);
    final document = XmlDocument.parse(xmlStr);
    final buffer = StringBuffer();
    for (final p in document.findAllElements('w:p')) {
      final textRuns = p
          .findAllElements('w:t')
          .map((t) => t.innerText)
          .where((s) => s.isNotEmpty)
          .join();
      if (textRuns.isNotEmpty) {
        buffer.writeln(textRuns);
        buffer.writeln();
      }
    }
    final result = buffer.toString().trim();
    return result.isEmpty ? null : result;
  }

  String? _extractPptxText(Archive archive) {
    final slides = archive.files
        .where((f) =>
            f.isFile &&
            f.name.startsWith('ppt/slides/slide') &&
            f.name.endsWith('.xml'))
        .toList();
    slides.sort((a, b) => a.name.compareTo(b.name));
    if (slides.isEmpty) return null;

    final buffer = StringBuffer();
    for (var i = 0; i < slides.length; i++) {
      final xmlStr =
          utf8.decode(slides[i].content as List<int>, allowMalformed: true);
      final document = XmlDocument.parse(xmlStr);
      final texts = document
          .findAllElements('a:t')
          .map((e) => e.innerText.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (texts.isNotEmpty) {
        buffer.writeln('--- Slide ${i + 1} ---');
        buffer.writeln(texts.join('\n'));
        buffer.writeln();
      }
    }
    final result = buffer.toString().trim();
    return result.isEmpty ? null : result;
  }

  String? _extractXlsxText(Archive archive) {
    final sharedStrings = <String>[];
    final ssFile = archive.findFile('xl/sharedStrings.xml');
    if (ssFile != null) {
      final xmlStr =
          utf8.decode(ssFile.content as List<int>, allowMalformed: true);
      final doc = XmlDocument.parse(xmlStr);
      for (final si in doc.findAllElements('si')) {
        final joined = si.findAllElements('t').map((t) => t.innerText).join();
        sharedStrings.add(joined);
      }
    }

    final sheets = archive.files
        .where((f) =>
            f.isFile &&
            f.name.startsWith('xl/worksheets/sheet') &&
            f.name.endsWith('.xml'))
        .toList();
    sheets.sort((a, b) => a.name.compareTo(b.name));
    if (sheets.isEmpty) return null;

    final buffer = StringBuffer();
    for (var i = 0; i < sheets.length; i++) {
      final xmlStr =
          utf8.decode(sheets[i].content as List<int>, allowMalformed: true);
      final doc = XmlDocument.parse(xmlStr);
      buffer.writeln('=== Sheet ${i + 1} ===');
      for (final row in doc.findAllElements('row')) {
        final cells = <String>[];
        for (final c in row.findAllElements('c')) {
          final type = c.getAttribute('t');
          if (type == 's') {
            final v = c.findElements('v').firstOrNull?.innerText;
            final idx = int.tryParse(v ?? '');
            if (idx != null && idx >= 0 && idx < sharedStrings.length) {
              cells.add(sharedStrings[idx]);
            }
          } else if (type == 'inlineStr') {
            final t = c.findAllElements('t').map((e) => e.innerText).join();
            cells.add(t);
          } else {
            final v = c.findElements('v').firstOrNull?.innerText ?? '';
            if (v.isNotEmpty) cells.add(v);
          }
        }
        if (cells.isNotEmpty) {
          buffer.writeln(cells.join(' | '));
        }
      }
      buffer.writeln();
    }
    final result = buffer.toString().trim();
    return result.isEmpty ? null : result;
  }

  Future<void> _downloadFile() async {
    if (_isDownloading) return;
    final isBangla = context.isBangla;
    setState(() => _isDownloading = true);

    try {
      final savedFile = await SupabaseStorageService.downloadToDevice(
        pathOrUrl: widget.filePathOrUrl,
        fileName: _resolvedName,
        preloadedBytes: _bytes,
      );

      if (savedFile != null && widget.documentId != null && mounted) {
        try {
          await context
              .read<DocumentProvider>()
              .recordDownload(widget.documentId!);
        } catch (_) {}
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            savedFile != null
                ? (isBangla
                    ? 'সংরক্ষিত হয়েছে: ${savedFile.path}'
                    : 'Saved to: ${savedFile.path}')
                : (isBangla
                    ? 'ডাউনলোড ব্যর্থ হয়েছে।'
                    : 'Could not download file.'),
          ),
          backgroundColor:
              savedFile != null ? AppColors.accentEmerald : Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  Future<void> _openExternally() async {
    final target = _signedUrl ?? widget.filePathOrUrl;
    if (target.trim().isEmpty) return;
    await UrlHelper.launchURL(context, target);
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final appBarTitle = (widget.title != null && widget.title!.trim().isNotEmpty)
        ? widget.title!
        : _resolvedName;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appBarTitle,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            Text(
              '$_ext • $_kind'.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          if (_isDownloading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.download_rounded),
              tooltip: isBangla ? 'ডাউনলোড' : 'Download',
              onPressed: _downloadFile,
            ),
          IconButton(
            icon: const Icon(Icons.open_in_new_rounded),
            tooltip: isBangla ? 'বাইরে খুলুন' : 'Open Externally',
            onPressed: _openExternally,
          ),
        ],
      ),
      body: _buildBody(context, isBangla),
    );
  }

  Widget _buildBody(BuildContext context, bool isBangla) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text(
              isBangla ? 'ডকুমেন্ট লোড হচ্ছে...' : 'Loading document...',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null && _bytes == null) {
      return _buildFallbackCard(
        context,
        isBangla,
        icon: Icons.error_outline_rounded,
        heading: isBangla ? 'ফাইল লোড করা যায়নি' : 'Could Not Load Preview',
        subtitle: _errorMessage!,
      );
    }

    switch (_kind) {
      case 'PDF':
        return _buildPdfView(context, isBangla);
      case 'IMAGE':
        return _buildImageView(context, isBangla);
      case 'TEXT':
        return _buildTextView(context, isBangla);
      case 'OFFICE':
        return _buildOfficeView(context, isBangla);
      case 'ZIP':
        return _buildZipView(context, isBangla);
      default:
        return _buildProjectArchiveCard(context, isBangla);
    }
  }

  Widget _buildPdfView(BuildContext context, bool isBangla) {
    if (_bytes == null || _pdfLoadError != null) {
      return _buildFallbackCard(
        context,
        isBangla,
        icon: Icons.picture_as_pdf_rounded,
        heading: isBangla
            ? 'PDF প্রিভিউ প্রস্তুত নয়'
            : 'PDF Preview Unavailable',
        subtitle: _pdfLoadError ??
            (isBangla
                ? 'ফাইলটি ডাউনলোড করে বা বাইরের অ্যাপে খুলুন।'
                : 'Download the PDF to your device or open it externally.'),
      );
    }
    return SfPdfViewer.memory(
      _bytes!,
      onDocumentLoadFailed: (details) {
        if (mounted) {
          setState(() => _pdfLoadError = details.description);
        }
      },
    );
  }

  Widget _buildImageView(BuildContext context, bool isBangla) {
    if (_bytes == null) {
      return _buildFallbackCard(
        context,
        isBangla,
        icon: Icons.image_not_supported_outlined,
        heading: isBangla ? 'ছবি পাওয়া যায়নি' : 'Image Unavailable',
        subtitle: isBangla
            ? 'ছবিটি ডাউনলোড করে দেখুন।'
            : 'Download the image to view it.',
      );
    }
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: InteractiveViewer(
        minScale: 0.5,
        maxScale: 5.0,
        child: Image.memory(
          _bytes!,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _buildFallbackCard(
            context,
            isBangla,
            icon: Icons.broken_image_outlined,
            heading: isBangla ? 'ছবি পড়া যায়নি' : 'Invalid Image Data',
            subtitle: _resolvedName,
          ),
        ),
      ),
    );
  }

  Widget _buildTextView(BuildContext context, bool isBangla) {
    if (_bytes == null) {
      return _buildFallbackCard(
        context,
        isBangla,
        icon: Icons.description_outlined,
        heading: isBangla ? 'টেক্সট লোড হয়নি' : 'Text Unavailable',
        subtitle: _resolvedName,
      );
    }
    final text = utf8.decode(_bytes!, allowMalformed: true);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          color: Theme.of(context).cardColor,
          child: Row(
            children: [
              const Icon(Icons.code_rounded, size: 18, color: AppColors.accentCyan),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$_resolvedName (${_formatBytes(_bytes!.length)})',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isBangla ? 'কপি করা হয়েছে' : 'Copied to clipboard'),
                    ),
                  );
                },
                icon: const Icon(Icons.copy, size: 16),
                label: Text(isBangla ? 'কপি' : 'Copy'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: SelectableText(
              text,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOfficeView(BuildContext context, bool isBangla) {
    final hasWebView = _webViewController != null && !_webViewUnavailable;
    final hasExtractedText =
        _officeExtractedText != null && _officeExtractedText!.isNotEmpty;

    return Column(
      children: [
        if (hasWebView && hasExtractedText)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Theme.of(context).cardColor,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _showOfficeTextFallback
                        ? (isBangla ? 'অফলাইন টেক্সট মোড' : 'Offline Text Reader')
                        : (isBangla ? 'অনলাইন ডক ভিউয়ার' : 'Interactive Doc Viewer'),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _showOfficeTextFallback = !_showOfficeTextFallback;
                    });
                  },
                  child: Text(
                    _showOfficeTextFallback
                        ? (isBangla ? 'ফুল ভিউ' : 'Full View')
                        : (isBangla ? 'টেক্সট ভিউ' : 'Text View'),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: (!_showOfficeTextFallback && hasWebView)
              ? WebViewWidget(controller: _webViewController!)
              : hasExtractedText
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(
                        _officeExtractedText!,
                        style: const TextStyle(fontSize: 14, height: 1.6),
                      ),
                    )
                  : _buildFallbackCard(
                      context,
                      isBangla,
                      icon: Icons.description_outlined,
                      heading: isBangla
                          ? 'ডকুমেন্ট প্রিভিউ পাওয়া যায়নি'
                          : 'Document Preview Ready to Download',
                      subtitle: isBangla
                          ? 'এই $_ext ফাইলটি ডাউনলোড করে বা বাইরের অ্যাপে খুলুন।'
                          : 'Download this $_ext document or open it externally to view full formatting.',
                    ),
        ),
      ],
    );
  }

  Widget _buildZipView(BuildContext context, bool isBangla) {
    final archive = _zipArchive;
    if (archive == null) {
      return _buildProjectArchiveCard(context, isBangla);
    }

    final files = archive.files.where((f) => f.isFile).toList();
    final filtered = _zipSearchQuery.isEmpty
        ? files
        : files
            .where((f) =>
                f.name.toLowerCase().contains(_zipSearchQuery.toLowerCase()))
            .toList();
    final totalUncompressed =
        files.fold<int>(0, (sum, f) => sum + f.size);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.folder_zip_rounded,
                          color: AppColors.accentAmber, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _resolvedName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            Text(
                              '${files.length} ${isBangla ? 'টি ফাইল' : 'files'} • ${_formatBytes(totalUncompressed)}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isDownloading ? null : _downloadFile,
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: Text(
                        isBangla ? 'প্রজেক্ট ডাউনলোড করুন' : 'Download Project',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: TextField(
            onChanged: (v) => setState(() => _zipSearchQuery = v),
            decoration: InputDecoration(
              hintText: isBangla
                  ? 'আর্কাইভের ভেতরে খুঁজুন...'
                  : 'Search files inside project...',
              prefixIcon: const Icon(Icons.search, size: 18),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    isBangla ? 'কোনো ফাইল মেলেনি' : 'No matching files found',
                    style: const TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, idx) {
                    final entry = filtered[idx];
                    final entryKind =
                        SupabaseStorageService.classifyExtension(entry.name);
                    final canPreview =
                        SupabaseStorageService.isViewableInApp(entry.name) &&
                            entryKind != 'ZIP' &&
                            entryKind != 'ARCHIVE';
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        canPreview
                            ? Icons.insert_drive_file_rounded
                            : Icons.archive_outlined,
                        color: canPreview ? AppColors.primaryLight : Colors.grey,
                        size: 20,
                      ),
                      title: Text(
                        entry.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: Text(
                        _formatBytes(entry.size),
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      trailing: canPreview
                          ? const Icon(Icons.visibility_outlined, size: 18)
                          : null,
                      onTap: canPreview
                          ? () {
                              final entryBytes = Uint8List.fromList(
                                  entry.content as List<int>);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DocumentViewerScreen(
                                    filePathOrUrl: entry.name,
                                    fileName: entry.name.split('/').last,
                                    title: entry.name.split('/').last,
                                    initialBytes: entryBytes,
                                  ),
                                ),
                              );
                            }
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildProjectArchiveCard(BuildContext context, bool isBangla) {
    return _buildFallbackCard(
      context,
      isBangla,
      icon: Icons.folder_zip_rounded,
      heading: isBangla ? 'প্রজেক্ট আর্কাইভ ফাইল' : 'Project Archive Ready',
      subtitle: isBangla
          ? '"$_resolvedName" ফাইলটি ডিভাইসে ডাউনলোড করুন।'
          : 'Download "$_resolvedName" directly to inspect or extract the project.',
    );
  }

  Widget _buildFallbackCard(
    BuildContext context,
    bool isBangla, {
    required IconData icon,
    required String heading,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 52, color: AppColors.primaryLight),
                const SizedBox(height: 12),
                Text(
                  heading,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isDownloading ? null : _downloadFile,
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: Text(
                        isBangla ? 'ডাউনলোড করুন' : 'Download File',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _openExternally,
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: Text(
                        isBangla ? 'বাইরে খুলুন' : 'Open Externally',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
