import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../utils/constants.dart';
import '../utils/image_resolver.dart';

/// Halaman edit barang milik sendiri (§3.5).
class EditProductScreen extends StatefulWidget {
  final String productId;

  const EditProductScreen({super.key, required this.productId});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _imageUrlController;

  Product? _original;
  late String _selectedCategory;
  late String _selectedCondition;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _original = context.read<ProductProvider>().findById(widget.productId);
    final p = _original;
    _nameController = TextEditingController(text: p?.name ?? '');
    _priceController = TextEditingController(text: p?.price.toString() ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _locationController = TextEditingController(text: p?.location ?? '');
    _whatsappController = TextEditingController(text: p?.whatsapp ?? '');
    _imageUrlController = TextEditingController(text: p?.imageUrl ?? '');

    _selectedCategory = productCategories.contains(p?.category)
        ? p!.category
        : productCategories.first;
    _selectedCondition =
        conditions.contains(p?.condition) ? p!.condition : defaultCondition;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _whatsappController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final original = _original;
    if (original == null) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    try {
      final price = int.tryParse(_priceController.text.trim()) ?? 0;
      final updated = original.copyWith(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        price: price,
        condition: _selectedCondition,
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
      );
      await context.read<ProductProvider>().updateProduct(updated);
      if (!mounted) return;
      context.pop();
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_original == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Barang')),
        body: const Center(child: Text('Barang tidak ditemukan')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Barang')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama Barang'),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama barang wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: productCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedCategory = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Harga (Rp)'),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final parsed = int.tryParse((v ?? '').trim());
                if (parsed == null || parsed <= 0) {
                  return 'Harga harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Kondisi',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: conditions.map((condition) {
                return FilterChip(
                  label: Text(condition),
                  selected: _selectedCondition == condition,
                  onSelected: (_) =>
                      setState(() => _selectedCondition = condition),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
              maxLines: 3,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Deskripsi wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Lokasi'),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Lokasi wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _whatsappController,
              decoration: const InputDecoration(labelText: 'Nomor WhatsApp'),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final trimmed = (v ?? '').trim();
                if (trimmed.isEmpty || trimmed.length < 8) {
                  return 'Nomor WhatsApp tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'URL Gambar (opsional)',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: productImage(_imageUrlController.text),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}
