import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:template/core/services/dependencies.dart';
import 'package:template/core/utils/request_status.dart';

import '../bloc/product_bloc.dart';

class UpdateProductScreen extends StatefulWidget {
  final int productId;
  final String initialTitle;
  final double initialPrice;

  const UpdateProductScreen({
    super.key,
    required this.productId,
    required this.initialTitle,
    required this.initialPrice,
  });

  @override
  State<UpdateProductScreen> createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _priceController = TextEditingController(text: widget.initialPrice.toString());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final price = double.tryParse(_priceController.text.trim());
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid price')),
      );
      return;
    }

    getIt<ProductBloc>().add(
      UpdateProductEvent(
        id: widget.productId,
        title: _titleController.text.trim(),
        price: price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Product')),
      body: BlocConsumer<ProductBloc, ProductState>(
        bloc: getIt<ProductBloc>(),
        listenWhen: (previous, current) =>
            previous.updateProductStatus != current.updateProductStatus,
        listener: (context, state) {
          if (state.updateProductStatus.isSuccess && state.updatedProduct != null) {
            final product = state.updatedProduct!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Updated: ${product.title} (id: ${product.id})'),
              ),
            );
            Navigator.pop(context, true);
          } else if (state.updateProductStatus.isFailed) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to update product')),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state.updateProductStatus.isLoading;

          return AbsorbPointer(
            absorbing: isLoading,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submit,
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Update Product'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
