import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'di/injector.dart';
import 'presentation/controllers/characters_controller.dart';
import 'presentation/pages/root_page.dart';

class RickMortyApp extends StatelessWidget {
  const RickMortyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CharactersController>(
          create: (_) {
            final controller = getIt<CharactersController>();
            controller.initialize();
            return controller;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Rick and Morty Characters',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2A9D8F)),
        ),
        home: const RootPage(),
      ),
    );
  }
}
