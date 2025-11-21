import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String name;
  final String condition;
  final String uid;
  final String? lastSession;
  final String? nextAppointment;

  Patient({
    required this.name,
    required this.condition,
    required this.uid,
    this.lastSession,
    this.nextAppointment,
  });

  factory Patient.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Patient(
      name: data['name'] ?? 'Nome Desconhecido',
      condition: data['condition'] ?? 'Condição Não Informada',
      uid: doc.id,
      lastSession: data['lastSession'],
      nextAppointment: data['nextAppointment'],
    );
  }
}

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  // PALETA DE CORES REFINADA
  final Color _primaryColor = const Color(0xFF2E5BFF);
  final Color _secondaryColor = const Color(0xFF00C389);
  final Color _accentColor = const Color(0xFFFF6B35);
  final Color _textDark = const Color(0xFF1A202C);
  final Color _textLight = const Color(0xFF718096);
  final Color _backgroundColor = const Color(0xFFF7FAFC);
  final Color _cardColor = Colors.white;
  final Color _borderColor = const Color(0xFFE2E8F0);

  final List<Patient> _allPatients = [
    Patient(
      name: 'Ana Silva',
      condition: 'Pós-cirúrgico de joelho',
      uid: 'p1',
      lastSession: '2 dias atrás',
      nextAppointment: 'Amanhã, 14:00',
    ),
    Patient(
      name: 'Gustavo Costa',
      condition: 'Reabilitação ortopédica',
      uid: 'p2',
      lastSession: '5 dias atrás',
      nextAppointment: 'Sexta, 10:30',
    ),
    Patient(
      name: 'Fernanda Gomes',
      condition: 'Dor lombar crônica',
      uid: 'p3',
      lastSession: '1 semana atrás',
      nextAppointment: '15/12, 16:00',
    ),
    Patient(
      name: 'João Mendes',
      condition: 'Reabilitação de ombro',
      uid: 'p4',
      lastSession: '3 dias atrás',
      nextAppointment: 'Amanhã, 11:00',
    ),
    Patient(
      name: 'Mariana Santos',
      condition: 'Fisioterapia desportiva',
      uid: 'p5',
      lastSession: 'Hoje',
      nextAppointment: 'Próxima semana',
    ),
  ];

  List<Patient> _filteredPatients = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredPatients = _allPatients;
    _searchController.addListener(() {
      _filterPatients(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterPatients(String query) {
    final searchLower = query.toLowerCase();
    setState(() {
      _filteredPatients = _allPatients.where((patient) {
        final nameLower = patient.name.toLowerCase();
        final conditionLower = patient.condition.toLowerCase();
        return nameLower.contains(searchLower) || conditionLower.contains(searchLower);
      }).toList();
    });
  }

  IconData _getConditionIcon(String condition) {
    if (condition.toLowerCase().contains('joelho')) return Icons.directions_run;
    if (condition.toLowerCase().contains('ombro')) return Icons.fitness_center;
    if (condition.toLowerCase().contains('lombar')) return Icons.accessible_forward;
    if (condition.toLowerCase().contains('desportiva')) return Icons.sports;
    return Icons.healing;
  }

  Color _getConditionColor(String condition) {
    if (condition.toLowerCase().contains('joelho')) return const Color(0xFF4299E1);
    if (condition.toLowerCase().contains('ombro')) return const Color(0xFFED8936);
    if (condition.toLowerCase().contains('lombar')) return const Color(0xFF9F7AEA);
    if (condition.toLowerCase().contains('desportiva')) return const Color(0xFF38B2AC);
    return _primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            _buildAppBar(),
          ];
        },
        body: _buildContent(),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: _backgroundColor,
      expandedHeight: 160.0,
      floating: true,
      pinned: true,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_primaryColor.withOpacity(0.05), _secondaryColor.withOpacity(0.05)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.medical_services, color: _primaryColor, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Fisio+',
                      style: GoogleFonts.lato(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: _primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Meus Pacientes',
                          style: GoogleFonts.lato(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          '${_allPatients.length} pacientes em tratamento',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _textLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _backgroundColor,
            _backgroundColor.withOpacity(0.8),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildSearchBar(),
            const SizedBox(height: 24),
            _filteredPatients.isEmpty
                ? _buildEmptyState()
                : Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: _filteredPatients.length,
                itemBuilder: (context, index) {
                  final patient = _filteredPatients[index];
                  return _buildPatientCard(patient);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _borderColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.lato(fontSize: 16, color: _textDark, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: 'Buscar paciente...',
          hintStyle: GoogleFonts.lato(color: _textLight),
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            child: Icon(Icons.search_rounded, color: _primaryColor, size: 24),
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear_rounded, color: _textLight),
            onPressed: () {
              _searchController.clear();
              _filterPatients('');
            },
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildPatientCard(Patient patient) {
    final conditionColor = _getConditionColor(patient.condition);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        elevation: 1,
        shadowColor: _borderColor.withOpacity(0.2),
        child: InkWell(
          onTap: () {
            print('Detalhes do Paciente: ${patient.name}');
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: conditionColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getConditionIcon(patient.condition),
                    color: conditionColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.name,
                        style: GoogleFonts.lato(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        patient.condition,
                        style: GoogleFonts.lato(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _textLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (patient.nextAppointment != null)
                        Row(
                          children: [
                            Icon(Icons.calendar_today, size: 14, color: _primaryColor),
                            const SizedBox(width: 6),
                            Text(
                              patient.nextAppointment!,
                              style: GoogleFonts.lato(
                                fontSize: 12,
                                color: _textLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (patient.lastSession != null)
                      Text(
                        patient.lastSession!,
                        style: GoogleFonts.lato(
                          fontSize: 11,
                          color: _textLight,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Icon(Icons.chevron_right_rounded, color: _textLight, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () {
        print('Adicionar Paciente Pressionado');
      },
      backgroundColor: _primaryColor,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Icon(Icons.person_add_alt_1, size: 24),
    );
  }

  Widget _buildEmptyState() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.group_off_outlined, size: 60, color: _textLight),
          ),
          const SizedBox(height: 24),
          Text(
            'Nenhum paciente encontrado',
            style: GoogleFonts.lato(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _searchController.text.isEmpty
                ? 'Comece adicionando seu primeiro paciente'
                : 'Tente ajustar os termos da busca',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(
              fontSize: 16,
              color: _textLight,
            ),
          ),
          const SizedBox(height: 32),
          if (_searchController.text.isEmpty)
            ElevatedButton.icon(
              onPressed: () {
                print('Adicionar Paciente Pressionado');
              },
              icon: const Icon(Icons.person_add_alt_1, size: 20),
              label: Text(
                'Adicionar Primeiro Paciente',
                style: GoogleFonts.lato(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
              ),
            ),
        ],
      ),
    );
  }
}