// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:injectable/injectable.dart';

/// Toggles the favorite / liked status of a track in the library.
@lazySingleton
class ToggleTrackFavorite {
  /// Creates the use case.
  const ToggleTrackFavorite(this._repository);

  final LibraryRepository _repository;

  /// Executes the toggle operation for [trackId].
  ///
  /// Returns the new `isFavorite` boolean state on success.
  Future<Result<bool>> call(String trackId) {
    return _repository.toggleTrackFavorite(trackId);
  }
}
