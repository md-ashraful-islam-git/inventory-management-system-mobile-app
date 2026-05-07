import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_model.dart';
import 'package:intl/intl.dart';

class TransactionDetailScreen extends StatefulWidget {
  final Transaction transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late TransactionStatus _currentStatus;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.transaction.status;
  }

  Future<void> _updateStatus(TransactionStatus? newStatus) async {
    if (newStatus == null || newStatus == _currentStatus) return;

    setState(() => _isUpdating = true);
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    final error = await provider.updateTransactionStatus(widget.transaction.id!, newStatus);
    setState(() => _isUpdating = false);

    if (mounted) {
      if (error == null) {
        setState(() => _currentStatus = newStatus);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction Status Updated Successfully'), backgroundColor: Colors.green)
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.redAccent)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.transaction;

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction Deep View')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('STATUS & TYPE'),
            const SizedBox(height: 12),
            _buildInfoCard(
              children: [
                _buildInfoRow('Transaction ID', '#${t.id}'),
                _buildInfoRow('Type', t.transactionType.toString().split('.').last, valueColor: _getTypeColor(t.transactionType)),
                const Divider(height: 24, color: Colors.white10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Current Status', style: TextStyle(color: AppTheme.textGrey, fontSize: 14)),
                    _isUpdating 
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryTeal))
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
                          ),
                          child: DropdownButton<TransactionStatus>(
                            value: _currentStatus,
                            dropdownColor: AppTheme.surfaceGrey,
                            underline: const SizedBox(),
                            icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryTeal),
                            items: TransactionStatus.values.map((s) {
                              return DropdownMenuItem(
                                value: s, 
                                child: Text(s.toString().split('.').last, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))
                              );
                            }).toList(),
                            onChanged: _updateStatus,
                          ),
                        ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSectionHeader('PRODUCT DETAILS'),
            const SizedBox(height: 12),
            _buildInfoCard(
              children: [
                _buildInfoRow('Product Name', t.product?.name ?? 'Deleted Product'),
                _buildInfoRow('SKU Code', t.product?.sku ?? 'N/A'),
                if (t.transactionType == TransactionType.PURCHASE && t.purchasePrice != null)
                  _buildInfoRow('Unit Cost (Paid)', t.purchasePrice!.toStringAsFixed(2), valueColor: Colors.orangeAccent),
                if (t.transactionType == TransactionType.SALE)
                  _buildInfoRow('Unit Sold Price', (t.totalPrice / (t.totalProducts > 0 ? t.totalProducts : 1)).toStringAsFixed(2)),
                _buildInfoRow('Quantity', t.totalProducts.toString()),
                const Divider(height: 24, color: Colors.white10),
                _buildInfoRow('TOTAL AMOUNT', t.totalPrice.toStringAsFixed(2), valueColor: AppTheme.primaryTeal, isBold: true),
              ],
            ),
            const SizedBox(height: 24),
            if (t.supplier != null) ...[
              _buildSectionHeader('SUPPLIER INFO'),
              const SizedBox(height: 12),
              _buildInfoCard(
                children: [
                  _buildInfoRow('Supplier Name', t.supplier!.name),
                  _buildInfoRow('Contact/Address', t.supplier!.address ?? 'No address provided'),
                ],
              ),
              const SizedBox(height: 24),
            ],
            _buildSectionHeader('ADDITIONAL INFO'),
            const SizedBox(height: 12),
            _buildInfoCard(
              children: [
                _buildInfoRow('Processed By', t.user?.name ?? 'System'),
                _buildInfoRow('Created At', DateFormat('MMM dd, yyyy - HH:mm').format(t.createdAt ?? DateTime.now())),
                _buildInfoRow('Last Updated', DateFormat('MMM dd, yyyy - HH:mm').format(t.updatedAt ?? DateTime.now())),
                const Divider(height: 24, color: Colors.white10),
                const Text('Description/Notes', style: TextStyle(color: AppTheme.textGrey, fontSize: 13)),
                const SizedBox(height: 8),
                Text(
                  t.description != null && t.description!.isNotEmpty ? t.description! : 'No notes available for this transaction.',
                  style: const TextStyle(color: AppTheme.textWhite, fontSize: 14, height: 1.4),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title, 
      style: const TextStyle(color: AppTheme.textGrey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)
    );
  }

  Widget _buildInfoCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGrey,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textGrey, fontSize: 14)),
          const SizedBox(width: 20),
          Flexible(
            child: Text(
              value, 
              style: TextStyle(
                color: valueColor ?? AppTheme.textWhite, 
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                fontSize: 14
              ), 
              textAlign: TextAlign.end
            )
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(TransactionType type) {
    switch (type) {
      case TransactionType.PURCHASE: return Colors.lightBlueAccent;
      case TransactionType.SALE: return Colors.greenAccent;
      case TransactionType.RETURN_TO_SUPPLIER: return Colors.orangeAccent;
    }
  }
}
