// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/app.dart';
import 'package:ember_audio/core/config/app_config.dart';

/// Application entry point.
Future<void> main() => bootstrap(AppConfig.prod);
