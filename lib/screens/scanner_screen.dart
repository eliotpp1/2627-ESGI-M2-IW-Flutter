import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Écran qui affiche la caméra et renvoie le premier code-barres lu.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  // La caméra détecte le même code plusieurs fois par seconde :
  // on s'arrête après le premier pour ne pas fermer l'écran deux fois.
  bool _found = false;

  void _onDetect(BarcodeCapture capture) {
    if (_found || capture.barcodes.isEmpty) return;

    final code = capture.barcodes.first.rawValue;
    if (code == null) return;

    _found = true;
    // On ferme l'écran en renvoyant le code à l'écran précédent
    Navigator.pop(context, code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scanner un code-barres')),
      body: MobileScanner(onDetect: _onDetect),
    );
  }
}
