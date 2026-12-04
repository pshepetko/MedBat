import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:medbat/app/view/app.dart';
import 'package:medbat/bootstrap.dart';
import 'package:medbat/core/config/firebase/firebase_bootstrap.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/core/services/deep_link_service.dart';
import 'package:medbat/core/services/share_intent_service.dart';
import 'package:medbat/features/scan/presentation/bloc/scan_bloc.dart';
import 'package:medbat/firebase_options.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  }

  await initializeDateFormatting();

  await FirebaseBootstrap.initializeSafely(
    optionsBuilder: () => DefaultFirebaseOptions.currentPlatform,
  );

  await configureDependencies();

  getIt<ShareIntentService>().initialize();
  getIt<DeepLinkService>().initialize();
  getIt<ScanBloc>().add(const ScanInitialised());

  if (!kIsWeb) {
    FlutterNativeSplash.remove();
  }

  await bootstrap(() => const App());
}
