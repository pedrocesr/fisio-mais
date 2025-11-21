import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/screens/chat/chat_room.dart';
import 'package:fisio_mais_app/screens/patient/booking_screen.dart';
import 'package:url_launcher/url_launcher.dart';

// Renomeado para FisioterapeutaProfile
class FisioterapeutaProfile extends StatefulWidget {
  String? doctor = "P";

  FisioterapeutaProfile({Key? key, this.doctor}) : super(key: key);
  @override
  State<FisioterapeutaProfile> createState() => _FisioterapeutaProfileState();
}

// Renomeado para _FisioterapeutaProfileState
class _FisioterapeutaProfileState extends State<FisioterapeutaProfile> {
  // for making phone call
  _launchCaller(String phoneNumber) async {
    String url = "tel:$phoneNumber";
    // Nota: É recomendável verificar se o launch é possível antes de chamar.
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      // Aqui você poderia mostrar uma mensagem de erro na UI
      print('Não foi possível fazer a ligação para $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // Mantém a busca na coleção 'doctor'
        child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection('doctor')
              .orderBy('name')
              .startAt([widget.doctor]).endAt(
              ['${widget.doctor!}\uf8ff']).snapshots(),
          builder:
              (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            return NotificationListener<OverscrollIndicatorNotification>(
              onNotification: (OverscrollIndicatorNotification overscroll) {
                overscroll.disallowIndicator();
                return true;
              },
              child: ListView.builder(
                itemCount: snapshot.data!.size,
                itemBuilder: (context, index) {
                  DocumentSnapshot document = snapshot.data!.docs[index];
                  return Container(
                    margin: const EdgeInsets.only(top: 5),
                    child: Column(
                      children: <Widget>[
                        // Botão de voltar
                        Container(
                          alignment: Alignment.centerLeft,
                          height: 50,
                          width: MediaQuery.of(context).size.width,
                          padding: const EdgeInsets.only(left: 5),
                          child: IconButton(
                            icon: const Icon(
                              Icons.chevron_left_sharp,
                              color: Colors.indigo,
                              size: 30,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),

                        // Foto de Perfil do Fisioterapeuta
                        CircleAvatar(
                          backgroundImage:
                          NetworkImage(document['profilePhoto'] ?? ''),
                          backgroundColor: Colors.lightBlue[100],
                          radius: 80,
                        ),
                        const SizedBox(
                          height: 20,
                        ),

                        // Nome do Fisioterapeuta
                        Text(
                          document['name'] ?? '-',
                          style: GoogleFonts.lato(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),

                        // Especialização
                        Text(
                          document['specialization'],
                          style: GoogleFonts.lato(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.black54),
                        ),
                        const SizedBox(
                          height: 16,
                        ),

                        // Avaliação (Rating)
                        Rating(
                            rating:
                            double.parse(document['rating'].toString())),
                        const SizedBox(
                          height: 14,
                        ),

                        // Descrição
                        Container(
                          padding: const EdgeInsets.only(left: 22, right: 22),
                          alignment: Alignment.center,
                          child: Text(
                            document['specification'] ?? 'Sem descrição disponível.', // Traduzido
                            textAlign: TextAlign.center,
                            style: GoogleFonts.lato(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),

                        // Endereço
                        Container(
                          width: MediaQuery.of(context).size.width,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(
                                width: 15,
                              ),
                              const Icon(Icons.place_outlined),
                              const SizedBox(
                                width: 20,
                              ),
                              SizedBox(
                                width: MediaQuery.of(context).size.width / 1.4,
                                child: Text(
                                  document['Endereço'] ?? 'Endereço não informado', // Traduzido
                                  style: GoogleFonts.lato(
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                            ],
                          ),
                        ),

                        // Número de telefone
                        Container(
                          height: MediaQuery.of(context).size.height / 12,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 15,
                              ),
                              const Icon(Icons.phone_in_talk),
                              const SizedBox(
                                width: 11,
                              ),
                              TextButton(
                                onPressed: () =>
                                    _launchCaller("${document['phone']}"),
                                child: Text(
                                  document['phone'] ?? '-',
                                  style: GoogleFonts.lato(
                                      fontSize: 16, color: Colors.blue),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 0,
                        ),

                        // Horário de trabalho
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 15,
                              ),
                              const Icon(Icons.access_time_rounded),
                              const SizedBox(width: 20),
                              Text(
                                'Horário de Atendimento', // Traduzido
                                style: GoogleFonts.lato(
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),

                        // Detalhes do Horário
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.only(left: 60),
                          child: Row(
                            children: [
                              Text(
                                'Hoje: ', // Traduzido
                                style: GoogleFonts.lato(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Text(
                                // Exibição do horário (ex: 9:00 - 18:00)
                                '${document['openHour']} - ${document['closeHour']}',
                                style: GoogleFonts.lato(
                                  fontSize: 17,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 50,
                        ),

                        // Botão 'Agendar Consulta'
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          height: 50,
                          width: MediaQuery.of(context).size.width,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              elevation: 2,
                              backgroundColor: Colors.indigo.withOpacity(0.9),
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32.0),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookingScreen(
                                    doctorUid: document['id'],
                                    doctor: document['name'],
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Agendar uma Consulta', // Traduzido
                              style: GoogleFonts.lato(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 20,
                          child: Text(
                            'ou', // Traduzido
                            textAlign: TextAlign.center,
                          ),
                        ),

                        // Chamada Direta e Mensagem
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Botão Ligar
                            Container(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 15),
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  elevation: 2,
                                  backgroundColor: Colors.indigo.withOpacity(0.9),
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(32.0),
                                  ),
                                ),
                                onPressed: () {
                                  _launchCaller(document['phone']);
                                },
                                child: const Icon(Icons.call, color: Colors.white,),
                              ),
                            ),
                            // Botão Mensagem
                            Container(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 15),
                              height: 50,
                              child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    elevation: 2,
                                    backgroundColor: Colors.indigo.withOpacity(0.9),
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(32.0),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ChatRoom(
                                            user2Id: document['id'] ?? ' ',
                                            user2Name: document['name'] ?? ' ',
                                            profileUrl:
                                            document['profilePhoto'] ?? ' ',
                                          ),
                                        ));
                                  },
                                  child: const Icon(Icons.message_outlined, color: Colors.white,)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 50),
                      ],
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

// O widget Rating não precisa de tradução visual
class Rating extends StatelessWidget {
  const Rating({
    Key? key,
    required this.rating,
  }) : super(key: key);

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < rating.toInt(); i++)
          const Icon(
            Icons.star_rounded,
            color: Colors.indigoAccent,
            size: 30,
          ),
        if (rating - rating.toInt() > 0)
          const Icon(
            Icons.star_half_rounded,
            color: Colors.indigoAccent,
            size: 30,
          ),
        if (5 - rating.ceil() > 0)
          for (var i = 0; i < 5 - rating.ceil(); i++)
            const Icon(
              Icons.star_rounded,
              color: Colors.black12,
              size: 30,
            ),
      ],
    );
  }
}