// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/error/failure.dart';
import 'package:equatable/equatable.dart';

/// Functional result wrapper for success and failure outcomes.
sealed class Result<T> extends Equatable {
  /// Creates a result.
  const Result();

  /// Returns `true` when this is a [Success].
  bool get isSuccess => this is Success<T>;

  /// Returns `true` when this is a [ErrorResult].
  bool get isFailure => this is ErrorResult<T>;

  /// Returns the value if [Success], or throws the failure if [ErrorResult].
  T get dataOrThrow {
    return switch (this) {
      Success<T>(:final value) => value,
      ErrorResult<T>(:final failure) => throw failure,
    };
  }

  /// Returns the value if [Success], or `null` if [ErrorResult].
  T? get dataOrNull {
    return switch (this) {
      Success<T>(:final value) => value,
      ErrorResult<T>() => null,
    };
  }

  /// Maps a successful value, preserving failures.
  Result<R> map<R>(R Function(T value) transform) {
    return switch (this) {
      Success<T>(:final value) => Success(transform(value)),
      ErrorResult<T>(:final failure) => ErrorResult(failure),
    };
  }

  /// Folds into a single value.
  R fold<R>({
    required R Function(Failure failure) onFailure,
    required R Function(T value) onSuccess,
  }) {
    return switch (this) {
      Success<T>(:final value) => onSuccess(value),
      ErrorResult<T>(:final failure) => onFailure(failure),
    };
  }
}

/// Successful result carrying [value].
final class Success<T> extends Result<T> {
  /// Creates a successful result.
  const Success(this.value);

  /// Successful payload.
  final T value;

  @override
  List<Object?> get props => [value];
}

/// Failed result carrying [failure].
final class ErrorResult<T> extends Result<T> {
  /// Creates a failed result.
  const ErrorResult(this.failure);

  /// Failure details.
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
