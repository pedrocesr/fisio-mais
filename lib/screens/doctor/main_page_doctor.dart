import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:fisio_mais_app/screens/chat/chats.dart';
import 'package:fisio_mais_app/screens/meu_perfil.dart';
import 'package:fisio_mais_app/screens/patient/appointments.dart';
import 'package:fisio_mais_app/screens/doctor/doctor_home_screen.dart'; // NOVA TELA DO DOUTOR
import 'package:typicons_flutter/typicons_flutter.dart';

class MainPageDoctor extends StatefulWidget {
  const MainPageDoctor({Key? key}) : super(key: key);

  @override
  State<MainPageDoctor> createState() => _MainPageDoctorState(); // Estado Renomeado
}

class _MainPageDoctorState extends State<MainPageDoctor> { // Estado Renomeado
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0; // Começando na tela Home (Pacientes/Dashboard)

  // Lista de páginas para a navegação do FISIOTERAPEUTA
  final List<Widget> _pages = [
    const DoctorHomeScreen(), // Tela 1: Gerenciamento de Pacientes / Dashboard
    const Appointments(),     // Tela 2: Agenda / Agendamentos (pode ser a mesma ou adaptada)
    const Chats(),            // Tela 3: Conversas
    const MeuPerfil(),        // Tela 4: Perfil / Configurações
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        key: _scaffoldKey,
        body: _pages[_selectedIndex],
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: 20,
                color: Colors.black.withOpacity(.2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8),
              child: GNav(
                curve: Curves.easeOutExpo,
                rippleColor: Colors.grey.shade300,
                hoverColor: Colors.grey.shade100,
                haptic: true,
                tabBorderRadius: 20,
                gap: 5,
                activeColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                duration: const Duration(milliseconds: 200),
                tabBackgroundColor: Colors.blue.withOpacity(0.7),
                textStyle: GoogleFonts.lato(
                  color: Colors.white,
                ),
                iconSize: 30,
                tabs: const [
                  GButton(
                    // Ícone para Dashboard/Pacientes
                    icon: Typicons.group_outline, // Exemplo: ícone de grupo/pacientes
                    text: 'Pacientes',
                  ),
                  GButton(
                    icon: Typicons.calendar,
                    text: 'Agenda', // Mais específico para o Fisio
                  ),
                  GButton(
                    icon: Icons.chat_outlined,
                    text: 'Mensagens', // Mais específico
                  ),
                  GButton(
                    icon: Typicons.user,
                    text: 'Perfil',
                  ),
                ],
                selectedIndex: _selectedIndex,
                onTabChange: _onItemTapped,
              ),
            ),
          ),
        ),
      ),
    );
  }
}