import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/database/app_database.dart';
import '../../data/repositories/product_repository.dart';

class DbTestScreen extends ConsumerStatefulWidget {
  const DbTestScreen({super.key});

  @override
  ConsumerState<DbTestScreen> createState() => _DbTestScreenState();
}

class _DbTestScreenState extends ConsumerState<DbTestScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _addProduct() async {
    final name = _nameController.text.trim();
    final price = int.tryParse(_priceController.text.trim());
    if (name.isEmpty || price == null) return;

    await ref.read(productRepositoryProvider).insert(
          branchId: 1,
          name: name,
          price: price,
        );

    _nameController.clear();
    _priceController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final productRepository = ref.watch(productRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('DB Test')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama produk'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _addProduct,
              child: const Text('Tambah Produk Test'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<List<Product>>(
                stream: productRepository.watchAll(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snapshot.data!;
                  if (items.isEmpty) {
                    return const Center(child: Text('Belum ada produk'));
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final product = items[index];
                      return ListTile(
                        title: Text(product.name),
                        subtitle: Text(formatRupiah(product.price)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => ref
                              .read(productRepositoryProvider)
                              .softDelete(product.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
