import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key});

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  bool isLoading = false;

  // ================= TERMS =================
  Future<void> _showTermsDialog() async {
    bool agreed = false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Premium Terms"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "• Valid for 30 days\n"
                    "• No refund after activation\n"
                    "• 10% discount on 3+ items\n"
                    "• Renewable after expiry",
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: agreed,
                        onChanged: (v) {
                          setDialogState(() => agreed = v ?? false);
                        },
                      ),
                      const Expanded(child: Text("I agree to Terms")),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: agreed
                      ? () {
                          Navigator.pop(context);
                          _activatePremium();
                        }
                      : null,
                  child: const Text("Proceed"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ================= ACTIVATE =================
  Future<void> _activatePremium() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || isLoading) return;

    setState(() => isLoading = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      final now = DateTime.now();
      final expiry = now.add(const Duration(days: 30));

      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        "isPremium": true,
        "premiumStartDate": Timestamp.fromDate(now),
        "premiumExpiryDate": Timestamp.fromDate(expiry),
      }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Premium Activated 🎉")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Activation failed")));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ================= CANCEL =================
  Future<void> _cancelPremium() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Cancel Premium?"),
        content: const Text("No refund will be provided."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await FirebaseFirestore.instance.collection("users").doc(user.uid).update({
      "isPremium": false,
      "premiumStartDate": FieldValue.delete(),
      "premiumExpiryDate": FieldValue.delete(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Premium Cancelled")));
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox();

    return Scaffold(
      appBar: AppBar(title: const Text("WashMate Premium")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>?;

          bool isPremiumActive = false;
          int remainingDays = 0;

          if (data?["isPremium"] == true &&
              data?["premiumExpiryDate"] != null) {
            final expiry = (data!["premiumExpiryDate"] as Timestamp).toDate();

            if (expiry.isAfter(DateTime.now())) {
              isPremiumActive = true;
              remainingDays = expiry.difference(DateTime.now()).inDays;
            }
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.workspace_premium,
                        color: Colors.white,
                        size: 50,
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Premium Benefits",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                const BenefitTile(
                  icon: Icons.shopping_cart_checkout,
                  text: "10% discount on total order value for 3+ items",
                ),

                const BenefitTile(
                  icon: Icons.calendar_month,
                  text: "Valid for 30 days from activation",
                ),

                const BenefitTile(
                  icon: Icons.autorenew,
                  text: "Easy renewal after expiry",
                ),

                const BenefitTile(
                  icon: Icons.block,
                  text: "No refund after activation",
                ),

                const SizedBox(height: 40),

                if (!isPremiumActive)
                  Column(
                    children: [
                      const Text(
                        "₹199 / Month",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: isLoading ? null : _showTermsDialog,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text("Activate Premium"),
                      ),
                    ],
                  ),

                if (isPremiumActive)
                  Column(
                    children: [
                      Text(
                        "Active • $remainingDays days left",
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _cancelPremium,
                        child: const Text("Cancel Premium"),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class BenefitTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const BenefitTile({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(text),
    );
  }
}
