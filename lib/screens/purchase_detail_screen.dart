import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/purchase.dart';
import 'create_purchase_screen.dart';

class PurchaseDetailScreen extends StatefulWidget {
  final Purchase purchase;

  const PurchaseDetailScreen({super.key, required this.purchase});

  @override
  State<PurchaseDetailScreen> createState() => _PurchaseDetailScreenState();
}

class _PurchaseDetailScreenState extends State<PurchaseDetailScreen> {
  Map<String, dynamic>? _savings;
  bool _isLoadingSavings = false;

  @override
  void initState() {
    super.initState();
    if (widget.purchase.investmentId != null) {
      _loadSavings();
    }
  }

  Future<void> _loadSavings() async {
    setState(() => _isLoadingSavings = true);
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final savings = await apiService.getPurchaseSavings(widget.purchase.id);
      setState(() {
        _savings = savings;
        _isLoadingSavings = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load savings: $e')),
        );
        setState(() => _isLoadingSavings = false);
      }
    }
  }

  Future<void> _editPurchase(BuildContext context) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreatePurchaseScreen(purchaseToEdit: widget.purchase),
      ),
    );
    if (result == true && mounted) {
      Navigator.of(context).pop(true); // Refresh the list
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editPurchase(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Purchase Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.purchase.item,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.purchase.store,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const Divider(height: 32),
                    _buildDetailRow('Total Value', 'R\$ ${widget.purchase.totalValue.toStringAsFixed(2)}'),
                    _buildDetailRow('Installments', '${widget.purchase.installments}x'),
                    _buildDetailRow('Installment Value', 'R\$ ${widget.purchase.installmentValue.toStringAsFixed(2)}'),
                    _buildDetailRow(
                      'Purchase Date',
                      '${widget.purchase.purchaseDate.day}/${widget.purchase.purchaseDate.month}/${widget.purchase.purchaseDate.year}',
                    ),
                    _buildDetailRow(
                      'First Due Date',
                      '${widget.purchase.firstDueDate.day}/${widget.purchase.firstDueDate.month}/${widget.purchase.firstDueDate.year}',
                    ),
                    if (widget.purchase.card != null)
                      _buildDetailRow('Card', '${widget.purchase.card!.name} (${widget.purchase.card!.brand})'),
                    if (widget.purchase.investment != null)
                      _buildDetailRow(
                        'Investment',
                        '${widget.purchase.investment!.name} (${widget.purchase.investment!.returnPercentage.toStringAsFixed(2)}%)',
                      ),
                    if (widget.purchase.partnerLink != null)
                      _buildDetailRow(
                        'Partner Link',
                        '${widget.purchase.partnerLink!.partner} (${widget.purchase.partnerLink!.pointsEarned} points)',
                      ),
                  ],
                ),
              ),
            ),

            // Savings Card
            if (widget.purchase.investmentId != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.savings, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Savings Calculation',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      if (_isLoadingSavings)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_savings != null) ...[
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          'Investment Return',
                          'R\$ ${(_savings!['investment_return'] ?? 0).toStringAsFixed(2)}',
                        ),
                        _buildDetailRow(
                          'Inflation Cost (IPCA)',
                          '- R\$ ${(_savings!['inflation_cost'] ?? _savings!['inflation_saved'] ?? 0).toStringAsFixed(2)}',
                          labelColor: Colors.red,
                          valueColor: Colors.red,
                        ),
                        _buildDetailRow(
                          'M2 Expansion Cost',
                          '- R\$ ${(_savings!['m2_expansion_cost'] ?? _savings!['m2_expansion_saved'] ?? 0).toStringAsFixed(2)}',
                          labelColor: Colors.red,
                          valueColor: Colors.red,
                        ),
                        const Divider(height: 24),
                        _buildDetailRow(
                          'Total Savings (IPCA)',
                          'R\$ ${(_savings!['total_savings_ipca'] ?? ((_savings!['investment_return'] ?? 0) - (_savings!['inflation_cost'] ?? _savings!['inflation_saved'] ?? 0))).toStringAsFixed(2)}',
                          isBold: true,
                          valueColor: Colors.green,
                        ),
                        _buildDetailRow(
                          'Total Savings (M2)',
                          'R\$ ${(_savings!['total_savings_m2'] ?? ((_savings!['investment_return'] ?? 0) - (_savings!['m2_expansion_cost'] ?? _savings!['m2_expansion_saved'] ?? 0))).toStringAsFixed(2)}',
                          isBold: true,
                          valueColor: Colors.green,
                        ),
                        if (_savings!['period_months'] != null)
                          _buildDetailRow(
                            'Period',
                            '${(_savings!['period_months'] as num).toStringAsFixed(2)} months',
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            // Status
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      widget.purchase.isFinished ? Icons.check_circle : Icons.pending,
                      color: widget.purchase.isFinished ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.purchase.isFinished ? 'Finished' : 'In Progress',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.purchase.isFinished ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false, Color? valueColor, Color? labelColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: labelColor ?? Colors.grey),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor,
              fontSize: isBold ? 18 : 16,
            ),
          ),
        ],
      ),
    );
  }
}
