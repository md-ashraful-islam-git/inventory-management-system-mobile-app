import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_model.dart';
import 'transaction_detail_screen.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  int _currentPage = 0;
  final int _pageSize = 10;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false).fetchTransactions(page: _currentPage, size: _pageSize);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    Provider.of<TransactionProvider>(context, listen: false).fetchTransactions(page: 0, size: _pageSize, searchText: value);
    setState(() => _currentPage = 0);
  }

  void _nextPage() {
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    if (_currentPage < provider.totalPages - 1) {
      setState(() => _currentPage++);
      provider.fetchTransactions(page: _currentPage, size: _pageSize, searchText: _searchController.text);
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      setState(() => _currentPage--);
      Provider.of<TransactionProvider>(context, listen: false).fetchTransactions(page: _currentPage, size: _pageSize, searchText: _searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Filter transactions...',
              prefixIcon: const Icon(Icons.tune_outlined),
              suffixIcon: _searchController.text.isNotEmpty 
                ? IconButton(icon: const Icon(Icons.close), onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  })
                : null,
            ),
            onChanged: _onSearchChanged,
          ),
        ),
        Expanded(
          child: Consumer<TransactionProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal));
              }
              if (provider.transactions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.textGrey.withOpacity(0.3)),
                      const SizedBox(height: 16),
                      const Text('No transactions found', style: TextStyle(color: AppTheme.textGrey)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: provider.transactions.length,
                itemBuilder: (context, index) {
                  final t = provider.transactions[index];
                  final isSale = t.transactionType == TransactionType.SALE;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGrey,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.03)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(transaction: t))),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _getTypeColor(t.transactionType).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isSale ? Icons.trending_up : Icons.trending_down,
                          color: _getTypeColor(t.transactionType),
                          size: 20,
                        ),
                      ),
                      title: Text(t.product?.name ?? 'System Transaction', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStatusColor(t.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(t.status.toString().split('.').last, style: TextStyle(color: _getStatusColor(t.status), fontSize: 9, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 8),
                            Text(DateFormat('MMM dd').format(t.createdAt ?? DateTime.now()), style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                          ],
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${isSale ? '+' : '-'}${t.totalPrice.toStringAsFixed(2)}',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isSale ? AppTheme.successGreen : AppTheme.errorRed,
                            ),
                          ),
                          Text('Qty: ${t.totalProducts}', style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        _buildPagination(context),
      ],
    );
  }

  Widget _buildPagination(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    if (provider.totalPages <= 1) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: AppTheme.darkBackground,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _PaginationButton(icon: Icons.chevron_left, onPressed: _currentPage > 0 ? _prevPage : null),
          const SizedBox(width: 24),
          Text(
            'Page ${_currentPage + 1} of ${provider.totalPages}',
            style: GoogleFonts.outfit(color: AppTheme.textWhite, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 24),
          _PaginationButton(icon: Icons.chevron_right, onPressed: _currentPage < provider.totalPages - 1 ? _nextPage : null),
        ],
      ),
    );
  }

  Color _getTypeColor(TransactionType type) {
    switch (type) {
      case TransactionType.PURCHASE: return AppTheme.primaryTeal;
      case TransactionType.SALE: return AppTheme.successGreen;
      case TransactionType.RETURN_TO_SUPPLIER: return Colors.orangeAccent;
    }
  }

  Color _getStatusColor(TransactionStatus status) {
    switch (status) {
      case TransactionStatus.COMPLETED: return AppTheme.successGreen;
      case TransactionStatus.CANCELLED: return AppTheme.errorRed;
      case TransactionStatus.PENDING: return Colors.orange;
      case TransactionStatus.PROCESSING: return Colors.blueAccent;
    }
  }
}

class _PaginationButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _PaginationButton({required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onPressed != null;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isEnabled ? AppTheme.primaryTeal.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isEnabled ? AppTheme.primaryTeal.withOpacity(0.2) : Colors.white.withOpacity(0.05)),
        ),
        child: Icon(icon, color: isEnabled ? AppTheme.primaryTeal : AppTheme.textGrey.withOpacity(0.3), size: 20),
      ),
    );
  }
}
