import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../providers/product_provider.dart';
import '../../providers/transaction_provider.dart';

class SellFormScreen extends StatefulWidget {
  const SellFormScreen({super.key});

  @override
  State<SellFormScreen> createState() => _SellFormScreenState();
}

class _SellFormScreenState extends State<SellFormScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedProductId;
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProductId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a product'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final int? qty = int.tryParse(_quantityController.text.trim());
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final txProvider = Provider.of<TransactionProvider>(context, listen: false);
      final error = await txProvider.sell(
        _selectedProductId!,
        qty,
        _descriptionController.text.trim(),
      );

      if (mounted) {
        setState(() => _isSubmitting = false);

        if (error == null) {

          await Provider.of<ProductProvider>(context, listen: false).fetchProducts();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Sale Recorded Successfully'),
              backgroundColor: AppTheme.primaryTeal,
            ),
          );
          // Clear form for next entry
          if (mounted) {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              setState(() {
                _selectedProductId = null;
                _quantityController.clear();
                _descriptionController.clear();
              });
            }
          }
        } else {

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: Colors.redAccent,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {

      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unexpected error: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('ITEM SELECTION'),
                  const SizedBox(height: 16),

                  Consumer<ProductProvider>(
                    builder: (context, prodProvider, child) {
                      if (prodProvider.isLoading) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(color: AppTheme.primaryTeal, strokeWidth: 2),
                        ));
                      }

                      final sellableProducts = prodProvider.products
                          .where((p) => (p.stockQuantity ?? 0) > 0 && (p.price ?? 0) > 0)
                          .toList();

                      if (sellableProducts.isEmpty && !prodProvider.isLoading) {
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.orange.withOpacity(0.1)),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.inventory_2_outlined, color: Colors.orange, size: 32),
                              SizedBox(height: 12),
                              Text(
                                'No available stock for sale. Please add inventory first.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.textGrey, fontSize: 13, height: 1.4),
                              ),
                            ],
                          ),
                        );
                      }

                      return DropdownButtonFormField<int>(
                        value: _selectedProductId,
                        decoration: const InputDecoration(
                          labelText: 'Select Product',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                        dropdownColor: AppTheme.surfaceGrey,
                        isExpanded: true,
                        items: sellableProducts.map((p) => DropdownMenuItem(
                          value: p.id ?? p.productId,
                          child: Text(
                            '${p.name}  ·  Qty: ${p.stockQuantity}  ·  Price: ${p.price?.toStringAsFixed(2) ?? "0.00"}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
                          ),
                        )).toList(),
                        onChanged: (value) => setState(() => _selectedProductId = value),
                        validator: (value) => value == null ? 'Required' : null,
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  _buildSectionHeader('SALE INFORMATION'),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Sale Quantity',
                      prefixIcon: Icon(Icons.calculate_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Required';
                      final n = int.tryParse(value);
                      if (n == null || n <= 0) return 'Invalid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Customer Info / Notes',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 48),

                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryTeal,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                        : const Text('Confirm Sale'),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        color: AppTheme.primaryTeal,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }
}
