
import 'package:flutter/material.dart';

class DashboardGuardScreen extends StatelessWidget {
  const DashboardGuardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guard Dashboard'),
      ),
      body: const Center(
        child: Text('Welcome to Mera Ghar Guard Dashboard'),
      ),
    );
  }
}
