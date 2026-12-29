// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Base class for use cases with input parameters.
abstract class UseCase<Output, Params> {
  /// Executes the use case with [params].
  Future<Output> call(Params params);
}

/// Base class for use cases without parameters.
abstract class NoParamsUseCase<Output> {
  /// Executes the use case.
  Future<Output> call();
}

/// Empty parameter object for use cases that need no input.
class NoParams extends Equatable {
  /// Creates empty params.
  const NoParams();

  @override
  List<Object?> get props => [];
}
