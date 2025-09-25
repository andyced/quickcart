import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../models/product.dart';

class ProductEditorSheet extends StatefulWidget {
  final Product? existing;
  const ProductEditorSheet({super.key, this.existing});

  @override
  State<ProductEditorSheet> createState() => _ProductEditorSheetState();
}

class _ProductEditorSheetState extends State<ProductEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();


  final List<String> _images = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    if (p != null) {
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description ?? '';
      _priceCtrl.text = p.price.toString();
   _images.addAll(
  p.images.isNotEmpty
      ? p.images.where((u) => u.trim().isNotEmpty)
      : ((p.imageUrl ?? '').trim().isNotEmpty ? [(p.imageUrl ?? '').trim()] : const <String>[]),);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _saving = true);
    try {
      final url = await context.read<AppState>().uploadImage(File(picked.path));
      if (!mounted) return;
      setState(() => _images.add(url));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Imagen subida')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo subir la imagen: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final app = context.read<AppState>();
    final name = _nameCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final price = double.parse(_priceCtrl.text.replaceAll(',', '.'));

    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        await app.createProduct(
          name: name,
          price: price,
          description: desc.isEmpty ? null : desc,
          images: List<String>.from(_images),
        );
      } else {
        await app.updateProduct(
          id: widget.existing!.id,
          name: name,
          price: price,
          description: desc.isEmpty ? null : desc,
          images: List<String>.from(_images),
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error guardando: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const bubblePink = Color(0xFFFFA7C4);
    const outline = Color(0xFFE9B7C9);
    const petal = Color(0xFFFFE4EC);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 18,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: AbsorbPointer(
              absorbing: _saving,
              child: Opacity(
                opacity: _saving ? 0.85 : 1,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            widget.existing == null ? 'Nuevo producto' : 'Editar producto',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const Spacer(),
                          if (_saving)
                            const SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2.2, color: bubblePink),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nombre',
                          prefixIcon: Icon(Icons.local_mall_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _descCtrl,
                        textInputAction: TextInputAction.next,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Precio',
                          prefixIcon: Icon(Icons.attach_money_rounded),
                        ),
                        validator: (v) {
                          final s = v?.replaceAll(',', '.') ?? '';
                          final d = double.tryParse(s);
                          if (d == null || d <= 0) return 'Precio inválido';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text('Fotos', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (int i = 0; i < _images.length; i++)
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    color: petal,
                                    child: Image.network(
                                      _images[i],
                                      height: 88,
                                      width: 88,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const SizedBox(
                                        height: 88, width: 88,
                                        child: Icon(Icons.image_not_supported_rounded),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: -8,
                                  top: -8,
                                  child: Material(
                                    color: Colors.white,
                                    shape: const CircleBorder(),
                                    elevation: 2,
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () => setState(() => _images.removeAt(i)),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(Icons.close_rounded, size: 16),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          OutlinedButton.icon(
                            onPressed: _saving ? null : _pickAndUpload,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.black87,
                              side: const BorderSide(color: outline),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              backgroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.photo_camera_back_outlined),
                            label: const Text('Agregar foto'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),
                      Row(
                        children: [
                          OutlinedButton(
                            onPressed: _saving ? null : () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: outline),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              backgroundColor: Colors.white,
                            ),
                            child: const Text('Cancelar'),
                          ),
                          const Spacer(),
                          FilledButton(
                            onPressed: _saving ? null : _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: bubblePink,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              textStyle: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            child: Text(widget.existing == null ? 'Crear' : 'Guardar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
