import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// Importa a tela de perfil do fisioterapeuta
import 'package:fisio_mais_app/screens/patient/doctor_profile.dart';
import 'package:typicons_flutter/typicons_flutter.dart';

class ListaExplorar extends StatefulWidget {
  final String type; // Tipo de especialização
  const ListaExplorar({Key? key, required this.type}) : super(key: key);

  @override
  State<ListaExplorar> createState() => _ListaExplorarState();
}

class _ListaExplorarState extends State<ListaExplorar> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Especialidade: ${widget.type}', // Traduzido e ajustado
          style: GoogleFonts.lato(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.black,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: StreamBuilder(
          // Busca Fisioterapeutas na coleção 'doctor' cuja especialização comece com o termo de busca
          stream: FirebaseFirestore.instance
              .collection('doctor')
              .orderBy('specialization')
              .startAt([widget.type]).endAt(
              ['${widget.type}\uf8ff']).snapshots(),
          builder:
              (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.data!.docs.isEmpty) {
              return Center(
                child: Text(
                  'Nenhum fisioterapeuta encontrado em ${widget.type}.',
                  style: GoogleFonts.lato(fontSize: 16, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
              );
            }

            return ListView.builder(
              scrollDirection: Axis.vertical,
              physics: const ClampingScrollPhysics(),
              shrinkWrap: true,
              itemCount: snapshot.data!.size,
              itemBuilder: (context, index) {
                DocumentSnapshot doctor = snapshot.data!.docs[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Card(
                    color: Colors.blue[50],
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Container(
                      padding: const EdgeInsets.only(left: 10, right: 10),
                      width: MediaQuery.of(context).size.width,
                      height: MediaQuery.of(context).size.height / 9,
                      child: TextButton(
                        onPressed: () {
                          // Navega para a tela de perfil do Fisioterapeuta
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FisioterapeutaProfile(
                                doctor: doctor['name'],
                              ),
                            ),
                          );
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              backgroundImage:
                              NetworkImage(doctor['profilePhoto']),
                              backgroundColor: Colors.blue,
                              radius: 25,
                            ),
                            const SizedBox(
                              width: 20,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Nome do Fisioterapeuta
                                Text(
                                  doctor['name'],
                                  style: GoogleFonts.lato(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: Colors.black87,
                                  ),
                                ),
                                // Especialização
                                Text(
                                  doctor['specialization'],
                                  style: GoogleFonts.lato(
                                      fontSize: 16, color: Colors.black54),
                                ),
                              ],
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Expanded(
                              child: Container(
                                alignment: Alignment.centerRight,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Icon(
                                      Typicons.star_full_outline,
                                      size: 20,
                                      color: Colors.indigo[400],
                                    ),
                                    const SizedBox(
                                      width: 3,
                                    ),
                                    // Avaliação (Rating)
                                    Text(
                                      doctor['rating'].toString(),
                                      style: GoogleFonts.lato(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.indigo,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}