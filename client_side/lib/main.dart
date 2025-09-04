import 'package:client_side/core/providers/current_user_notifier.dart';
import 'package:client_side/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:client_side/features/home/view/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client_side/core/theme/app_theme.dart';
import 'package:client_side/features/auth/view/pages/signup_page.dart';
import 'package:hive/hive.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
    androidNotificationChannelName: 'Audio playback',
    androidNotificationOngoing: true,
  );
  final box = await getApplicationDocumentsDirectory();
  Hive.init(box.path);
  await Hive.openBox('songs');
  final providerContainer = ProviderContainer();
  await providerContainer
      .read(authViewmodelProvider.notifier)
      .initSharedPreferences();
  await providerContainer.read(authViewmodelProvider.notifier).getData();
  runApp(
    UncontrolledProviderScope(
      container: providerContainer,
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserNotifierProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Music App',
      theme: AppTheme.darkThemeMode,
      home: currentUser == null ? SignupPage() : HomePage(),
    );
  }
}
