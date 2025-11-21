import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/globals.dart'; // Necessário para 'isDoctor'
import 'package:intl/intl.dart';

class ListaAgendamentosPendentes extends StatefulWidget {
  const ListaAgendamentosPendentes({Key? key}) : super(key: key);

  @override
  State<ListaAgendamentosPendentes> createState() => _ListaAgendamentosPendentesState();
}

class _ListaAgendamentosPendentesState extends State<ListaAgendamentosPendentes> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late User user;
  String? _documentID; // Usado para armazenar o ID do documento a ser deletado

  @override
  void initState() {
    super.initState();
    _getUser();
  }

  Future<void> _getUser() async {
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      user = currentUser;
      setState(() {});
    }
  }

  // Deleta agendamento das coleções pendentes do paciente e do fisioterapeuta
  Future<void> deletarAgendamento(
      String docID, String doctorId, String patientId) async {
    // 1. Deleta da coleção pendente do Fisioterapeuta
    FirebaseFirestore.instance
        .collection('appointments')
        .doc(doctorId)
        .collection('pending')
        .doc(docID)
        .delete();

    // 2. Deleta da coleção pendente do Paciente
    return FirebaseFirestore.instance
        .collection('appointments')
        .doc(patientId)
        .collection('pending')
        .doc(docID)
        .delete();
  }

  String _formatarData(String timestamp) {
    String formattedDate =
    DateFormat('dd/MM/yyyy').format(DateTime.parse(timestamp));
    return formattedDate;
  }

  String _formatarHora(String timestamp) {
    String formattedTime =
    DateFormat('kk:mm').format(DateTime.parse(timestamp));
    return formattedTime;
  }

  // Box de Alerta para confirmação de exclusão
  showAlertDialog(BuildContext context, String doctorId, String patientId) {
    // Botão Não
    Widget cancelButton = TextButton(
      child: const Text("Não"), // Traduzido
      onPressed: () {
        Navigator.of(context).pop();
      },
    );

    // Botão Sim
    Widget continueButton = TextButton(
      child: const Text("Sim"), // Traduzido
      onPressed: () {
        if (_documentID != null) {
          deletarAgendamento(_documentID!, doctorId, patientId);
        }
        Navigator.of(context).pop();
      },
    );

    // Configura o AlertDialog
    AlertDialog alert = AlertDialog(
      title: const Text("Confirmar Exclusão"), // Traduzido
      content: const Text("Tem certeza que deseja cancelar este agendamento?"), // Traduzido
      actions: [
        cancelButton,
        continueButton,
      ],
    );

    // Exibe o diálogo
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  // Verifica se a data do agendamento já passou
  _verificarDataPassada(DateTime date) {
    var diff = DateTime.now().difference(date).inSeconds;
    // Se a diferença for positiva, a data já passou
    return diff > 0;
  }

  // Compara se a data do agendamento é hoje
  _compararDataHoje(String date) {
    // Retorna true se a data formatada de hoje for igual à data formatada do documento
    return _formatarData(DateTime.now().toString()) == _formatarData(date);
  }

  @override
  Widget build(BuildContext context) {
    if (_auth.currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .doc(user.uid)
            .collection('pending')
            .orderBy('date')
            .snapshots(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.size == 0) {
            return Center(
              child: Text(
                'Nenhum agendamento pendente.', // Traduzido
                style: GoogleFonts.lato(
                  color: Colors.grey,
                  fontSize: 18,
                ),
              ),
            );
          }

          // Se houver dados
          return ListView.builder(
            scrollDirection: Axis.vertical,
            physics: const ClampingScrollPhysics(),
            shrinkWrap: true,
            itemCount: snapshot.data!.size,
            itemBuilder: (context, index) {
              DocumentSnapshot document = snapshot.data!.docs[index];

              // Deleta agendamentos passados da lista de pendentes
              if (_verificarDataPassada(document['date'].toDate())) {
                deletarAgendamento(
                    document.id, document['doctorId'], document['patientId']);
                // Retorna um Container vazio para não exibir o item excluído nesta iteração
                return const SizedBox.shrink();
              }

              // Card de cada agendamento
              return Card(
                elevation: 2,
                child: InkWell(
                  onTap: () {},
                  child: ExpansionTile(
                    initiallyExpanded: false, // Alterado para não expandir inicialmente, melhor para listas

                    // Informações principais do agendamento
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Nome do Fisioterapeuta/Paciente
                        Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: Text(
                            isDoctor
                                ? document['patientName']
                                : document['doctorName'],
                            style: GoogleFonts.lato(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // Label "HOJE"
                        Text(
                          _compararDataHoje(document['date'].toDate().toString())
                              ? "HOJE" // Traduzido
                              : "",
                          style: GoogleFonts.lato(
                              color: Colors.green,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(width: 0),
                      ],
                    ),

                    // Data do agendamento
                    subtitle: Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: Text(
                        _formatarData(document['date'].toDate().toString()),
                        style: GoogleFonts.lato(),
                      ),
                    ),

                    // Detalhes (Expandido)
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                            bottom: 20, right: 10, left: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Informações detalhadas
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Nome do Paciente (apenas se for Fisioterapeuta)
                                if (isDoctor)
                                  Text(
                                    "Paciente: ${document['patientName']}", // Traduzido
                                    style: GoogleFonts.lato(fontSize: 16),
                                  ),

                                const SizedBox(height: 10),

                                // Horário do Agendamento
                                Text(
                                  'Hora: ${_formatarHora(document['date'].toDate().toString())}', // Traduzido
                                  style: GoogleFonts.lato(fontSize: 16),
                                ),

                                const SizedBox(height: 10),

                                // Descrição
                                Text(
                                  'Motivo: ${document['description']}', // Traduzido
                                  style: GoogleFonts.lato(fontSize: 16),
                                )
                              ],
                            ),

                            // Botão Deletar
                            IconButton(
                              tooltip: 'Cancelar Agendamento', // Traduzido
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                _documentID = document.id;
                                showAlertDialog(
                                    context,
                                    document['doctorId'],
                                    document['patientId']);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}