import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../model/exercise_model.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final ExerciseModel exercise;

  const ExerciseDetailScreen({Key? key, required this.exercise}) : super(key: key);

  // Cores de referência para o novo layout
  final Color _primaryColor = const Color(0xFF2E5BFF); // Azul principal
  final Color _darkAppBar = const Color(0xFF4D479D); // Azul Escuro do AppBar
  final Color _infoBackground = const Color(0xFFF0F5FF); // Fundo azul suave para Info
  final Color _titleColor = const Color(0xFF2D3748); // Título escuro
  final Color _greenButton = const Color(0xFF00C389); // Botão Concluir verde

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          exercise.name,
          // Garante que o texto do appbar fique no canto (não centralizado)
          textAlign: TextAlign.left,
          style: GoogleFonts.lato(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: _darkAppBar, // AppBar Azul Escuro
        elevation: 0,
        // Ícone de voltar na cor branca
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagem ou Vídeo do Exercício (Container Branco/Claro)
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white, // Fundo branco
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    exercise.cardIcon ?? Icons.fitness_center,
                    size: 80,
                    color: _primaryColor, // Ícone na cor primária
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Imagem ou Vídeo do Exercício',
                    style: GoogleFonts.lato(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Título
            Text(
              exercise.name,
              style: GoogleFonts.lato(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _darkAppBar, // Título na cor do AppBar
              ),
            ),
            const SizedBox(height: 8),

            // Descrição
            Text(
              exercise.description.isNotEmpty
                  ? exercise.description
                  : 'Exercício para fortalecimento ou reabilitação.',
              style: GoogleFonts.lato(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 24),

            // Informações do Exercício (Card Azul Suave)
            _buildExerciseInfo(),
            const SizedBox(height: 24),

            // Instruções Título
            Text(
              'Instruções:',
              style: GoogleFonts.lato(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _titleColor,
              ),
            ),
            const SizedBox(height: 12),

            // Texto das Instruções
            Text(
              exercise.instructions.isNotEmpty
                  ? exercise.instructions
                  : 'Siga as orientações do seu fisioterapeuta para realizar este exercício corretamente.',
              style: GoogleFonts.lato(
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // Botão Concluir
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  _showCompletionDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _greenButton, // Botão verde
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  'Concluir Exercício',
                  style: GoogleFonts.lato(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Refatorado para usar as novas cores e estilo
  Widget _buildExerciseInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _infoBackground, // Fundo azul suave
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoItem('Séries', '${exercise.sets}'),
          _buildInfoItem('Repetições', '${exercise.repetitions}'),
          _buildInfoItem('Descanso', '${exercise.restTime}s'),
        ],
      ),
    );
  }

  // Refatorado para usar as novas cores e estilo
  Widget _buildInfoItem(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.lato(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _primaryColor, // Valor na cor primária (Azul)
          ),
        ),
        Text(
          title,
          style: GoogleFonts.lato(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  void _showCompletionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Exercício Concluído!',
            style: GoogleFonts.lato(
              fontWeight: FontWeight.bold,
              color: _greenButton, // Título verde
            ),
          ),
          content: Text(
            'Parabéns! Você completou ${exercise.name}.',
            style: GoogleFonts.lato(),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Fecha o dialog
                Navigator.pop(context); // Volta para a lista
              },
              child: Text(
                'OK',
                style: GoogleFonts.lato(
                  color: _darkAppBar, // Botão OK na cor do AppBar
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}