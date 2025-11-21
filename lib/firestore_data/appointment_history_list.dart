import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/globals.dart'; // Import necessário para 'isDoctor'
import 'package:intl/intl.dart';

class HistoricoConsultas extends StatefulWidget {
  const HistoricoConsultas({Key? key}) : super(key: key);

  @override
  State<HistoricoConsultas> createState() => _HistoricoConsultasState();
}

class _HistoricoConsultasState extends State<HistoricoConsultas> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late User user;
  // Removido _documentID, pois não estava sendo usado

  @override
  void initState() {
    super.initState();
    _getUser();
  }

  Future<void> _getUser() async {
    // Garantimos que o usuário está autenticado antes de fazer qualquer consulta
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      // Se o usuário não estiver logado, não há histórico para exibir
      // Em uma aplicação real, você faria um redirecionamento ou mostraria uma mensagem
      return;
    }
    user = currentUser;
    setState(() {}); // Força a reconstrução após obter o usuário
  }

  String _dateFormatter(String timestamp) {
    // Verifica e formata a data para o padrão brasileiro
    String formattedDate =
    DateFormat('dd/MM/yyyy').format(DateTime.parse(timestamp));
    return formattedDate;
  }

  // Função para deletar um agendamento (mantida caso seja necessária a funcionalidade)
  Future<void> deleteAppointment(String docID) {
    return FirebaseFirestore.instance
        .collection('appointments')
        .doc(user.uid)
        .collection('all')
        .doc(docID)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    if (_auth.currentUser == null) {
      // Se a autenticação ainda não foi resolvida ou falhou
      return Center(
        child: Text(
          'Aguardando autenticação...',
          style: GoogleFonts.lato(color: Colors.grey, fontSize: 18),
        ),
      );
    }

    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('appointments')
          .doc(user.uid)
          .collection('all')
          .orderBy('date', descending: true)
          .snapshots(),
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              'O histórico de consultas aparece aqui.', // Traduzido
              style: GoogleFonts.lato(
                color: Colors.grey,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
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

            // Determina se o nome a ser exibido é do paciente ou do fisioterapeuta
            String partnerName = isDoctor
                ? document['patientName'] ?? 'Paciente Não Informado'
                : document['doctorName'] ?? 'Fisioterapeuta Não Informado';

            String title = isDoctor ? 'Paciente: $partnerName' : 'Fisioterapeuta: $partnerName';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(5, 5, 5, 0),
                  padding: const EdgeInsets.only(left: 10, top: 5),
                  height: 70,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: Colors.blueGrey[50],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nome do parceiro (Paciente ou Fisioterapeuta)
                      Text(
                        '${index + 1}. $title',
                        style: GoogleFonts.lato(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Data
                      Text(
                        'Data: ${_dateFormatter(document['date'].toDate().toString())}', // Traduzido
                        style: GoogleFonts.lato(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.indigo),
                      ),
                      // Razão/Descrição
                      Text(
                        'Motivo: ${document['description'] ?? 'Sem descrição'}', // Traduzido
                        style: GoogleFonts.lato(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
              ],
            );
          },
        );
      },
    );
  }
}