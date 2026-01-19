import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/investment.dart';

class CreateInvestmentScreen extends StatefulWidget {
  final Investment? investmentToEdit;

  const CreateInvestmentScreen({super.key, this.investmentToEdit});

  @override
  State<CreateInvestmentScreen> createState() => _CreateInvestmentScreenState();
}

class _CreateInvestmentScreenState extends State<CreateInvestmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bankController = TextEditingController();
  final _returnPercentageController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.investmentToEdit != null) {
      final investment = widget.investmentToEdit!;
      _nameController.text = investment.name;
      _bankController.text = investment.bank;
      _returnPercentageController.text = investment.returnPercentage.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankController.dispose();
    _returnPercentageController.dispose();
    super.dispose();
  }

  Future<void> _saveInvestment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final returnPercentageText = _returnPercentageController.text.trim();
      final returnPercentage = double.tryParse(returnPercentageText);
      
      if (returnPercentage == null) {
        throw Exception('Invalid return percentage value');
      }
      
      final investment = Investment(
        id: widget.investmentToEdit?.id ?? 0,
        userId: 0,
        name: _nameController.text,
        bank: _bankController.text,
        returnPercentage: returnPercentage,
      );

      final apiService = Provider.of<ApiService>(context, listen: false);
      
      if (widget.investmentToEdit != null) {
        // Update investment - will need to add update method to ApiService
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Update investment feature coming soon')),
        );
      } else {
        await apiService.createInvestment(investment);
        if (mounted) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Investment created successfully')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save investment: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.investmentToEdit != null ? 'Edit Investment' : 'Create Investment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Investment Name *',
                  prefixIcon: Icon(Icons.trending_up),
                  hintText: 'e.g., CDB, Tesouro Direto',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the investment name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bankController,
                decoration: const InputDecoration(
                  labelText: 'Bank/Institution *',
                  prefixIcon: Icon(Icons.account_balance),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the bank or institution name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _returnPercentageController,
                decoration: const InputDecoration(
                  labelText: 'Return Percentage (per year) *',
                  prefixIcon: Icon(Icons.percent),
                  hintText: 'e.g., 12.5',
                  suffixText: '%',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the return percentage';
                  }
                  final percentage = double.tryParse(value);
                  if (percentage == null || percentage < 0) {
                    return 'Please enter a valid percentage';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveInvestment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.investmentToEdit != null ? 'Update Investment' : 'Create Investment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
