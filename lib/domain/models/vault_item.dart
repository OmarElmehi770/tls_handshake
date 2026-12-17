import 'package:flutter/material.dart';
import 'package:tls_handshake/ui/core/theme/app_theme.dart';

/// Cryptographic artifact categories stored inside a node's Keyring / Vault.
enum VaultItemType {
  privateKey,
  publicKey,
  certificate,
  commonKey,
  encryptedBox,
  caRoot,
}

extension VaultItemTypeX on VaultItemType {
  Color get accentColor {
    switch (this) {
      case VaultItemType.privateKey:
        return AppColors.privateKey;
      case VaultItemType.publicKey:
        return AppColors.publicKey;
      case VaultItemType.certificate:
      case VaultItemType.caRoot:
        return AppColors.certificate;
      case VaultItemType.commonKey:
        return AppColors.commonKey;
      case VaultItemType.encryptedBox:
        return AppColors.publicKey;
    }
  }

  IconData get icon {
    switch (this) {
      case VaultItemType.privateKey:
      case VaultItemType.publicKey:
      case VaultItemType.commonKey:
        return Icons.vpn_key_rounded;
      case VaultItemType.certificate:
        return Icons.workspace_premium_rounded;
      case VaultItemType.encryptedBox:
        return Icons.lock_rounded;
      case VaultItemType.caRoot:
        return Icons.verified_user_rounded;
    }
  }
}

/// Immutable representation of an item inside a Browser, Server, or CA Vault.
@immutable
class VaultItem {
  const VaultItem({
    required this.id,
    required this.type,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.tooltip,
    this.isLocked = false,
    this.isVerified = false,
    this.isNewHighlight = false,
    this.isPulsing = false,
  });

  final String id;
  final VaultItemType type;
  final String primaryLabel;
  final String secondaryLabel;
  final String tooltip;
  final bool isLocked;
  final bool isVerified;
  final bool isNewHighlight;
  final bool isPulsing;
}
