import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:fisio_mais_app/globals.dart';
import 'package:fisio_mais_app/screens/doctor/main_page_doctor.dart';
import 'package:fisio_mais_app/screens/fisio_ou_paciente.dart';
import 'package:fisio_mais_app/screens/firebase_autenticacao.dart';
import 'package:fisio_mais_app/screens/meu_perfil.dart';
import 'package:fisio_mais_app/screens/patient/appointments.dart';
import 'package:fisio_mais_app/screens/patient/doctor_profile.dart';
import 'package:fisio_mais_app/screens/patient/main_page_patient.dart';
import 'package:fisio_mais_app/screens/skip.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.light),

      // TELA INICIAL CONTROLADA PELO FIREBASE
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Carregando estado inicial
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Usuário deslogado → IntroScreen (antigo Skip)
          if (!snapshot.hasData) {
            return const IntroScreen();
          }

          // Usuário logado → decide se é fisio ou paciente
          // Esta chamada deve direcionar para o wrapper que faz a checagem.
          return const DoctorOrPatient();
        },
      ),

      // OUTRAS TELAS DO APP
      routes: {
        '/login': (context) => const TelaAutenticacao(),

        // CORREÇÃO:
        // 1. Usando a lógica correta: Doutor vai para MainPageDoctor.
        // 2. Removendo a referência a uma classe inexistente (TelaPrincipalPaciente).
        '/home': (context) =>
        isDoctor ? const MainPageDoctor() : const MainPagePatient(),

        '/profile': (context) => const MeuPerfil(),
        '/MyAppointments': (context) => const Appointments(),
        '/DoctorProfile': (context) => FisioterapeutaProfile(),
      },
    );
  }
}