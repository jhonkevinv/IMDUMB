import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'core/config/app_config.dart';
import 'core/config/firebase_config.dart';
import 'core/di/injection_container.dart';
import 'features/movies/presentation/bloc/movies_bloc.dart';
import 'features/movies/presentation/pages/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.dev;

  await FirebaseConfig.initialize();

  await FirebaseAnalytics.instance.logAppOpen();

  await initializeDependencies(config);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MoviesBloc>(
          create: (_) => sl<MoviesBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'IMDUMB',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const SplashPage(),
      ),
    );
  }
}
