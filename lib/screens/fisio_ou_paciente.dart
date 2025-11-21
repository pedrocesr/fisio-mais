import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fisio_mais_app/globals.dart';
import 'package:fisio_mais_app/screens/doctor/main_page_doctor.dart';
import 'package:fisio_mais_app/screens/patient/main_page_patient.dart';

class DoctorOrPatient extends StatefulWidget {
  const DoctorOrPatient({Key? key}) : super(key: key);

  @override
  State<DoctorOrPatient> createState() => _DoctorOrPatientState();
}

class _DoctorOrPatientState extends State<DoctorOrPatient> {
  bool _isLoading = true;

  void _setUser() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (snap.exists) {
        var basicInfo = snap.data() as Map<String, dynamic>;
        isDoctor = basicInfo['type'] == 'doctor';
        print('isDoctor: $isDoctor');
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _setUser();
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Scaffold(body: Center(child: CircularProgressIndicator()))
        : isDoctor
        ? const MainPageDoctor() // CORREÇÃO: Usar MainPageDoctor para doutores
        : const MainPagePatient(); // MainPagePatient para pacientes
  }
}