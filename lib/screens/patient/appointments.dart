import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/firestore_data/appointment_list.dart';

class Appointments extends StatefulWidget {
  const Appointments({Key? key}) : super(key: key);

  @override
  State<Appointments> createState() => _AppointmentsState();
}

class _AppointmentsState extends State<Appointments> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0, // Removendo a sombra da AppBar para um visual mais limpo
        title: Container(
          alignment: Alignment.centerLeft, // Alinhado à esquerda como a maioria das telas
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            'Minhas Consultas', // Traduzido
            style: GoogleFonts.lato(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Container(
        padding: const EdgeInsets.only(right: 10, left: 10, top: 10),
        child: const ListaAgendamentosPendentes(),
      ),
    );
  }
}