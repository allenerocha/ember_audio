// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Base failure type for domain and data errors.
sealed class Failure extends Equatable {
  /// Creates a failure with a technical [message].
  const Failure(this.message);

  /// Technical error message suitable for logs.
  final String message;

  @override
  List<Object?> get props => [message];
}

/// Unexpected or unclassified failure.
final class UnexpectedFailure extends Failure {
  /// Creates an unexpected failure.
  const UnexpectedFailure([super.message = 'Unexpected error']);
}

/// Persistence / database failure.
final class DatabaseFailure extends Failure {
  /// Creates a database failure.
  const DatabaseFailure([super.message = 'Database error']);
}

/// File system failure.
final class FileFailure extends Failure {
  /// Creates a file failure.
  const FileFailure([super.message = 'File error']);
}

/// Network or remote connectivity failure.
final class NetworkFailure extends Failure {
  /// Creates a network failure.
  const NetworkFailure([super.message = 'Network error']);
}

/// Remote server failure (SFTP, Subsonic, Plex).
final class RemoteFailure extends Failure {
  /// Creates a remote server failure.
  const RemoteFailure([super.message = 'Remote error']);
}

/// Playback engine failure.
final class PlaybackFailure extends Failure {
  /// Creates a playback failure.
  const PlaybackFailure([super.message = 'Playback error']);
}

/// Validation failure for user input.
final class ValidationFailure extends Failure {
  /// Creates a validation failure.
  const ValidationFailure([super.message = 'Validation error']);
}

/// Not-found failure for missing entities.
final class NotFoundFailure extends Failure {
  /// Creates a not-found failure.
  const NotFoundFailure([super.message = 'Not found']);
}

/// Insufficient device storage or download storage quota failure.
final class StorageFailure extends Failure {
  /// Creates a storage failure.
  const StorageFailure([super.message = 'Insufficient storage space']);
}
