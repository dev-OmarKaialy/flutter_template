import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:template/core/services/dependencies.dart';
import 'package:template/core/utils/request_status.dart';

import '../bloc/product_bloc.dart';
import 'update_product_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final int productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    getIt<ProductBloc>().add(GetProductByIdEvent(id: widget.productId));
    super.initState();
  }

  Future<void> _confirmDelete(int productId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      getIt<ProductBloc>().add(DeleteProductEvent(id: productId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductBloc, ProductState>(
      bloc: getIt<ProductBloc>(),
      listenWhen: (previous, current) =>
          previous.deleteProductStatus != current.deleteProductStatus,
      listener: (context, state) {
        if (state.deleteProductStatus.isSuccess) {
          final title = state.deletedProduct?.title ?? 'Product';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Deleted: $title')),
          );
          Navigator.pop(context);
        } else if (state.deleteProductStatus.isFailed) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete product')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Product Details'),
          actions: [
            BlocBuilder<ProductBloc, ProductState>(
              bloc: getIt<ProductBloc>(),
              builder: (context, state) {
                final product = state.productDetail;
                if (product == null || !state.getProductByIdStatus.isSuccess) {
                  return const SizedBox.shrink();
                }
                final isDeleting = state.deleteProductStatus.isLoading;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: isDeleting
                          ? null
                          : () async {
                              final updated = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => UpdateProductScreen(
                                    productId: product.id,
                                    initialTitle: product.title,
                                    initialPrice: product.price,
                                  ),
                                ),
                              );
                              if (updated == true && mounted) {
                                getIt<ProductBloc>().add(
                                  GetProductByIdEvent(id: widget.productId),
                                );
                              }
                            },
                    ),
                    IconButton(
                      icon: isDeleting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_outline),
                      onPressed: isDeleting ? null : () => _confirmDelete(product.id),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<ProductBloc, ProductState>(
          bloc: getIt<ProductBloc>(),
          builder: (context, state) {
            if (state.getProductByIdStatus.isLoading || state.getProductByIdStatus.isInit) {
              return const Center(child: CircularProgressIndicator());
            } else if (state.getProductByIdStatus.isFailed) {
              return const Center(child: Text('حدث خطأ'));
            }

            final product = state.productDetail;
            if (product == null) {
              return const Center(child: Text('لا توجد بيانات'));
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      product.thumbnail,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: double.infinity,
                        height: 220,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image_not_supported, size: 48),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    product.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.brand.isEmpty
                        ? product.category
                        : '${product.brand} · ${product.category}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E3A5F),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.star, size: 18, color: Colors.amber[700]),
                      const SizedBox(width: 4),
                      Text(product.rating.toStringAsFixed(2)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.availabilityStatus,
                    style: TextStyle(
                      fontSize: 14,
                      color: product.stock > 0 ? Colors.green[700] : Colors.red[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(product.description, style: const TextStyle(fontSize: 14, height: 1.4)),
                  if (product.images.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Images',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: product.images.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              product.images[index],
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 100,
                                height: 100,
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.image_not_supported),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  if (product.reviews.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Reviews',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...product.reviews.map(
                      (review) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(review.reviewerName),
                          subtitle: Text(review.comment),
                          trailing: Text('${review.rating}/5'),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
