import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// Importação das 3 telas principais da barra de navegação
import 'screens/viveiro_screen.dart';
import 'screens/scanner_screen.dart';
import 'screens/sementoteca_screen.dart';

void main() async {
  // Garante a inicialização correta antes de chamar métodos nativos
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa a conexão com o Google Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Realiza login anônimo automático para o banco de dados funcionar sem tela de login
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  runApp(const ViveiroCaatingaApp());
}

class ViveiroCaatingaApp extends StatelessWidget {
  const ViveiroCaatingaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu Viveiro - Caatinga',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20), // Verde Caatinga
          primary: const Color(0xFF2E7D32),
          secondary: const Color(0xFFD97706), // Âmbar Semiárido
        ),
        useMaterial3: true,
      ),
      home: const NavegacaoPrincipal(),
    );
  }
}

class NavegacaoPrincipal extends StatefulWidget {
  const NavegacaoPrincipal({super.key});

  @override
  State<NavegacaoPrincipal> createState() => _NavegacaoPrincipalState();
}

class _NavegacaoPrincipalState extends State<NavegacaoPrincipal> {
  int _indiceAtual = 0;

  // Lista com as telas reais que você criou
  final List<Widget> _telas = [
    const ViveiroScreen(),
    const ScannerScreen(),
    const SementotecaScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _telas[_indiceAtual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceAtual,
        onDestinationSelected: (int index) {
          setState(() {
            _indiceAtual = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.eco_outlined),
            selectedIcon: Icon(Icons.eco),
            label: 'Meu Viveiro',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'Escanear',
          ),
          NavigationDestination(
            icon: Icon(Icons.grain_outlined),
            selectedIcon: Icon(Icons.grain),
            label: 'Sementoteca',
          ),
        ],
      ),
    );
  }
}