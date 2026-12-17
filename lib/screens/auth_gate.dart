import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';
import '../widgets/state_views.dart';
import 'home_page.dart';
import 'login_page.dart';

/// Mengatur sesi otomatis: belum masuk -> Login, sudah masuk -> Beranda.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: AuthService.instance.authChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: LoadingView(text: 'Memeriksa sesi...'));
          }
          if (snapshot.hasData) return const HomePage();
          return const LoginPage();
        },
      );
}
