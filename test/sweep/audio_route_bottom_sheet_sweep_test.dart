// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/features/player/data/audio_routing_service.dart';
import 'package:ember_audio/features/player/domain/entities/audio_route_info.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/audio_route_bottom_sheet.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPlayerBloc mockPlayerBloc;

  setUp(() {
    mockPlayerBloc = MockPlayerBloc();
    const state = PlayerViewState(
      audioRoute: AudioRouteInfo(
        name: 'CarPlay',
        type: AudioRouteType.carPlay,
        isWireless: true,
      ),
    );
    when(() => mockPlayerBloc.state).thenReturn(state);
    when(() => mockPlayerBloc.stream).thenAnswer((_) => Stream.value(state));

    if (!getIt.isRegistered<AudioRoutingService>()) {
      getIt.registerLazySingleton<AudioRoutingService>(
        () => AudioRoutingService(),
      );
    }
  });

  tearDown(() {
    if (getIt.isRegistered<AudioRoutingService>()) {
      getIt.unregister<AudioRoutingService>();
    }
  });

  sweepTest(
    'audio_route_bottom_sheet',
    builder: () => BlocProvider<PlayerBloc>.value(
      value: mockPlayerBloc,
      child: const SingleChildScrollView(child: AudioRouteBottomSheet()),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
  );
}
