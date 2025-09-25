import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/product.dart';
import '../widgets/product_editor_sheet.dart';

class BusinessProductsScreen extends StatelessWidget {
  static const route = '/business';
  const BusinessProductsScreen({super.key});

  Future<void> _changeLogo(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final file = File(picked.path);
    final snack = ScaffoldMessenger.of(context);

    try {
      await context.read<AppState>().updateBusinessLogo(file);
      snack.showSnackBar(const SnackBar(content: Text('Logo actualizado')));
      await context.read<AppState>().refreshBusinesses();
    } catch (e) {
      snack.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const bubblePink = Color(0xFFFFA7C4);

    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: surface,
        title: const Text('Administrar productos',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Cambiar logo del negocio',
            icon: const Icon(Icons.photo),
            onPressed: () => _changeLogo(context),
          ),
        ],
      ),
      body: Builder(
        builder: (_) {
          if (app.productsLoading) {
            return const Center(
              child: SizedBox(
                height: 28,
                width: 28,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            );
          }
          if (app.productsError != null) {
            return _StateMessage(
              icon: Icons.wifi_off_rounded,
              title: 'No pudimos cargar tus productos',
              subtitle: app.productsError!,
              actionLabel: 'Reintentar',
              onAction: () => context.read<AppState>().refreshProducts(),
            );
          }
          if (app.products.isEmpty) {
            return const _EmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: app.products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final p = app.products[i];
              return _BusinessProductTile(product: p);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await showModalBottomSheet<bool?>(
            context: context,
            isScrollControlled: true,
            builder: (_) => const ProductEditorSheet(),
          );
          if (saved == true) {
            await context.read<AppState>().refreshProducts();
          }
        },
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Agregar',
            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        backgroundColor: bubblePink,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
      ),
    );
  }
}


class _BusinessProductTile extends StatelessWidget {
  final Product product;
  const _BusinessProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    const petal = Color(0xFFFFE4EC);
    final img = product.images.isNotEmpty ? product.images.first : null;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: img != null
                ? Image.network(
                    img,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 56,
                      height: 56,
                      color: petal,
                      child: const Icon(Icons.image_not_supported_rounded),
                    ),
                  )
                : Container(
                    width: 56,
                    height: 56,
                    color: petal,
                    child: const Icon(Icons.image_rounded),
                  ),
          ),
          title: Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: (product.description == null ||
                  product.description!.isEmpty)
              ? const Text('Sin descripción',
                  style: TextStyle(color: Colors.black54))
              : Text(
                  product.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54),
                ),
          trailing: PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'edit') {
                final updated = await showModalBottomSheet<bool?>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ProductEditorSheet(existing: product),
                );
                if (updated == true) {
                  await context.read<AppState>().refreshProducts();
                }
              } else if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Eliminar producto'),
                    content:
                        Text('¿Seguro que deseas borrar "${product.name}"?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Eliminar'),
                      ),
                    ],
                  ),
                );

                if (ok == true) {
                  try {
                    await context
                        .read<AppState>()
                        .deleteProduct(product.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Producto eliminado')),
                    );
                    await context.read<AppState>().refreshProducts();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('No se pudo eliminar: $e')),
                    );
                  }
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Editar'),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline),
                  title: Text('Eliminar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.inventory_2_outlined,
                size: 56, color: Color(0xFFFFA7C4)),
            SizedBox(height: 10),
            Text('Aún no tienes productos.',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            SizedBox(height: 6),
            Text(
              'Toca “Agregar” para crear tu primer producto ✨',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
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
        const SizedBox(height: 100),
        Icon(icon, size: 56, color: bubblePink),
        const SizedBox(height: 12),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w800)),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54)),
        ],
        const SizedBox(height: 12),
        Center(
            child: OutlinedButton(
                onPressed: onAction, child: Text(actionLabel))),
      ],
    );
  }
}
