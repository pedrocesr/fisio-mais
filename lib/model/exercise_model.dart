import 'package:flutter/material.dart';

class ExerciseModel {
  final String id;
  final String name;
  final String details;
  final Color cardBackground;
  final IconData? cardIcon;

  // Novos campos para a tela de detalhes
  final String description;
  final String instructions;
  final int sets;
  final int repetitions;
  final int restTime; // em segundos
  final String category;
  final String? imageUrl;
  final String? videoUrl;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.details,
    required this.cardBackground,
    this.cardIcon,

    // Novos campos com valores padrão
    this.description = '',
    this.instructions = '',
    this.sets = 0,
    this.repetitions = 0,
    this.restTime = 0,
    this.category = '',
    this.imageUrl,
    this.videoUrl,
  });
}

// Lista de Exercícios Mockados - ATUALIZADA
List<ExerciseModel> todayExercises = [
  ExerciseModel(
    id: '1',
    name: "Flexão de Joelho",
    details: "3 séries de 15 repetições • Pós-cirurgia",
    cardBackground: Color(0xFFE8F5E9),
    cardIcon: Icons.accessibility_new,
    description: "Exercício para fortalecimento dos joelhos",
    instructions: "Deite-se de costas com os joelhos dobrados e os pés apoiados no chão. Contraia os músculos do abdômen e glúteos e levante lentamente o quadril do chão, formando uma linha reta dos ombros aos joelhos. Mantenha a posição por 3 segundos e retorne à posição inicial.",
    sets: 3,
    repetitions: 15,
    restTime: 30,
    category: "Pós-cirurgia",
    imageUrl: "assets/images/joelho.jpg",
    videoUrl: "https://youtu.be/p40Ky9LMgG0",
  ),
  ExerciseModel(
    id: '2',
    name: "Elevação de Calcanhar",
    details: "4 séries de 12 repetições • Foco em tornozelo",
    cardBackground: Color(0xFFE3F2FD),
    cardIcon: Icons.directions_walk,
    description: "Exercício para fortalecimento do tornozelo",
    instructions: "Fique em pé com os pés na largura dos ombros. Levante lentamente os calcanhares, ficando na ponta dos pés. Mantenha a posição por 2 segundos e retorne lentamente à posição inicial.",
    sets: 4,
    repetitions: 12,
    restTime: 30,
    category: "Foco em tornozelo",
    imageUrl: "assets/images/calcanhar.jpg",
    videoUrl: "https://youtu.be/CmD6UwfIuoE",
  ),
  ExerciseModel(
    id: '3',
    name: "Alongamento da Coluna",
    details: "2 minutos de duração • Relaxamento",
    cardBackground: Color(0xFFFFF3E0),
    cardIcon: Icons.self_improvement,
    description: "Exercício para alongamento e relaxamento da coluna",
    instructions: "Sente-se no chão com as pernas estendidas. Lentamente, incline o tronco para frente, tentando alcançar os pés. Mantenha a posição por 20-30 segundos e retorne lentamente.",
    sets: 1,
    repetitions: 1,
    restTime: 0,
    category: "Relaxamento",
    imageUrl: "assets/images/coluna.jpg",
    videoUrl: "https://youtu.be/QEzj6OMR3t8",
  ),
  ExerciseModel(
    id: '4',
    name: "Fortalecimento do Manguito",
    details: "3 séries de 10 com elástico • Ombro",
    cardBackground: Color(0xFFFBEBFD),
    cardIcon: Icons.fitness_center,
    description: "Exercício para fortalecimento do manguito rotador",
    instructions: "Segure um elástico com as duas mãos. Mantenha os cotovelos dobrados a 90 graus e afaste as mãos lentamente. Retorne à posição inicial de forma controlada.",
    sets: 3,
    repetitions: 10,
    restTime: 45,
    category: "Ombro",
    imageUrl: "assets/images/manguito.jpg",
    videoUrl: "https://youtube.com/shorts/NroSelEW-Zg",
  ),
];