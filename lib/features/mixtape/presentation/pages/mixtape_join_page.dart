// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_guest_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Screen allowing a user to join an active Mixtape session via mDNS, PIN, or QR scan.
class MixtapeJoinPage extends StatefulWidget {
  const MixtapeJoinPage({super.key});

  /// Displays the join screen.
  static Future<void> show(BuildContext context) {
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const MixtapeJoinPage()));
  }

  @override
  State<MixtapeJoinPage> createState() => _MixtapeJoinPageState();
}

class _MixtapeJoinPageState extends State<MixtapeJoinPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _cloudCodeController = TextEditingController();
  final TextEditingController _ipController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  bool _isScanningQr = false;
  String? _customRelayHost;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<MixtapeBloc>().add(const MixtapeDiscoveryStarted());
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(() {
          _customRelayHost = prefs.getString('ember_custom_mixtape_relay');
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nicknameController.dispose();
    _cloudCodeController.dispose();
    _ipController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _onJoinPressed({
    required String hostIp,
    int port = 8080,
    required String pin,
  }) {
    final nickname = _nicknameController.text.trim();

    context.read<MixtapeBloc>().add(
      MixtapeJoinRequested(
        hostIp: hostIp.trim(),
        port: port,
        roomPin: pin.trim(),
        nickname: nickname,
      ),
    );
  }

  bool _isTrustedQrHost(String host) {
    final normalized = host.trim().toLowerCase();
    if (normalized == 'api.emberaud.io' || normalized == 'emberaud.io') {
      return true;
    }
    final custom = _customRelayHost?.trim().toLowerCase();
    return custom != null && custom.isNotEmpty && normalized == custom;
  }

  Future<bool> _confirmExternalHost(String host, int port) async {
    if (_isTrustedQrHost(host)) return true;
    final l10n = AppLocalizations.of(context);
    final displayHost = port == 443 ? host : '$host:$port';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmExternalHostTitle),
        content: Text(l10n.confirmExternalHostMessage(displayHost)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.join),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _promptPinForNearbySession({
    required String sessionName,
    required String host,
    required int port,
    required String initialPin,
  }) async {
    if (initialPin.trim().isNotEmpty) {
      _onJoinPressed(hostIp: host, port: port, pin: initialPin);
      return;
    }

    final enteredPin = await showDialog<String>(
      context: context,
      builder: (ctx) => _NearbyPinDialog(sessionName: sessionName),
    );

    if (enteredPin != null && enteredPin.isNotEmpty && mounted) {
      _onJoinPressed(hostIp: host, port: port, pin: enteredPin);
    }
  }

  Future<void> _handleQrCode(String code) async {
    try {
      final trimmed = code.trim();
      final uri = Uri.tryParse(trimmed);

      // Case 1: https://<domain>/m/:code (Official or Self-hosted)
      if (uri != null &&
          uri.scheme == 'https' &&
          uri.host.isNotEmpty &&
          uri.pathSegments.isNotEmpty &&
          uri.pathSegments.first == 'm' &&
          uri.pathSegments.length >= 2) {
        final roomCode = uri.pathSegments[1].trim().toUpperCase();
        if (roomCode.isNotEmpty) {
          final effectiveHost = uri.host == 'emberaud.io'
              ? 'api.emberaud.io'
              : uri.host;
          setState(() => _isScanningQr = false);
          final allowed = await _confirmExternalHost(effectiveHost, 443);
          if (allowed && mounted) {
            _onJoinPressed(hostIp: effectiveHost, port: 443, pin: roomCode);
          }
          return;
        }
      }

      // Case 2: Query parameters ip, port, pin
      if (uri != null) {
        final ip = uri.queryParameters['ip']?.trim();
        final portStr = uri.queryParameters['port']?.trim();
        final pin = uri.queryParameters['pin']?.trim();

        if (ip != null && ip.isNotEmpty && pin != null && pin.isNotEmpty) {
          final port = int.tryParse(portStr ?? '8080');
          if (port != null && port >= 1 && port <= 65535) {
            setState(() => _isScanningQr = false);
            final allowed = await _confirmExternalHost(ip, port);
            if (allowed && mounted) {
              _onJoinPressed(hostIp: ip, port: port, pin: pin);
            }
            return;
          }
        }
      }

      // Case 3: Raw 6-character room code
      final cleanCode = trimmed.toUpperCase();
      if (cleanCode.length == 6 &&
          RegExp(r'^[A-Z0-9]{6}$').hasMatch(cleanCode)) {
        setState(() => _isScanningQr = false);
        _onJoinPressed(hostIp: 'api.emberaud.io', port: 443, pin: cleanCode);
        return;
      }
    } catch (_) {}

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.invalidMixtapeQrCode)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<MixtapeBloc, MixtapeState>(
      listenWhen: (prev, curr) =>
          (!prev.isJoined && curr.isJoined) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        if (state.isJoined) {
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MixtapeGuestPage()),
              (route) => route.isFirst,
            );
          }
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: theme.colorScheme.error,
            ),
          );
          context.read<MixtapeBloc>().add(const MixtapeClearError());
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.joinMixtape),
            leading: const BackButton(),
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: l10n.cloudCodeTab),
                Tab(text: l10n.nearbyWifiTab),
                Tab(text: l10n.manualIpTab),
              ],
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                // Nickname input
                TextField(
                  controller: _nicknameController,
                  decoration: InputDecoration(
                    labelText: l10n.yourNicknameOptional,
                    hintText: l10n.nicknameNatoHint,
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // QR Scanner Toggle / Card
                if (_isScanningQr) ...[
                  Container(
                    height: 260,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        MobileScanner(
                          onDetect: (capture) {
                            final barcode = capture.barcodes.firstOrNull;
                            if (barcode != null && barcode.rawValue != null) {
                              _handleQrCode(barcode.rawValue!);
                            }
                          },
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filled(
                            icon: const Icon(Icons.close),
                            tooltip: l10n.close,
                            onPressed: () =>
                                setState(() => _isScanningQr = false),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else ...[
                  OutlinedButton.icon(
                    icon: const Icon(Icons.qr_code_scanner),
                    label: Text(l10n.scanQrCodeToJoin),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => setState(() => _isScanningQr = true),
                  ),
                  const SizedBox(height: 20),
                ],

                // Tab Content
                AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    if (_tabController.index == 0) {
                      // Cloud Room Code Entry
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.cloudRoomCodeHeader,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.enterRoomCodePrompt,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _cloudCodeController,
                            textCapitalization: TextCapitalization.characters,
                            maxLength: 6,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 6.0,
                            ),
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              labelText: l10n.sixLetterRoomCode,
                              hintText: 'EJ6SZF',
                              counterText: '',
                              prefixIcon: const Icon(Icons.cloud_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: state.isConnecting
                                  ? null
                                  : () {
                                      final code = _cloudCodeController.text
                                          .trim()
                                          .toUpperCase();
                                      if (code.length != 6) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              l10n.pleaseEnterValidRoomCode,
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      final effectiveHost =
                                          (_customRelayHost != null &&
                                              _customRelayHost!
                                                  .trim()
                                                  .isNotEmpty)
                                          ? _customRelayHost!.trim()
                                          : 'api.emberaud.io';
                                      _onJoinPressed(
                                        hostIp: effectiveHost,
                                        port: 443,
                                        pin: code,
                                      );
                                    },
                              child: state.isConnecting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      l10n.joinCloudMixtape,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      );
                    } else if (_tabController.index == 1) {
                      // Nearby Sessions List
                      final services = state.discoveredServices;
                      if (services.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          child: Column(
                            children: [
                              const CircularProgressIndicator.adaptive(),
                              const SizedBox(height: 16),
                              Text(
                                l10n.scanningLocalWifiForMixtapes,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.foundSessionsHeader,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...services.map((service) {
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      theme.colorScheme.primaryContainer,
                                  child: Icon(
                                    Icons.music_note,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                title: Text(
                                  service.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(service.host),
                                trailing: FilledButton(
                                  onPressed: state.isConnecting
                                      ? null
                                      : () => _promptPinForNearbySession(
                                          sessionName: service.name,
                                          host: service.host,
                                          port: service.port,
                                          initialPin: service.roomPin,
                                        ),
                                  child: state.isConnecting
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(l10n.join),
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    } else {
                      // Manual PIN & IP Entry
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.directWifiHeader,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _ipController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.hostIpAddress,
                              hintText: l10n.hostIpHint,
                              prefixIcon: const Icon(Icons.lan_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            decoration: InputDecoration(
                              labelText: l10n.fourDigitRoomPin,
                              hintText: l10n.roomPinHint,
                              prefixIcon: const Icon(Icons.pin_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: state.isConnecting
                                  ? null
                                  : () {
                                      if (_ipController.text.trim().isEmpty ||
                                          _pinController.text.trim().isEmpty) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              l10n.pleaseEnterHostIpAndPin,
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      _onJoinPressed(
                                        hostIp: _ipController.text,
                                        pin: _pinController.text,
                                      );
                                    },
                              child: state.isConnecting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      l10n.connectToSession,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NearbyPinDialog extends StatefulWidget {
  const _NearbyPinDialog({required this.sessionName});

  final String sessionName;

  @override
  State<_NearbyPinDialog> createState() => _NearbyPinDialogState();
}

class _NearbyPinDialogState extends State<_NearbyPinDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isNotEmpty) {
      Navigator.of(context).pop(trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.fourDigitRoomPin),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.enterRoomPinPrompt(widget.sessionName)),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              labelText: l10n.fourDigitRoomPin,
              hintText: l10n.roomPinHint,
              prefixIcon: const Icon(Icons.pin_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.join)),
      ],
    );
  }
}
