import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/user.dart';
import 'auth_choice_screen.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  static const route = '/profile';
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const petal = Color(0xFFFFE4EC);
    const bubblePink = Color(0xFFFFA7C4);
    const outline = Color(0xFFE9B7C9);

    final app = context.watch<AppState>();
    final u = app.currentUser;

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: surface,
        title: const Text('Mi perfil', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (u != null)
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              tooltip: 'Editar perfil',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: u == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: outline),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(.03), blurRadius: 16, offset: const Offset(0, 6))],
                    ),
                    child: const ListTile(
                      leading: Icon(Icons.person_outline_rounded),
                      title: Text('Aún no has iniciado sesión', style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('Crea tu perfil o inicia sesión para continuar.'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: bubblePink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    ),
                    icon: const Icon(Icons.person_add_rounded, color: Colors.white),
                    label: const Text('Crear perfil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthChoiceScreen()),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Iniciar sesión'),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: [Colors.white, petal],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(.03), blurRadius: 16, offset: const Offset(0, 6))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: petal,
                            child: const Icon(Icons.person_rounded, color: Color(0xFFE91E63), size: 30),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 2),
                                Text(u.email, style: const TextStyle(color: Colors.black54)),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(u.role == UserRole.business ? 'Negocio' : 'Cliente',
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: outline),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: Text(u.phone ?? 'Sin teléfono'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.location_on_outlined),
                          title: Text(u.address ?? 'Sin dirección'),
                        ),
                        if (u.businessId != null) ...[
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.store_mall_directory_outlined),
                            title: Text('Negocio ID: ${u.businessId}'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: bubblePink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    ),
                    icon: const Icon(Icons.logout_rounded, color: Colors.white),
                    label: const Text('Cerrar sesión', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    onPressed: () async {
                      await context.read<AppState>().signOut();
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
      ),
    );
  }
}
