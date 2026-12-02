import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:food_app/main.dart';
import 'package:food_app/providers/liked_provider.dart';

void main() {
  testWidgets("L'application démarre", (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => LikedModel(),
        child: const App(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
