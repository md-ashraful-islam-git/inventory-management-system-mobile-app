import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../providers/product_provider.dart';
import '../../providers/supplier_provider.dart';
import '../../providers/transaction_provider.dart';

class PurchaseFormScreen extends StatefulWidget {
  const PurchaseFormScreen({super.key});

  @override
  State<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedProductId;
  int? _selectedSupplierId;
  final _quantityController = TextEditingController();
  final _newPriceController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
      Provider.of<SupplierProvider>(context, listen: false).fetchSuppliers();
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _newPriceController.dispose();
    _purchasePriceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProductId == null || _selectedSupplierId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both a product and a supplier'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final double? newPrice = double.tryParse(_newPriceController.text.trim());
    final double? purchasePrice = double.tryParse(_purchasePriceController.text.trim());

    if (newPrice == null || newPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid selling price greater than 0'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (purchasePrice == null || purchasePrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid cost price greater than 0'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final txProvider = Provider.of<TransactionProvider>(context, listen: false);
      final error = await txProvider.purchase(
        _selectedProductId!,
        _selectedSupplierId!,
        int.parse(_quantityController.text.trim()),
        _descriptionController.text.trim(),
        newPrice,
        purchasePrice,
      );

      if (mounted) {
        setState(() => _isSubmitting = false);
        if (error == null) {
          // Refresh product list so stock counts update in real time
          await Provider.of<ProductProvider>(context, listen: false).fetchProducts();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✓ Inventory Received & Price Updated'),
                backgroundColor: AppTheme.primaryTeal,
              ),
            );
            
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              setState(() {
                _selectedProductId = null;
                _selectedSupplierId = null;
                _quantityController.clear();
                _newPriceController.clear();
                _purchasePriceController.clear();
                _descriptionController.clear();
              });
            }
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected error: $e'), backgroundColor: Colors.redAccent),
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
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blueAccent.withOpacity(0.25)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blueAccent, size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Purchase transactions add stock and update the product\'s current selling price.',
                            style: TextStyle(color: AppTheme.textGrey, fontSize: 12, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader('SOURCE & ITEM'),
                  const SizedBox(height: 16),

                  Consumer<ProductProvider>(
                    builder: (context, prodProvider, child) {
                      if (prodProvider.isLoading) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(color: AppTheme.primaryTeal, strokeWidth: 2),
                        ));
                      }
                      return DropdownButtonFormField<int>(
                        value: _selectedProductId,
                        decoration: const InputDecoration(
                          labelText: 'Select Product',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                        dropdownColor: AppTheme.surfaceGrey,
                        isExpanded: true,
                        items: prodProvider.products.map((p) => DropdownMenuItem(
                          value: p.id ?? p.productId,
                          child: Text(
                            '${p.name} · SKU: ${p.sku}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppTheme.textWhite),
                          ),
                        )).toList(),
                        onChanged: (value) => setState(() => _selectedProductId = value),
                        validator: (value) => value == null ? 'Please select a product' : null,
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  Consumer<SupplierProvider>(
                    builder: (context, suppProvider, child) {
                      if (suppProvider.isLoading) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(color: AppTheme.primaryTeal, strokeWidth: 2),
                        ));
                      }
                      return DropdownButtonFormField<int>(
                        value: _selectedSupplierId,
                        decoration: const InputDecoration(
                          labelText: 'Select Supplier',
                          prefixIcon: Icon(Icons.handshake_outlined),
                        ),
                        dropdownColor: AppTheme.surfaceGrey,
                        isExpanded: true,
                        items: suppProvider.suppliers.map((s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(s.name, style: const TextStyle(color: AppTheme.textWhite)),
                        )).toList(),
                        onChanged: (value) => setState(() => _selectedSupplierId = value),
                        validator: (value) => value == null ? 'Please select a supplier' : null,
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  _buildSectionHeader('QUANTITY & PRICING'),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _quantityController,
                          decoration: const InputDecoration(
                            labelText: 'Quantity',
                            prefixIcon: Icon(Icons.unarchive_outlined),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Required';
                            final n = int.tryParse(value);
                            if (n == null || n <= 0) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _purchasePriceController,
                          onChanged: (v) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Cost Price',
                            prefixIcon: Icon(Icons.shopping_cart_outlined),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Required';
                            final n = double.tryParse(value);
                            if (n == null || n <= 0) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _newPriceController,
                          onChanged: (v) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'New Sale Price',
                            prefixIcon: Icon(Icons.sell_outlined),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Required';
                            final n = double.tryParse(value);
                            if (n == null || n <= 0) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Builder(builder: (context) {
                          final cost = double.tryParse(_purchasePriceController.text) ?? 0;
                          final sell = double.tryParse(_newPriceController.text) ?? 0;
                          double margin = 0;
                          if (cost > 0) {
                            margin = ((sell - cost) / cost) * 100;
                          }
                          
                          Color marginColor = AppTheme.textGrey;
                          if (sell > 0 && cost > 0) {
                            marginColor = margin > 0 ? AppTheme.successGreen : AppTheme.errorRed;
                          }

                          return Container(
                            height: 60,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white.withOpacity(0.05)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.trending_up, color: marginColor.withOpacity(0.5), size: 20),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text('Margin', style: TextStyle(color: AppTheme.textGrey, fontSize: 10, fontWeight: FontWeight.bold)),
                                    Text(
                                      (sell > 0 && cost > 0) ? '${margin >= 0 ? '+' : ''}${margin.toStringAsFixed(1)}%' : '--%',
                                      style: TextStyle(color: marginColor, fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Purchase Notes',
                      prefixIcon: Icon(Icons.text_snippet_outlined),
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
                        : const Text('Finalize Purchase'),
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
