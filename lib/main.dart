import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ---------------------- CLASSE PRINCIPAL COM O GERENCIAMENTO DE ESTADO ----------------------

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isAuthenticated = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rotas Autenticadas',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/',
      onGenerateRoute: (RouteSettings settings) {
        // Rota inicial - Tela com botões de Login e Registro
        if (settings.name == '/') {
          return MaterialPageRoute(
            builder: (context) => const HomeScreen(),
            settings: settings,
          );
        }

        // Rota pública: LoginScreen
        if (settings.name == '/login') {
          return MaterialPageRoute(
            builder: (context) => LoginScreen(
              onLoginSuccess: () {
                setState(() {
                  _isAuthenticated = true;
                });
                Navigator.pushReplacementNamed(context, '/dashboard');
              },
            ),
            settings: settings,
          );
        }

        // Rota pública: RegisterScreen
        if (settings.name == '/register') {
          return MaterialPageRoute(
            builder: (context) => const RegisterScreen(),
            settings: settings,
          );
        }

        // Rotas privadas: DashboardScreen e PerfilScreen
        if (settings.name == '/dashboard' || settings.name == '/perfil') {
          if (!_isAuthenticated) {
            return MaterialPageRoute(
              builder: (context) => LoginScreen(
                onLoginSuccess: () {
                  setState(() {
                    _isAuthenticated = true;
                  });
                  Navigator.pushReplacementNamed(context, '/dashboard');
                },
              ),
              settings: settings,
            );
          }

          if (settings.name == '/dashboard') {
            return MaterialPageRoute(
              builder: (context) => DashboardScreen(
                onLogout: () {
                  setState(() {
                    _isAuthenticated = false;
                  });
                },
              ),
              settings: settings,
            );
          }
          if (settings.name == '/perfil') {
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (context) => PerfilScreen(
                usuario: args ?? {},
                onLogout: () {
                  setState(() {
                    _isAuthenticated = false;
                  });
                },
              ),
              settings: settings,
            );
          }
        }

        // Rota não encontrada
        return MaterialPageRoute(
          builder: (context) => const NotFoundScreen(),
          settings: settings,
        );
      },
    );
  }
}

// ---------------------- TELAS DA APLICAÇÃO ----------------------

// Rota 1: Tela Inicial (pública)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boas-vindas!'),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_circle, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                'Bem-vindo. Por favor, faça login para continuar ou registre-se para criar uma nova conta.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                icon: const Icon(Icons.login),
                label: const Text('Login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30, vertical: 15),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/register');
                },
                child: const Text('Não tem uma conta? Registre-se'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Rota 2: Tela de Login (pública)
class LoginScreen extends StatelessWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_open, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                'Simulação de login.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: onLoginSuccess,
                icon: const Icon(Icons.login),
                label: const Text('Entrar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30, vertical: 15),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Rota 3: Tela de Registro (pública)
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro'),
        backgroundColor: Colors.green.shade100,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_add, size: 80, color: Colors.green),
              SizedBox(height: 20),
              Text(
                'Esta é uma tela de registro. Volte para fazer o login.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Rota 4: Dashboard (Privada)
class DashboardScreen extends StatelessWidget {
  final VoidCallback onLogout;

  const DashboardScreen({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard (Privado)'),
        backgroundColor: Colors.green.shade100,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              onLogout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            tooltip: 'Sair (Logout)',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.dashboard, size: 80, color: Colors.green),
              const SizedBox(height: 20),
              const Text(
                'Esta é uma rota privada. Você só pode ver esta tela após o login.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/perfil',
                    arguments: {
                      'nomeCompleto': 'João da Silva',
                      'dataNascimento': '15/05/1992',
                      'telefone': '(11) 98765-4321',
                    },
                  );
                },
                icon: const Icon(Icons.person),
                label: const Text('Ir para o Perfil (com Dados)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 15),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Rota 5: Perfil com Parâmetros (Privada)
class PerfilScreen extends StatelessWidget {
  final Map<String, dynamic> usuario;
  final VoidCallback onLogout;

  const PerfilScreen({
    super.key,
    required this.usuario,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil (Privado com Dados)'),
        backgroundColor: Colors.deepPurple.shade100,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              onLogout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            tooltip: 'Sair (Logout)',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.account_circle,
                      size: 100, color: Colors.deepPurple),
                  const SizedBox(height: 20),
                  Text(
                    usuario['nomeCompleto'] ?? 'N/A',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const Divider(height: 30),
                  _buildDataRow(
                    context,
                    Icons.cake,
                    'Data de Nascimento',
                    usuario['dataNascimento'] ?? 'N/A',
                  ),
                  _buildDataRow(
                    context,
                    Icons.phone,
                    'Telefone',
                    usuario['telefone'] ?? 'N/A',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.deepPurple, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Rota 6: Tela não encontrada
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Erro 404'),
        backgroundColor: Colors.red.shade100,
      ),
      body: const Center(
        child: Text(
          'Página não encontrada!',
          style: TextStyle(fontSize: 24, color: Colors.red),
        ),
      ),
    );
  }
}