// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/bloc_error_listener.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Listens to feature blocs and surfaces [errorMessage] values as SnackBars.
class AppErrorListeners extends StatelessWidget {
  /// Creates the app-wide error listener stack.
  const AppErrorListeners({required this.child, super.key});

  /// Subtree beneath the listeners.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocErrorListener<LibraryBloc, LibraryState>(
      errorOf: (state) => state.errorMessage,
      child: BlocErrorListener<PlaylistBloc, PlaylistState>(
        errorOf: (state) => state.errorMessage,
        child: BlocErrorListener<SettingsBloc, SettingsState>(
          errorOf: (state) => state.errorMessage,
          child: BlocErrorListener<RemoteBloc, RemoteState>(
            errorOf: (state) => state.errorMessage,
            child: BlocErrorListener<PlayerBloc, PlayerViewState>(
              errorOf: (state) => state.errorMessage,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
