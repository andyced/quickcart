import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/business.dart';
import 'home_screen.dart';

class StoreSelectScreen extends StatefulWidget {
  static const route = '/stores';
  const StoreSelectScreen({super.key});

  @override
  State<StoreSelectScreen> createState() => _StoreSelectScreenState();
}

class _StoreSelectScreenState extends State<StoreSelectScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshBusinesses();
    });
  }

  @override
  Widget build(BuildContext context) {
    const bubblePink = Color(0xFFFFA7C4);
    const petal = Color(0xFFFFE4EC);
    const surface = Color(0xFFFFF7FA);

    final app = context.watch<AppState>();
    final businesses = app.businesses;

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: surface,
        title: const Text(
          'Elige tu tienda',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: RefreshIndicator(
        color: bubblePink,
        onRefresh: () async => app.refreshBusinesses(),
        child: Builder(
          builder: (_) {
            if (app.businessesLoading) {
              return const Center(
                child: SizedBox(
                  height: 28, width: 28,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              );
            }

            if (app.businessesError != null) {
              return _StateMessage(
                icon: Icons.wifi_off_rounded,
                title: 'Error cargando tiendas',
                subtitle: app.businessesError!,
                actionLabel: 'Reintentar',
                onAction: () => context.read<AppState>().refreshBusinesses(),
              );
            }

            if (businesses.isEmpty) {
              return _StateMessage(
                icon: Icons.store_mall_directory_rounded,
                title: 'No hay tiendas disponibles',
                subtitle: 'Desliza hacia abajo para actualizar.',
                actionLabel: 'Actualizar',
                onAction: () => context.read<AppState>().refreshBusinesses(),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _SearchPill(
                  hint: 'Buscar tiendas…',
                  onChanged: (q) {
                    
                  },
                ),
                const SizedBox(height: 12),

                ...List.generate(businesses.length, (i) {
                  final b = businesses[i];
                  return _StoreCard(
                    business: b,
                    onTap: () async {
                      await context.read<AppState>().selectStoreAndLoad(
                            id: b.id, name: b.name,
                          );
                      if (!mounted) return;
                      Navigator.pushReplacementNamed(context, HomeScreen.route);
                    },
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}


class _SearchPill extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  const _SearchPill({required this.hint, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: IconButton(
          onPressed: () {}, icon: const Icon(Icons.tune_rounded),
          tooltip: 'Filtros',
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Color(0xFFE9B7C9)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Color(0xFFE9B7C9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Color(0xFFFFA7C4), width: 1.6),
        ),
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  final Business business;
  final VoidCallback onTap;
  const _StoreCard({required this.business, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const outline = Color(0xFFE9B7C9);
    const bubblePink = Color(0xFFFFA7C4);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFFFFE4EC),
                child: const Icon(Icons.storefront_rounded, color: bubblePink, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      business.category ?? 'Tienda',
                      style: const TextStyle(color: Colors.black54, fontSize: 13.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: outline),
                ),
                child: Row(
                  children: const [
                    Text('Ver', style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String actionLabel;
  final VoidCallback onAction;
  const _StateMessage({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    const bubblePink = Color(0xFFFFA7C4);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Icon(icon, size: 56, color: bubblePink),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54)),
        ],
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ),
      ],
    );
  }
}
