import 'package:material_ui/material_ui.dart';
import '../../core/exceptions.dart';
import '../../services/auth_service.dart';

/// Première page : retrouve la session enregistrée, puis le routeur prend la suite.
class DemarrageScreen extends StatefulWidget {
  const DemarrageScreen({super.key});

  @override
  State<DemarrageScreen> createState() => _DemarrageScreenState();
}

class _DemarrageScreenState extends State<DemarrageScreen> {
  final AuthService _authService = AuthService();
  String? _error;

  @override
  void initState() {
    super.initState();
    _restaurer();
  }

  Future<void> _restaurer() async {
    if (_error != null) setState(() => _error = null);

    try {
      await _authService.restaurerSession();
    } catch (e) {
      if (mounted) setState(() => _error = messageErreur(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _restaurer,
                      child: const Text('Réessayer'),
                    ),
                    TextButton(
                      onPressed: _authService.logout,
                      child: const Text('Se déconnecter'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
