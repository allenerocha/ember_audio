// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shows a SnackBar whenever [errorOf] changes to a non-null message.
class BlocErrorListener<B extends StateStreamable<S>, S>
    extends StatelessWidget {
  /// Creates an error listener for [B].
  const BlocErrorListener({
    required this.errorOf,
    required this.child,
    super.key,
  });

  /// Extracts the user-facing error message from bloc state.
  final String? Function(S state) errorOf;

  /// Subtree.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<B, S>(
      listenWhen: (previous, current) =>
          errorOf(previous) != errorOf(current) && errorOf(current) != null,
      listener: (context, state) {
        final message = errorOf(state);
        if (message == null || message.isEmpty) {
          return;
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: child,
    );
  }
}
