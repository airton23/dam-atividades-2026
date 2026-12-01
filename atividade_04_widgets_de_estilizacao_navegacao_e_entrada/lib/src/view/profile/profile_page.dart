import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:save_pass/src/controller/sqlite_password_controller.dart';
import 'package:save_pass/src/model/user_profile_model.dart';
import 'package:save_pass/ui/colors.dart';
import 'package:save_pass/ui/components/app_button.dart';
import 'package:save_pass/ui/components/custom_text_field.dart';
import 'package:save_pass/ui/text_styles.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isObscure = true;
  bool _isSaving = false;

  static final RegExp _emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');

  @override
  void initState() {
    super.initState();
    final profile = context.read<SQlitePasswordController>().profile;
    if (profile != null) {
      _usernameController.text = profile.username;
      _emailController.text = profile.email;
      _passwordController.text = profile.password;
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'O nome de usuário é obrigatório';
    }
    if (trimmed.length < 3) {
      return 'O nome deve ter pelo menos 3 caracteres';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'O e-mail é obrigatório';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Informe um e-mail válido';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'A senha é obrigatória';
    }
    if (password.length < 6) {
      return 'A senha deve ter pelo menos 6 caracteres';
    }
    return null;
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final profile = UserProfileModel(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      await context.read<SQlitePasswordController>().saveProfile(profile);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Perfil salvo com sucesso!',
            style: AppTextStyle.bodyText2.copyWith(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryDark,
        ),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Perfil do Usuário'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Nome de usuário', style: AppTextStyle.bodyText1),
                const SizedBox(height: 10),
                CustomTextField(
                  hintText: 'Insira seu nome de usuário',
                  controller: _usernameController,
                  textInputAction: TextInputAction.next,
                  validator: _validateUsername,
                ),
                const SizedBox(height: 20),
                Text('E-mail de recuperação', style: AppTextStyle.bodyText1),
                const SizedBox(height: 10),
                CustomTextField(
                  hintText: 'usuario@email.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 20),
                Text('Senha secreta', style: AppTextStyle.bodyText1),
                const SizedBox(height: 10),
                CustomTextField(
                  hintText: 'Sua senha mestra',
                  obscureText: _isObscure,
                  controller: _passwordController,
                  textInputAction: TextInputAction.done,
                  validator: _validatePassword,
                  suffix: IconButton(
                    icon: Icon(
                      _isObscure ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.gray200,
                    ),
                    onPressed: () {
                      setState(() {
                        _isObscure = !_isObscure;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 32),
                AppButton(
                  onPressed: _saveProfile,
                  text: _isSaving ? 'Salvando...' : 'Salvar Perfil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
