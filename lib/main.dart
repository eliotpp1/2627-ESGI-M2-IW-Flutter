import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:food_app/providers/liked_provider.dart';
import 'package:food_app/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  _registerFontLicenses();
  runApp(
    ChangeNotifierProvider(
      create: (context) => LikedModel(),
      child: const App(),
    ),
  );
}

/// Les polices sont sous licence SIL OFL : on l'ajoute à la page
/// « Licences » de l'app, comme le demande la licence.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in [
      ('Fredoka', 'OFL-Fredoka.txt'),
      ('NunitoSans', 'OFL-NunitoSans.txt'),
    ]) {
      final text = await rootBundle.loadString('assets/fonts/$file');
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mordu',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      home: const HomeScreen(),
    );
  }

  /// Le thème reprend l'identité de Mordu :
  /// - couleurs du logo : rouge tomate (#D9402A), encre (#241A16) ;
  /// - Nunito Sans pour le texte, Fredoka (arrondie) pour les titres.
  ThemeData _theme() {
    final base = ThemeData(
      // « fidelity » garde la couleur principale proche du rouge tomate.
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFD9402A),
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ),
      fontFamily: 'NunitoSans',
    );

    TextStyle? title(TextStyle? style) =>
        style?.copyWith(fontFamily: 'Fredoka', fontWeight: FontWeight.w600);

    final text = base.textTheme;
    return base.copyWith(
      textTheme: text.copyWith(
        displayLarge: title(text.displayLarge),
        displayMedium: title(text.displayMedium),
        displaySmall: title(text.displaySmall),
        headlineLarge: title(text.headlineLarge),
        headlineMedium: title(text.headlineMedium),
        headlineSmall: title(text.headlineSmall),
        // titleLarge : titres des barres du haut ; titleMedium : titres de section.
        titleLarge: title(text.titleLarge),
        titleMedium: title(text.titleMedium),
      ),
    );
  }
}
