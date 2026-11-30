import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import 'core/services/supabase_session_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/supabase_sync_service.dart';
import 'features/home/home_view.dart';
import 'features/registration/registration_view.dart';
import 'core/services/background_music_service.dart';
import 'core/services/tap_sound_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  try {
    final sessions = await SupabaseSessionService.initialize();
    if (sessions != null) {
      final sync = SupabaseSyncService(
        storage.database,
        sessions,
        SupabaseSyncRemoteGateway(sessions.client),
      );
      await sync.start();
      unawaited(
        sessions.ensureAnonymousSession().then<void>(
          (_) {},
          onError: (Object _) {},
        ),
      );
    }
  } catch (_) {
    // Supabase is optional: local Drift functionality must remain available
    // when initialization fails or the device has no network connection.
  }

  // Respeta los ajustes "Música" y "Sonido" guardados antes de sonar.
  try {
    final settings = await storage.loadSettings();
    await BackgroundMusicService.instance.setEnabled(
      settings['Música'] ?? true,
    );
    TapSoundService.instance.setEnabled(settings['Sonido'] ?? true);
  } catch (_) {
    // Si no se pueden leer los ajustes, música y sonido quedan activados.
  }
  unawaited(BackgroundMusicService.instance.initAndPlay());
  runApp(
    Listener(
      onPointerDown: (_) => BackgroundMusicService.instance.initAndPlay(),
      child: TapSoundService.instance.wrap(TuYuApp(repository: storage)),
    ),
  );
}

@Preview(name: 'TuYu · Inicio', group: 'TuYu', size: Size(390, 844))
Widget previewTuYuHome() => previewHomeView();
