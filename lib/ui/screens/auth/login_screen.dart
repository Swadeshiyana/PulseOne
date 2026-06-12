import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 1. Create a global key that uniquely identifies the Form widget
  final _formKey = GlobalKey<FormState>();

  String selectedRole = 'Patient';

  // Variables to hold the typed text
  String email = '';
  String password = '';

  void handleLogin() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Since it's mock data, any email with an '@' and a 6+ char password will pass.
      print("Mock Login Success: Role - $selectedRole, Email - $email");

      if (selectedRole == 'Patient') {
        // THIS IS THE MAGIC LINE - It removes the login screen and pushes the dashboard
        Navigator.pushReplacementNamed(context, '/patient_home');
      } else {
        // A temporary pop-up for Driver and Hospital until we build them
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$selectedRole Dashboard is under construction!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView( // Added so the keyboard doesn't cover the button
          padding: const EdgeInsets.all(20.0),
          // 3. Wrap everything in a Form widget
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                const Icon(Icons.emergency, size: 80, color: Colors.red),
                const SizedBox(height: 20),
                const Text('Emergency Booking System',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),

                const Icon(Icons.favorite, size: 80, color: Colors.red), // Changed to a heartbeat-style icon
                const SizedBox(height: 20),
                const Text('Welcome to PulseOne', // Updated brand text
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text('Emergency Booking & Healthcare',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),

// ... rest of the login form ...
                const SizedBox(height: 40),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  items: ['Patient', 'Driver/Cab', 'Hospital']
                      .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                      .toList(),
                  onChanged: (value) => setState(() => selectedRole = value!),
                  decoration: const InputDecoration(labelText: 'Select Role', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 20),

                // 4. Update TextFormField to include validators
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email address';
                    }
                    return null; // Null means valid
                  },
                  onSaved: (value) => email = value!,
                ),
                const SizedBox(height: 15),

                TextFormField(
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock)),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                  onSaved: (value) => password = value!,
                ),
                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: handleLogin,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50)
                  ),
                  child: const Text('Login', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}