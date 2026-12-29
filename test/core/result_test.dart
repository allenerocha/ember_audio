// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('maps successful values', () {
      const result = Success<int>(2);
      expect(result.map((value) => value * 3), const Success<int>(6));
    });

    test('preserves failures when mapping', () {
      const result = ErrorResult<int>(ValidationFailure('bad'));
      final mapped = result.map((value) => value * 3);
      expect(mapped.isFailure, isTrue);
      expect(
        mapped.fold(
          onFailure: (failure) => failure.message,
          onSuccess: (_) => '',
        ),
        'bad',
      );
    });

    test('dataOrThrow returns value for Success', () {
      const result = Success<int>(42);
      expect(result.dataOrThrow, equals(42));
    });

    test('dataOrThrow throws failure for ErrorResult', () {
      const failure = ValidationFailure('bad');
      const result = ErrorResult<int>(failure);
      expect(() => result.dataOrThrow, throwsA(equals(failure)));
    });
  });
}
