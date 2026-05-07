import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../providers/product_provider.dart';
import '../../models/product_model.dart';
import 'product_form_screen.dart';
import '../../core/api_service.dart';

class ProductGridScreen extends StatefulWidget {
  const ProductGridScreen({super.key});

  @override
  State<ProductGridScreen> createState() => _ProductGridScreenState();
}

class _ProductGridScreenState extends State<ProductGridScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        Provider.of<ProductProvider>(context, listen: false).fetchProducts();
                      },
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  onChanged: (value) {
                    Provider.of<ProductProvider>(context, listen: false).fetchProducts(searchText: value);
                  },
                ),
              ),
            ],
          ),
        ),
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal));
                }
                if (provider.products.isEmpty) {
                  return const Center(child: Text('No products found', style: TextStyle(color: AppTheme.textGrey)));
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: provider.products.length,
                  itemBuilder: (context, index) {
                    final product = provider.products[index];
                    return _ProductCard(product: product);
                  },
                );
              },
            ),
          ),
        ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    String? imageUrl;
    if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
      if (product.imageUrl!.startsWith('http')) {
        imageUrl = product.imageUrl;
      } else {
        imageUrl = '${ApiService.baseUrl}/${product.imageUrl}';
      }
    }

    final hasPrice = product.price != null && product.price! > 0;
    final hasStock = (product.stockQuantity ?? 0) > 0;

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(product: product))),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceGrey,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: Hero(
                      tag: 'product-${product.id ?? product.productId}',
                      child: imageUrl != null
                          ? Image.network(
                              imageUrl,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: Colors.black26,
                                child: const Center(child: Icon(Icons.broken_image_outlined, size: 32, color: AppTheme.textGrey)),
                              ),
                            )
                          : Container(
                              color: Colors.black26,
                              child: const Center(child: Icon(Icons.inventory_2_outlined, size: 32, color: AppTheme.textGrey)),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Text(
                        'Qty: ${product.stockQuantity ?? 0}',
                        style: TextStyle(
                          color: hasStock ? AppTheme.primaryTeal : AppTheme.errorRed,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: GoogleFonts.outfit(color: AppTheme.textWhite, fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product.sku,
                        style: const TextStyle(color: AppTheme.textGrey, fontSize: 11, letterSpacing: 0.5),
                        maxLines: 1,
                      ),
                      if (product.expiryDate != null)
                        Text(
                          'Exp: ${product.expiryDate!.day}/${product.expiryDate!.month}/${product.expiryDate!.year.toString().substring(2)}',
                          style: TextStyle(
                            color: product.expiryDate!.isBefore(DateTime.now()) ? AppTheme.errorRed : AppTheme.textGrey,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('SALE PRICE', style: TextStyle(color: AppTheme.textGrey, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          const SizedBox(height: 2),
                          Text(
                            hasPrice ? product.price!.toStringAsFixed(2) : '---',
                            style: GoogleFonts.outfit(
                              color: hasPrice ? AppTheme.successGreen : AppTheme.textGrey,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.chevron_right, color: AppTheme.textGrey, size: 16),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
