import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/supplier_provider.dart';
import '../../models/supplier_model.dart';

class SupplierListScreen extends StatefulWidget {
  const SupplierListScreen({super.key});

  @override
  State<SupplierListScreen> createState() => _SupplierListScreenState();
}

class _SupplierListScreenState extends State<SupplierListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isEditing = false;
  int? _editingId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SupplierProvider>(context, listen: false).fetchSuppliers();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _isEditing = false;
      _editingId = null;
      _nameController.clear();
      _addressController.clear();
    });
  }

  void _editSupplier(Supplier supplier) {
    setState(() {
      _isEditing = true;
      _editingId = supplier.id;
      _nameController.text = supplier.name;
      _addressController.text = supplier.address ?? '';
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<SupplierProvider>(context, listen: false);
    final supplier = Supplier(id: _editingId, name: _nameController.text, address: _addressController.text);
    
    String? error;
    if (_isEditing) {
      error = await provider.updateSupplier(_editingId!, supplier);
    } else {
      error = await provider.addSupplier(supplier);
    }

    if (mounted) {
      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Supplier Updated Successfully' : 'Supplier Added Successfully'), 
            backgroundColor: Colors.green
          ),
        );
        _resetForm();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: AppTheme.surfaceGrey.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Supplier Name', 
                      hintText: 'e.g. Tech Corp',
                      prefixIcon: Icon(Icons.business, color: AppTheme.textGrey, size: 20),
                    ),
                    validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Address', 
                      hintText: 'e.g. 123 Street, City',
                      prefixIcon: Icon(Icons.location_on_outlined, color: AppTheme.textGrey, size: 20),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _handleSubmit,
                          child: Text(_isEditing ? 'Update Supplier' : 'Add New Supplier'),
                        ),
                      ),
                      if (_isEditing) ...[
                        const SizedBox(width: 12),
                        SizedBox(
                          height: 56,
                          child: OutlinedButton(
                            onPressed: _resetForm, 
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppTheme.textGrey),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Cancel', style: TextStyle(color: AppTheme.textGrey)),
                          ),
                        ),
                      ]
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.list_alt, color: AppTheme.primaryTeal, size: 18),
                const SizedBox(width: 8),
                Text('SUPPLIER LIST', style: TextStyle(color: AppTheme.textGrey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ],
            ),
          ),
          Expanded(
            child: Consumer<SupplierProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal));
                }
                if (provider.suppliers.isEmpty) {
                  return const Center(child: Text('No suppliers found', style: TextStyle(color: AppTheme.textGrey)));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: provider.suppliers.length,
                  itemBuilder: (context, index) {
                    final supplier = provider.suppliers[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceGrey,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        title: Text(supplier.name, style: const TextStyle(color: AppTheme.textWhite, fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          supplier.address ?? 'No address provided', 
                          style: const TextStyle(color: AppTheme.textGrey, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryTeal, size: 20), 
                              onPressed: () => _editSupplier(supplier),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), 
                              onPressed: () => _showDeleteDialog(supplier),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
    );
  }

  void _showDeleteDialog(Supplier supplier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceGrey,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Supplier', style: TextStyle(color: AppTheme.textWhite)),
        content: Text('Are you sure you want to delete "${supplier.name}"?', style: const TextStyle(color: AppTheme.textGrey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: AppTheme.textGrey))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<SupplierProvider>(context, listen: false);
              final error = await provider.deleteSupplier(supplier.id!);
              if (mounted) {
                if (error == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Supplier Deleted Successfully'), backgroundColor: Colors.green));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.redAccent));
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
