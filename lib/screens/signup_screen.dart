import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Controllers to capture user input
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _parentNameController = TextEditingController();
  final TextEditingController _childNameController = TextEditingController();
  final TextEditingController _childAgeController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _parentNameController.dispose();
    _childNameController.dispose();
    _childAgeController.dispose();
    super.dispose();
  }

  // Method to handle the sign up process
  void _signUpUser() async {
    // 1. Basic input validation
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty || 
        _parentNameController.text.isEmpty || _childNameController.text.isEmpty || 
        _childAgeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields!')),
      );
      return;
    }

    // 2. Show loading spinner
    setState(() {
      _isLoading = true;
    });

    // 3. Call the AuthService to talk to Firebase
    String result = await AuthService().signUpUser(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      parentName: _parentNameController.text.trim(),
      childName: _childNameController.text.trim(),
      childAge: int.parse(_childAgeController.text.trim()),
    );

    // 4. Hide loading spinner
    setState(() {
      _isLoading = false;
    });

    // 5. Handle the result
    if (result == "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created successfully!')),
      );
      // Optional: Navigate to home screen or go back to login
      Navigator.pop(context); 
    } else {
      // Show error message from Firebase
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.orange),
          onPressed: () => Navigator.pop(context), // Go back to login
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Join BrightStart',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 30),

                // Parent Name Field
                _buildTextField(_parentNameController, 'Parent Name', Icons.person_outline),
                const SizedBox(height: 16),
                
                // Child Name Field
                _buildTextField(_childNameController, 'Child Name', Icons.child_care),
                const SizedBox(height: 16),
                
                // Child Age Field
                _buildTextField(_childAgeController, 'Child Age', Icons.cake, isNumber: true),
                const SizedBox(height: 16),

                // Email Field
                _buildTextField(_emailController, 'Email Address', Icons.email_outlined),
                const SizedBox(height: 16),

                // Password Field
                _buildTextField(_passwordController, 'Password', Icons.lock_outline, isPassword: true),
                const SizedBox(height: 30),

                // Sign Up Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _signUpUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Create Account',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A helper method to make our code cleaner since we have many TextFields
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isPassword = false, bool isNumber = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}