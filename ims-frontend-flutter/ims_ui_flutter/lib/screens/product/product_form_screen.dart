import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_theme.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../models/product_model.dart';
import '../../core/api_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageUrlController = TextEditingController();
  int? _selectedCategoryId;
  XFile? _imageFile;
  DateTime? _expiryDate;
  Uint8List? _webImageBytes;
  final _picker = ImagePicker();
  bool _isSubmitting = false;

  bool get _isEditMode => widget.product != null;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _skuController.text = widget.product!.sku;
      _priceController.text = widget.product!.price?.toString() ?? '';
      _stockController.text = widget.product!.stockQuantity?.toString() ?? '';
      _descriptionController.text = widget.product!.description ?? '';
      _imageUrlController.text = widget.product!.imageUrl ?? '';
      _selectedCategoryId = widget.product!.categoryId;
      _expiryDate = widget.product!.expiryDate;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryTeal,
              onPrimary: Colors.black,
              surface: AppTheme.surfaceGrey,
              onSurface: AppTheme.textWhite,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _expiryDate) {
      setState(() => _expiryDate = picked);
    }
  }

  Future<void> _pickImage() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppTheme.surfaceGrey,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Select Image Source', style: TextStyle(color: AppTheme.textWhite, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppTheme.primaryTeal),
              title: const Text('Gallery (or PC Files)', style: TextStyle(color: AppTheme.textWhite)),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppTheme.primaryTeal),
              title: const Text('Camera', style: TextStyle(color: AppTheme.textWhite)),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _imageFile = pickedFile;
            _webImageBytes = bytes;
            _imageUrlController.clear();
          });
        } else {
          setState(() {
            _imageFile = pickedFile;
            _imageUrlController.clear();
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not pick image: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final product = Product(
        id: widget.product?.id,
        productId: widget.product?.productId,
        name: _nameController.text.trim(),
        sku: _skuController.text.trim(),
        description: _descriptionController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
        categoryId: _selectedCategoryId,
        expiryDate: _expiryDate,
        stockQuantity: null,
      );

      final provider = Provider.of<ProductProvider>(context, listen: false);
      String? error;
      if (_isEditMode) {
        error = await provider.updateProduct(product, imageFile: _imageFile);
      } else {
        error = await provider.addProduct(product, imageFile: _imageFile);
      }

      if (mounted) {
        setState(() => _isSubmitting = false);
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isEditMode ? '✓ Product Updated Successfully' : '✓ Product Added Successfully'),
              backgroundColor: AppTheme.primaryTeal,
            ),
          );
          Navigator.pop(context);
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
          SnackBar(content: Text('An unexpected error occurred: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String? networkImageUrl;
    if (_imageUrlController.text.isNotEmpty) {
      networkImageUrl = _imageUrlController.text;
    } else if (widget.product?.imageUrl != null && widget.product!.imageUrl!.isNotEmpty) {
      // Check if it's already a full URL or a relative path
      if (widget.product!.imageUrl!.startsWith('http')) {
        networkImageUrl = widget.product!.imageUrl;
      } else {
        networkImageUrl = '${ApiService.baseUrl}/${widget.product!.imageUrl}';
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEditMode ? 'Edit Product' : 'Add Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text('Product Image', style: TextStyle(color: AppTheme.textGrey, fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceGrey,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: _buildImagePreview(networkImageUrl),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                onChanged: (v) => setState(() {
                  if (v.isNotEmpty) _imageFile = null;
                }),
                decoration: const InputDecoration(
                  labelText: 'OR Remote Image URL',
                  hintText: 'https://example.com/image.jpg',
                  prefixIcon: Icon(Icons.link, color: AppTheme.textGrey),
                ),
              ),
              const SizedBox(height: 25),

              // ── Identity Fields (always visible) ─────────────
              const Text('PRODUCT IDENTITY', style: TextStyle(color: AppTheme.textGrey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  hintText: 'Enter product name',
                  prefixIcon: Icon(Icons.label_outline, color: AppTheme.textGrey),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _skuController,
                decoration: const InputDecoration(
                  labelText: 'SKU Code',
                  hintText: 'e.g. PROD-001',
                  prefixIcon: Icon(Icons.qr_code, color: AppTheme.textGrey),
                ),
                validator: (value) => value == null || value.isEmpty ? 'SKU is required' : null,
              ),
              const SizedBox(height: 16),
              Consumer<CategoryProvider>(
                builder: (context, catProvider, child) {
                  return DropdownButtonFormField<int>(
                    value: _selectedCategoryId,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined, color: AppTheme.textGrey),
                    ),
                    dropdownColor: AppTheme.surfaceGrey,
                    icon: const Icon(Icons.keyboard_arrow_down, color: AppTheme.textGrey),
                    items: catProvider.categories.map((cat) {
                      return DropdownMenuItem(
                        value: cat.id,
                        child: Text(cat.name, style: const TextStyle(color: AppTheme.textWhite)),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedCategoryId = value),
                    validator: (value) => value == null ? 'Please select a category' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _selectExpiryDate,
                child: AbsorbPointer(
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Expiry Date',
                      hintText: _expiryDate != null ? DateFormat('MMM dd, yyyy').format(_expiryDate!) : 'Select Date',
                      prefixIcon: const Icon(Icons.calendar_today_outlined, color: AppTheme.textGrey),
                    ),
                    controller: TextEditingController(
                      text: _expiryDate != null ? DateFormat('MMM dd, yyyy').format(_expiryDate!) : '',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter product details...',
                  prefixIcon: Icon(Icons.description_outlined, color: AppTheme.textGrey),
                ),
                maxLines: 3,
              ),

              // ── Business Rule Info (Add Mode Only) ────────────
              if (!_isEditMode) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppTheme.primaryTeal, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Stock quantity and selling price are set automatically when you record a Purchase transaction.',
                          style: TextStyle(color: AppTheme.textGrey, fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],



              const SizedBox(height: 32),

              // ── Submit Button ──────────────────────────────────
              ElevatedButton(
                onPressed: _isSubmitting ? null : _handleSubmit,
                child: _isSubmitting
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(_isEditMode ? 'Save Product' : 'Save Product'),
              ),


              if (_isEditMode) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: _isSubmitting ? null : _showDeleteDialog,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                    side: const BorderSide(color: Colors.redAccent, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Delete Product', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview(String? networkImageUrl) {
    // Picked a new image
    if (_imageFile != null) {
      if (kIsWeb) {

        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: _webImageBytes != null 
              ? Image.memory(_webImageBytes!, fit: BoxFit.cover)
              : const Center(child: CircularProgressIndicator()),
        );
      } else {
        // On mobile, use File(path) and Image.file as requested
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(File(_imageFile!.path), fit: BoxFit.cover),
        );
      }
    }


    if (networkImageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          networkImageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const _ImagePlaceholder(),
        ),
      );
    }


    return const _ImagePlaceholder();
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceGrey,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Product', style: TextStyle(color: AppTheme.textWhite)),
        content: const Text('Are you sure you want to permanently delete this product?',
            style: TextStyle(color: AppTheme.textGrey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textGrey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isSubmitting = true);
              try {
                final provider = Provider.of<ProductProvider>(context, listen: false);
                final error = await provider.deleteProduct(widget.product!.id ?? widget.product!.productId!);
                if (mounted) {
                  setState(() => _isSubmitting = false);
                  if (error == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Product Deleted Successfully'), backgroundColor: Colors.green),
                    );
                    Navigator.pop(context);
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
                    SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo_outlined, size: 50, color: AppTheme.primaryTeal),
        SizedBox(height: 12),
        Text('Tap to upload product image', style: TextStyle(color: AppTheme.textGrey, fontSize: 13)),
        SizedBox(height: 4),
        Text('Works on PC & Mobile', style: TextStyle(color: Colors.white24, fontSize: 11)),
      ],
    );
  }
}
