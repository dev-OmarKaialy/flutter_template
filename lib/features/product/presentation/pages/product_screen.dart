import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:template/core/extensions/context_extensions.dart';
import 'package:template/core/services/dependencies.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/asmaa_allah/presentation/pages/asmaa_allah_screen.dart';
import 'package:template/features/counter/presentation/pages/tasbih_screen.dart';

import '../bloc/product_bloc.dart';
import 'add_product_screen.dart';
import 'product_details_screen.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    getIt<ProductBloc>().add(GetProductsEvent());
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    getIt<ProductBloc>().add(SearchProductsEvent(query: query));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 120),
            ListTile(
              tileColor: Colors.transparent,
              leading: Icon(Icons.shopping_bag, color: context.theme.colorScheme.onPrimary),
              title: Text(
                'Products',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.theme.colorScheme.onPrimary,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              tileColor: Colors.transparent,
              leading: Icon(Icons.format_list_bulleted, color: context.theme.colorScheme.onPrimary),
              title: Text(
                'أسماء الله الحسنى',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.theme.colorScheme.onPrimary,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const AsmaaAllahScreen()),
                );
              },
            ),
            ListTile(
              tileColor: Colors.transparent,
              leading: Icon(Icons.repeat, color: context.theme.colorScheme.onPrimary),
              title: Text(
                'المسبحة',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.theme.colorScheme.onPrimary,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const TasbihScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products (e.g. phone)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    getIt<ProductBloc>().add(GetProductsEvent());
                  },
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              ),
              onSubmitted: _onSearch,
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              bloc: getIt<ProductBloc>(),
              builder: (context, state) {
                if (state.getProductsStatus.isLoading || state.getProductsStatus.isInit) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state.getProductsStatus.isFailed) {
                  return const Center(child: Text('حدث خطأ'));
                } else if (state.products.isEmpty) {
                  return const Center(child: Text('لا توجد بيانات'));
                }

                final products = state.products;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailsScreen(productId: product.id),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  product.thumbnail,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    width: 72,
                                    height: 72,
                                    color: Colors.grey.shade200,
                                    child: const Icon(Icons.image_not_supported),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      product.category,
                                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${product.price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E3A5F),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
