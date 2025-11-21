import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fisio_mais_app/firestore_data/notification_list.dart';
import 'package:fisio_mais_app/model/exercise_model.dart';
import 'package:fisio_mais_app/screens/patient/exercise_detail.dart';
import 'package:intl/intl.dart';

// --- CLASSE PRINCIPAL ---
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

// --- CLASSE STATE ---
class _HomePageState extends State<HomePage> {
  // --- CORES DA PALETA ---
  final Color _primaryColor = const Color(0xFF2E5BFF); // Azul principal
  final Color _secondaryColor = const Color(0xFF00C389); // Verde de destaque (Concluído)
  final Color _textDark = const Color(0xFF2D3748); // Texto escuro
  final Color _textLight = const Color(0xFF90A4AE); // Texto suave
  // ------------------------

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? user;

  // MOCK: Inicializa todos os exercícios como NÃO concluídos (false)
  List<bool> completionStatus = List.generate(todayExercises.length, (index) => false);

  @override
  void initState() {
    super.initState();
    _getUser();
  }

  Future<void> _getUser() async {
    if (mounted) {
      setState(() {
        user = _auth.currentUser;
      });
    }
  }

  String getGreetingMessage() {
    int hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Bom Dia';
    if (hour >= 12 && hour <= 17) return 'Boa Tarde';
    return 'Boa Noite';
  }

  double getProgress() {
    int completed = completionStatus.where((status) => status).length;
    if (todayExercises.isEmpty) return 0.0;
    return completed / todayExercises.length;
  }

  // --- WIDGET PARA BARRA DE PROGRESSO (ESTILO CARD) ---
  Widget _buildProgressHeader() {
    double progress = getProgress();
    int completed = completionStatus.where((status) => status).length;
    int total = todayExercises.length;

    // Define a cor de progresso (Azul Primário para consistência com o card)
    Color progressColor = _primaryColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      margin: const EdgeInsets.only(bottom: 25),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: progressColor.withOpacity(0.1),
              blurRadius: 15.0,
              spreadRadius: 1.0,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Linha do Título e Percentual
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Seu Progresso Hoje",
                  style: GoogleFonts.lato(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                // Percentual no topo, dentro de um badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: progressColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${(progress * 100).toInt()}%',
                    style: GoogleFonts.lato(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: progressColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // BARRA DE PROGRESSO CUSTOMIZADA (Mais fina)
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: _textLight.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: progressColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Contagem de exercícios concluídos
            Text(
              '$completed de $total concluídos',
              style: GoogleFonts.lato(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }


  // --- WIDGET PARA CARD DE CONQUISTA/MOTIVAÇÃO (PENDENTE) ---
  Widget _buildMotivationalCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _secondaryColor.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: _secondaryColor.withOpacity(0.1),
            blurRadius: 10.0,
            spreadRadius: 1.0,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Ícone da Conquista
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _secondaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.emoji_events, color: _secondaryColor, size: 30),
          ),
          const SizedBox(width: 15),

          // Textos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Continue assim!",
                  style: GoogleFonts.lato(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Cada exercício te aproxima da sua recuperação completa.",
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _textLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET DE CONQUISTA (100% CONCLUÍDO) ---
  Widget _buildCompletedAllCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _secondaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _secondaryColor, width: 2),
      ),
      child: Row(
        children: [
          Icon(Icons.star, color: _secondaryColor, size: 35),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Parabéns! Plano Concluído!",
                  style: GoogleFonts.lato(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _secondaryColor,
                  ),
                ),
                Text(
                  "Você completou todos os exercícios do dia. Ótimo trabalho!",
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _secondaryColor.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET PARA O CARD DE EXERCÍCIO ---
  Widget _buildExerciseCard(ExerciseModel exercise, int index) {
    bool isCompleted = completionStatus[index];

    void toggleCompletionStatus() {
      setState(() {
        completionStatus[index] = !completionStatus[index];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${exercise.name} ${isCompleted ? 'marcado como pendente!' : 'concluído com sucesso!'}'),
          backgroundColor: isCompleted ? _primaryColor : _secondaryColor,
          duration: const Duration(seconds: 1),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ExerciseDetailScreen(exercise: exercise),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isCompleted ? _secondaryColor.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isCompleted ? _secondaryColor : _textLight.withOpacity(0.4),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10.0,
              spreadRadius: 1.0,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Ícone de Status/Exercício
            Icon(
              isCompleted ? Icons.check_circle : exercise.cardIcon,
              color: isCompleted ? _secondaryColor : _primaryColor,
              size: 32,
            ),
            const SizedBox(width: 15),

            // Textos do Exercício
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: GoogleFonts.lato(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isCompleted ? _secondaryColor : _textDark,
                      decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    exercise.details,
                    style: GoogleFonts.lato(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _textDark.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),

            // Botão/Status
            SizedBox(
              height: 40,
              child: isCompleted
                  ? GestureDetector(
                onTap: toggleCompletionStatus, // Permite reverter o status
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _secondaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.done_all, color: Colors.white, size: 20),
                      const SizedBox(width: 5),
                      Text(
                        'Feito',
                        style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              )
                  : ElevatedButton(
                onPressed: toggleCompletionStatus,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 3,
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                ),
                child: Text(
                  'Concluído',
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET BUILD PRINCIPAL ---
  @override
  Widget build(BuildContext context) {
    String userName = user?.displayName?.split(' ').first ?? 'Paciente';
    String message = getGreetingMessage();
    double progress = getProgress();

    return Scaffold(
      backgroundColor: Colors.white,
      key: _scaffoldKey,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,

        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              message,
              style: GoogleFonts.lato(
                color: _textLight,
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),

            const Spacer(),

            IconButton(
              splashRadius: 20,
              icon: Icon(
                Icons.notifications_active,
                color: _primaryColor,
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (contex) => const NotificationList()));
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: NotificationListener<OverscrollIndicatorNotification>(
          onNotification: (OverscrollIndicatorNotification overscroll) {
            overscroll.disallowIndicator();
            return true;
          },
          child: ListView(
            physics: const ClampingScrollPhysics(),
            shrinkWrap: true,
            children: <Widget>[
              // --- SEÇÃO DE SAUDAÇÃO ---
              Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 24),
                child: Text(
                  "Olá, $userName!",
                  style: GoogleFonts.lato(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: _textDark,
                  ),
                ),
              ),
              Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 24, bottom: 20, top: 5),
                child: Text(
                  "Seu plano de reabilitação para hoje:",
                  style: GoogleFonts.lato(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: _textDark.withOpacity(0.8),
                  ),
                ),
              ),

              // --- CARD DE PROGRESSO (NOVO VISUAL) ---
              _buildProgressHeader(),

              // --- SEÇÃO DE EXERCÍCIOS ---
              Container(
                padding: const EdgeInsets.only(left: 24, right: 24),
                child: Text(
                  "Lista de Exercícios",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(
                      color: _primaryColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 18),
                ),
              ),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.only(left: 24, right: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Itera sobre a lista de exercícios
                    ...todayExercises.asMap().entries.map((entry) {
                      return _buildExerciseCard(entry.value, entry.key);
                    }).toList(),
                  ],
                ),
              ),

              // --- CARD DE MOTIVAÇÃO/CONQUISTA (Condicional) ---
              if (progress < 1.0) _buildMotivationalCard(),
              if (progress == 1.0) _buildCompletedAllCard(),

              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}