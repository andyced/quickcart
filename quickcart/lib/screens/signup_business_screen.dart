import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'home_screen.dart';

class SignupBusinessScreen extends StatefulWidget {
  const SignupBusinessScreen({super.key});

  @override
  State<SignupBusinessScreen> createState() => _SignupBusinessScreenState();
}

class _SignupBusinessScreenState extends State<SignupBusinessScreen> {
  final _form = GlobalKey<FormState>();
  final _ownerName = TextEditingController();
  final _ownerEmail = TextEditingController();
  final _ownerPhone = TextEditingController();
  final _bizName = TextEditingController();
  final _category = TextEditingController();
  final _address = TextEditingController();

  final _password = TextEditingController();
  bool _obscurePwd = true;

  bool _sending = false;

  @override
  void dispose() {
    _ownerName.dispose();
    _ownerEmail.dispose();
    _ownerPhone.dispose();
    _bizName.dispose();
    _category.dispose();
    _address.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _isStrong(String s) {
    final t = s.trim();
    if (t.length < 8) return false;
    final hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(t);
    return hasSpecial;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await context.read<AppState>().signUpBusiness(
            ownerName: _ownerName.text.trim(),
            ownerEmail: _ownerEmail.text.trim(),
            ownerPhone: _ownerPhone.text.trim().isEmpty ? null : _ownerPhone.text.trim(),
            businessName: _bizName.text.trim(),
            category: _category.text.trim().isEmpty ? null : _category.text.trim(),
            address: _address.text.trim().isEmpty ? null : _address.text.trim(),
            ownerPassword: _password.text.trim(),
          );

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (r) => false,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Negocio creado y sesión iniciada!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const petal = Color(0xFFFFE4EC);
    const bubblePink = Color(0xFFFFA7C4);
    const outline = Color(0xFFE9B7C9);

    InputDecoration _dec({
      required String label,
      IconData? icon,
      String? hint,
      String? helper,
    }) {
      return InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: bubblePink, width: 1.6),
        ),
      );
    }

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: surface,
        title: const Text('Crear perfil – Negocio', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [surface, petal],
          ),
        ),
        child: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.person_outline_rounded),
                          SizedBox(width: 8),
                          Text('Propietario', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _ownerName,
                        textInputAction: TextInputAction.next,
                        decoration: _dec(label: 'Nombre completo', icon: Icons.badge_outlined),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _ownerEmail,
                        textInputAction: TextInputAction.next,
                        decoration: _dec(label: 'Email', icon: Icons.alternate_email_rounded),
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.isEmpty) return 'Requerido';
                          if (!s.contains('@') || !s.contains('.')) return 'Email inválido';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        textInputAction: TextInputAction.next,
                        decoration: _dec(
                          label: 'Contraseña',
                          icon: Icons.key_rounded,
                          helper: 'Mínimo 8 y al menos 1 carácter especial (p. ej. ! @ # \$ %)',
                        ).copyWith(
                          suffixIcon: IconButton(
                            tooltip: _obscurePwd ? 'Mostrar' : 'Ocultar',
                            icon: Icon(_obscurePwd ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                            onPressed: () => setState(() => _obscurePwd = !_obscurePwd),
                          ),
                        ),
                        obscureText: _obscurePwd,
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.isEmpty) return 'Requerida';
                          if (!_isStrong(s)) return 'Debe tener mínimo 8 y 1 carácter especial';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _ownerPhone,
                        textInputAction: TextInputAction.next,
                        decoration: _dec(label: 'Teléfono (opcional)', icon: Icons.phone_rounded),
                        keyboardType: TextInputType.phone,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

  
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.store_mall_directory_outlined),
                          SizedBox(width: 8),
                          Text('Negocio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _bizName,
                        textInputAction: TextInputAction.next,
                        decoration: _dec(label: 'Nombre del negocio', icon: Icons.storefront_rounded),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _category,
                        textInputAction: TextInputAction.next,
                        decoration: _dec(label: 'Categoría (opcional)', icon: Icons.category_rounded),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _address,
                        decoration: _dec(label: 'Dirección (opcional)', icon: Icons.location_on_rounded),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: bubblePink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                ),
                onPressed: _sending ? null : _submit,
                icon: _sending
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.store_rounded, color: Colors.white),
                label: Text(
                  _sending ? 'Creando...' : 'Crear negocio',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
