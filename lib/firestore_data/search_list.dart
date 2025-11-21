import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/screens/patient/doctor_profile.dart'; // Import da tela de destino
import 'package:typicons_flutter/typicons_flutter.dart';

class ListaPesquisa extends StatefulWidget {
  final String searchKey;

  const ListaPesquisa({Key? key, required this.searchKey}) : super(key: key);

  @override
  State<ListaPesquisa> createState() => _ListaPesquisaState();
}

class _ListaPesquisaState extends State<ListaPesquisa> {

  // Placeholder para a imagem de erro
  Widget _buildErrorImagePlaceholder() {
    return Container(
      width: 250,
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Icon(
          Icons.sentiment_dissatisfied,
          size: 80,
          color: Colors.blue[800],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Se a chave de pesquisa estiver vazia, mostramos uma tela de instrução.
    if (widget.searchKey.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildErrorImagePlaceholder(),
                const SizedBox(height: 20),
                Text(
                  'Digite o nome de um fisioterapeuta para começar a pesquisa.',
                  style: GoogleFonts.lato(
                    color: Colors.grey[600],
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Se houver uma chave de pesquisa, realizamos a consulta no Firestore
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: StreamBuilder(
          // Atenção: A consulta original filtra nomes que começam com 'Dr. '.
          // Ajuste a estrutura de dados no Firestore se quiser pesquisar nomes sem o prefixo.
          stream: FirebaseFirestore.instance
              .collection('doctor')
              .orderBy('name')
              .startAt(['Dr. ${widget.searchKey}']).endAt(
              ['Dr. ${widget.searchKey}\uf8ff']).snapshots(),
          builder:
              (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Nenhum resultado encontrado
            if (snapshot.data!.size == 0) {
              return Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Nenhum fisioterapeuta encontrado!', // Traduzido
                      style: GoogleFonts.lato(
                        color: Colors.blue[800],
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildErrorImagePlaceholder(),
                  ],
                ),
              );
            }

            // Resultados encontrados
            return Scrollbar(
              child: ListView.builder(
                scrollDirection: Axis.vertical,
                physics: const ClampingScrollPhysics(),
                shrinkWrap: true,
                itemCount: snapshot.data!.size,
                itemBuilder: (context, index) {
                  DocumentSnapshot doctor = snapshot.data!.docs[index];
                  return Padding(
                    padding: const EdgeInsets.only(top: 0.0),
                    child: Card(
                      color: Colors.blue[50],
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Container(
                        padding: const EdgeInsets.only(
                            left: 10, right: 10, top: 0),
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height / 9,
                        child: TextButton(
                          onPressed: () {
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
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  // Nome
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
                                        fontSize: 16,
                                        color: Colors.black54),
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
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                    MainAxisAlignment.end,
                                    children: [
                                      Icon(
                                        Typicons.star_full_outline,
                                        size: 20,
                                        color: Colors.indigo[400],
                                      ),
                                      const SizedBox(
                                        width: 3,
                                      ),
                                      // Avaliação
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
              ),
            );
          },
        ),
      ),
    );
  }
}