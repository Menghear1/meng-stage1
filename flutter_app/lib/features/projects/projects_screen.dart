import 'package:flutter/material.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('គម្រោងរបស់ខ្ញុំ')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.video_library_outlined, size: 56, color: Colors.white54),
            SizedBox(height: 12),
            Text('មិនទាន់មានគម្រោងទេ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text(
              'គម្រោងដែលអ្នកបង្កើតនឹងបង្ហាញនៅទីនេះ។',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ]),
        ),
      ),
    );
  }
}
