import 'package:flutter/material.dart';
import 'sos_emergency_screen.dart';

// --- Models ---
class CrisisContact {
  final String title;
  final String description;
  final String contactValue;
  final String category; // "Mental Health", "Maternal", "Hotline"
  final bool isSMS;

  const CrisisContact({
    required this.title,
    required this.description,
    required this.contactValue,
    required this.category,
    this.isSMS = false,
  });
}

class PersonalContact {
  final String id;
  final String name;
  final String relationship;
  final String phoneNumber;

  const PersonalContact({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phoneNumber,
  });
}

/// All crisis and emergency contact triggers now display the unified
/// transparent meadow helplines screen with zero mountains and visible nature background.
class CrisisContactsScreen extends StatelessWidget {
  const CrisisContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SosEmergencyScreen();
  }
}
