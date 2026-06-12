import 'package:flutter/material.dart';

class PatientSignupScreen extends StatefulWidget {
  const PatientSignupScreen({super.key});

  @override
  State<PatientSignupScreen> createState() => _PatientSignupScreenState();
}

class _PatientSignupScreenState extends State<PatientSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  String? bloodGroup;

  // Variables to hold form data
  String fullName = '';
  String email = '';
  String phone = '';
  String password = '';

  void handleSignUp() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // TODO: Send data to backend (Firebase/Node.js) here later
      print("Registering Patient: $fullName, $email, $bloodGroup");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Patient Registration Successful! Please login.'),
            backgroundColor: Colors.green
        ),
      );

      // Pop back to the Login Screen after successful registration
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Registration'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.person_add_alt_1, size: 80, color: Colors.red),
                const SizedBox(height: 20),
                const Text(
                  'Create Patient Account',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),

                // Full Name Field
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter your name' : null,
                  onSaved: (value) => fullName = value!,
                ),
                const SizedBox(height: 15),

                // Email Field
                TextFormField(
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
                  validator: (value) => value == null || !value.contains('@') ? 'Enter a valid email' : null,
                  onSaved: (value) => email = value!,
                ),
                const SizedBox(height: 15),

                // Phone Field
                TextFormField(
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
                  validator: (value) => value == null || value.length < 10 ? 'Enter a valid phone number' : null,
                  onSaved: (value) => phone = value!,
                ),
                const SizedBox(height: 15),

                // Blood Group Dropdown
                DropdownButtonFormField<String>(
                  value: bloodGroup,
                  items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']
                      .map((bg) => DropdownMenuItem(value: bg, child: Text(bg))).toList(),
                  onChanged: (value) => setState(() => bloodGroup = value),
                  decoration: const InputDecoration(labelText: 'Blood Group', border: OutlineInputBorder(), prefixIcon: Icon(Icons.bloodtype)),
                  validator: (value) => value == null ? 'Please select a blood group' : null,
                ),
                const SizedBox(height: 15),

                // Password Field
                TextFormField(
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock)),
                  validator: (value) => value == null || value.length < 6 ? 'Password must be at least 6 characters' : null,
                  onSaved: (value) => password = value!,
                ),
                const SizedBox(height: 30),

                // Register Button
                ElevatedButton(
                  onPressed: handleSignUp,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15)
                  ),
                  child: const Text('Register', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}