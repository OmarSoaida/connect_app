import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  String? _emailError;
  String? _usernameError;
  String? _passwordError;

  void _register() {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirm = confirmController.text;

    if (password != confirm) {
      setState(() {
        _passwordError = 'Passwords do not match';
      });
      return;
    } else {
      setState(() {
        _passwordError = null;
      });
    }

    context.read<AuthCubit>().register(email, password, username);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess) {
              setState(() {
                _emailError = null;
                _usernameError = null;
                _passwordError = null;
              });
              Navigator.pushReplacementNamed(context, '/login');
            } else if (state is AuthFailure) {
              setState(() {
                _emailError = null;
                _usernameError = null;
                _passwordError = null;

                final msg = state.message.toLowerCase();
                if (msg.contains('username')) {
                  _usernameError = state.message;
                } else if (msg.contains('email')) {
                  _emailError = state.message;
                } else if (msg.contains('password')) {
                  _passwordError = state.message;
                } else {
                  _emailError = state.message; // fallback
                }
              });
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    errorText: _emailError,
                  ),
                ),
                TextField(
                  controller: usernameController,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    errorText: _usernameError,
                  ),
                ),
                TextField(
                  controller: passwordController,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    errorText: _passwordError,
                  ),
                  obscureText: true,
                ),
                TextField(
                  controller: confirmController,
                  decoration:
                      const InputDecoration(labelText: 'Confirm Password'),
                  obscureText: true,
                ),
                const SizedBox(height: 20),
                if (state is AuthLoading)
                  const CircularProgressIndicator()
                else
                  ElevatedButton(
                    onPressed: _register,
                    child: const Text('Register'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
