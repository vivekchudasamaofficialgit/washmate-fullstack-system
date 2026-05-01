import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  // ================= ACTIONS =================

  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'vivek.official743@gmail.com',
      query: 'subject=Support Request - WashMate',
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  Future<void> _launchPhone() async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: '+919313303841',
    );

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _launchMap() async {
    final Uri mapUri = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=Mumbai+Maharashtra");

    if (await canLaunchUrl(mapUri)) {
      await launchUrl(mapUri);
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Contact Us")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            // 🔵 HEADER
            const Center(
              child: Column(
                children: [
                  Icon(Icons.support_agent, size: 60, color: Colors.blue),
                  SizedBox(height: 10),
                  Text(
                    "We’re here to help!",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 📧 EMAIL
            Card(
              child: ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text("Email"),
                subtitle: const Text("vivek.official743@gmail.com"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _launchEmail,
              ),
            ),

            const SizedBox(height: 10),

            // 📞 PHONE
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text("Phone"),
                subtitle: const Text("+91 93133 03841"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _launchPhone,
              ),
            ),

            const SizedBox(height: 10),

            // 📍 ADDRESS
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text("Address"),
                subtitle: const Text(
                  "WashMate Pvt. Ltd.\nPune, Maharashtra, India",
                ),
                trailing: const Icon(Icons.map, size: 18),
                onTap: _launchMap,
              ),
            ),

            const SizedBox(height: 30),

            // 📌 FOOTER
            const Center(
              child: Text(
                "We typically respond within 24 hours",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}