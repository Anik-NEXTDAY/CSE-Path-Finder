import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/data/services/supabase_storage_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';

/// Displays a user's circular profile picture (from Supabase Storage, URL,
/// or local file) with an initial-letter fallback and optional camera edit badge.
class UserAvatar extends StatefulWidget {
  final String? avatarUrl;
  final String? roleId;
  final String? userId;
  final String displayName;
  final double radius;
  final Color accentColor;
  final bool showEditBadge;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.avatarUrl,
    this.roleId,
    this.userId,
    required this.displayName,
    this.radius = 22,
    this.accentColor = AppColors.primaryLight,
    this.showEditBadge = false,
    this.onTap,
  });

  static final Map<String, Uint8List> _bytesCache = {};

  /// Evicts cached bytes for [pathOrUrl] (e.g. when user updates/removes photo).
  static void clearCacheFor(String? pathOrUrl) {
    if (pathOrUrl != null && pathOrUrl.isNotEmpty) {
      _bytesCache.remove(pathOrUrl);
    }
  }

  /// Stores pre-loaded bytes directly into the avatar cache for instant display.
  static void primeCache(String pathOrUrl, Uint8List bytes) {
    if (pathOrUrl.isNotEmpty && bytes.isNotEmpty) {
      _bytesCache[pathOrUrl] = bytes;
    }
  }

  @override
  State<UserAvatar> createState() => _UserAvatarState();
}

class _UserAvatarState extends State<UserAvatar> {
  Uint8List? _remoteBytes;
  String? _loadedPath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveAndLoad();
  }

  @override
  void didUpdateWidget(covariant UserAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.avatarUrl != widget.avatarUrl ||
        oldWidget.roleId != widget.roleId ||
        oldWidget.userId != widget.userId) {
      _resolveAndLoad();
    }
  }

  String? _effectiveAvatarPath() {
    if (widget.avatarUrl != null && widget.avatarUrl!.trim().isNotEmpty) {
      return widget.avatarUrl!.trim();
    }
    try {
      final accountProvider = context.read<AccountProvider>();
      return accountProvider.findAvatarFor(
        roleId: widget.roleId,
        userId: widget.userId,
      );
    } catch (_) {
      return null;
    }
  }

  void _resolveAndLoad() {
    final path = _effectiveAvatarPath();
    if (path == null || path.isEmpty) {
      if (_loadedPath != null || _remoteBytes != null) {
        setState(() {
          _loadedPath = null;
          _remoteBytes = null;
        });
      }
      return;
    }
    if (path == _loadedPath && _remoteBytes != null) return;
    _loadedPath = path;

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return;
    }
    try {
      if (File(path).existsSync()) return;
    } catch (_) {}

    final cached = UserAvatar._bytesCache[path];
    if (cached != null) {
      setState(() => _remoteBytes = cached);
      return;
    }

    SupabaseStorageService.downloadFileBytes(path).then((bytes) {
      if (!mounted || bytes == null || bytes.isEmpty) return;
      if (_effectiveAvatarPath() != path) return;
      UserAvatar._bytesCache[path] = bytes;
      setState(() => _remoteBytes = bytes);
    }).catchError((_) {});
  }

  ImageProvider? _buildImageProvider(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return NetworkImage(path);
    }
    try {
      final file = File(path);
      if (file.existsSync()) {
        return FileImage(file);
      }
    } catch (_) {}
    if (_remoteBytes != null) {
      return MemoryImage(_remoteBytes!);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Subscribe lightly if roleId/userId lookup is active so profile updates refresh avatars
    if ((widget.avatarUrl == null || widget.avatarUrl!.isEmpty) &&
        ((widget.roleId != null && widget.roleId!.isNotEmpty) ||
            (widget.userId != null && widget.userId!.isNotEmpty))) {
      try {
        context.watch<AccountProvider>();
      } catch (_) {}
    }

    final path = _effectiveAvatarPath();
    final imageProvider = _buildImageProvider(path);
    final safeName = AccountProvider.safeDisplayName(
      widget.displayName,
      fallback: 'User',
    );
    final initial = safeName.isNotEmpty ? safeName[0].toUpperCase() : 'U';

    Widget avatar = CircleAvatar(
      radius: widget.radius,
      backgroundColor: widget.accentColor.withOpacity(0.18),
      backgroundImage: imageProvider,
      onBackgroundImageError: imageProvider != null ? (_, _) {} : null,
      child: imageProvider == null
          ? Text(
              initial,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: widget.radius * 0.78,
                color: widget.accentColor,
              ),
            )
          : null,
    );

    if (widget.showEditBadge) {
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
    }

    if (widget.onTap != null) {
      return GestureDetector(
        onTap: widget.onTap,
        child: avatar,
      );
    }
    return avatar;
  }
}
