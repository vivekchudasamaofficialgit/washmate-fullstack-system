import 'package:flutter/material.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("About WashMate")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            // 🔵 APP LOGO / ICON
            Center(
              child: Column(
                children: const [
                  Icon(
                    Icons.local_laundry_service,
                    size: 70,
                    color: Colors.blue,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "WashMate",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 🧼 DESCRIPTION
            const Text(
              "Welcome to WashMate 👕",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "WashMate is a smart laundry service platform designed to simplify your daily routine. "
                  "We offer washing, ironing, dry cleaning, and doorstep pickup & delivery with ease.",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            // 🎯 MISSION
            const Text(
              "Our Mission",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "To provide fast, reliable, and affordable laundry services while ensuring convenience and quality for every user.",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            // 👨‍💻 DEVELOPER INFO (IMPORTANT FOR INTERNSHIP)
            const Text(
              "Developed By",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const ListTile(
              leading: Icon(Icons.person),
              title: Text("Vivek Chudasama"),
              subtitle: Text("Flutter Developer"),
            ),

            const SizedBox(height: 20),

            // 📦 VERSION
            const Center(
              child: Text(
                "Version 1.0.0",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}