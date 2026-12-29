// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Sample preset RSS feeds for easy testing and discovery.
class RssFeedPreset {
  const RssFeedPreset({required this.name, required this.url});
  final String name;
  final String url;
}

const kSampleRssPresets = <RssFeedPreset>[
  RssFeedPreset(
    name: 'NPR News Now',
    url: 'https://feeds.npr.org/500005/podcast.xml',
  ),
  RssFeedPreset(
    name: 'BBC Global News',
    url: 'https://podcasts.files.bbci.co.uk/p02nq0gn.rss',
  ),
  RssFeedPreset(name: 'Syntax FM', url: 'https://feed.syntax.fm/rss'),
  RssFeedPreset(
    name: 'The Daily',
    url: 'https://feeds.simplecast.com/54nAGcIl',
  ),
];

/// Result data returned when submitting [AddRssFeedDialog].
class AddRssFeedResult {
  const AddRssFeedResult({
    required this.url,
    required this.autoDownloadEnabled,
    required this.notificationsEnabled,
  });

  /// Target RSS feed XML URL.
  final String url;

  /// Whether auto-downloads should be enabled for this feed.
  final bool autoDownloadEnabled;

  /// Whether notifications should be enabled for this feed.
  final bool notificationsEnabled;
}

/// Bottom sheet for entering or selecting an RSS podcast feed URL.
class AddRssFeedDialog extends StatefulWidget {
  const AddRssFeedDialog({super.key});

  /// Shows the add RSS feed bottom sheet and returns the submitted configuration if confirmed.
  static Future<AddRssFeedResult?> show(BuildContext context) {
    return showModalBottomSheet<AddRssFeedResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => const AddRssFeedDialog(),
    );
  }

  @override
  State<AddRssFeedDialog> createState() => _AddRssFeedDialogState();
}

class _AddRssFeedDialogState extends State<AddRssFeedDialog> {
  final TextEditingController _urlController = TextEditingController();
  bool _autoDownload = false;
  bool _notifications = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _urlController.text.trim();
    if (text.isNotEmpty) {
      Navigator.of(context).pop(
        AddRssFeedResult(
          url: text,
          autoDownloadEnabled: _autoDownload,
          notificationsEnabled: _notifications,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Account for the software keyboard so content and actions remain visible while typing.
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        bottom: bottomInset == 0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.4,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.rss_feed, color: Colors.orangeAccent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.addRssPodcastFeed,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.enterRssFeedUrlDescription,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l10n.feedUrl,
                        hintText: 'https://example.com/podcast.xml',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.link),
                        suffixIcon: _urlController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                tooltip: l10n.clear,
                                onPressed: () =>
                                    setState(() => _urlController.clear()),
                              )
                            : null,
                      ),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      dense: true,
                      value: _autoDownload,
                      onChanged: (val) =>
                          setState(() => _autoDownload = val ?? false),
                      title: Text(l10n.enableAutoDownload),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      dense: true,
                      value: _notifications,
                      onChanged: (val) =>
                          setState(() => _notifications = val ?? false),
                      title: Text(l10n.enableNotifications),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.orPickPopularFeed,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: kSampleRssPresets.map((preset) {
                        return ActionChip(
                          avatar: const Icon(Icons.podcasts, size: 16),
                          label: Text(
                            preset.name,
                            style: const TextStyle(fontSize: 12),
                          ),
                          onPressed: () {
                            setState(() {
                              _urlController.text = preset.url;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.subscribe),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
