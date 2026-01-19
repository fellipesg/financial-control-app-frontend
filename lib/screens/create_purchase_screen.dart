import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/purchase.dart';
import '../models/card.dart' as models;
import '../models/investment.dart';

class CreatePurchaseScreen extends StatefulWidget {
  final Purchase? purchaseToEdit;

  const CreatePurchaseScreen({super.key, this.purchaseToEdit});

  @override
  State<CreatePurchaseScreen> createState() => _CreatePurchaseScreenState();
}

class _CreatePurchaseScreenState extends State<CreatePurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _storeController = TextEditingController();
  final _totalValueController = TextEditingController();
  final _installmentsController = TextEditingController(text: '1');
  
  List<models.Card> _cards = [];
  List<Investment> _investments = [];
  models.Card? _selectedCard;
  Investment? _selectedInvestment;
  DateTime _purchaseDate = DateTime.now();
  DateTime? _firstDueDate;
  bool _isLoading = false;
  bool _isLoadingData = true;
  bool _allowManualDueDate = false;
  
  // Calculate first due date from selected card (using only the day, not month)
  DateTime? _calculateFirstDueDate(DateTime purchaseDate) {
    if (_selectedCard == null) return null;
    
    final cardDueDay = _selectedCard!.dueDate.day; // Only use the day (1-31)
    
    // Calculate the first due date based on purchase date
    // Use the card's due day in the purchase month
    var firstDueDate = DateTime(purchaseDate.year, purchaseDate.month, cardDueDay);
    
    // If the due date has passed in the purchase month, use next month
    if (firstDueDate.isBefore(purchaseDate) || firstDueDate.isAtSameMomentAs(purchaseDate)) {
      // Move to next month
      if (purchaseDate.month == 12) {
        firstDueDate = DateTime(purchaseDate.year + 1, 1, cardDueDay);
      } else {
        firstDueDate = DateTime(purchaseDate.year, purchaseDate.month + 1, cardDueDay);
      }
    }
    
    return firstDueDate;
  }
  
  void _updateFirstDueDate() {
    if (!_allowManualDueDate && _selectedCard != null) {
      setState(() {
        _firstDueDate = _calculateFirstDueDate(_purchaseDate);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.purchaseToEdit != null) {
      final purchase = widget.purchaseToEdit!;
      _itemController.text = purchase.item;
      _storeController.text = purchase.store;
      _totalValueController.text = purchase.totalValue.toStringAsFixed(2);
      _installmentsController.text = purchase.installments.toString();
      _purchaseDate = purchase.purchaseDate;
      _firstDueDate = purchase.firstDueDate;
      _allowManualDueDate = true; // Enable manual editing for existing purchases
    }
    _loadData();
  }

  @override
  void dispose() {
    _itemController.dispose();
    _storeController.dispose();
    _totalValueController.dispose();
    _installmentsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoadingData = true);
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final cards = await apiService.getCards();
      final investments = await apiService.getInvestments();
      
      setState(() {
        _cards = cards;
        _investments = investments;
        
        // If editing, set the selected card and investment
        if (widget.purchaseToEdit != null) {
          final purchase = widget.purchaseToEdit!;
          _selectedCard = _cards.firstWhere(
            (card) => card.id == purchase.cardId,
            orElse: () => _cards.isNotEmpty ? _cards.first : throw Exception('Card not found'),
          );
          if (purchase.investmentId != null) {
            try {
              _selectedInvestment = _investments.firstWhere(
                (inv) => inv.id == purchase.investmentId,
              );
            } catch (e) {
              _selectedInvestment = null;
            }
          }
        } else if (_cards.isNotEmpty) {
          _selectedCard = _cards.first;
          _firstDueDate = _calculateFirstDueDate(_purchaseDate);
        }
        
        _isLoadingData = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load data: $e')),
        );
        setState(() => _isLoadingData = false);
      }
    }
  }

  Future<void> _selectDate(DateTime initialDate, Function(DateTime) onDateSelected) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      onDateSelected(picked);
    }
  }

  Future<void> _savePurchase() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedCard == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a card')),
      );
      return;
    }
    
    if (_firstDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set the first due date')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      
      final totalValue = double.parse(_totalValueController.text);
      final installments = int.parse(_installmentsController.text);
      
      final purchase = Purchase(
        id: widget.purchaseToEdit?.id ?? 0,
        userId: widget.purchaseToEdit?.userId ?? 0,
        cardId: _selectedCard!.id,
        investmentId: _selectedInvestment?.id,
        item: _itemController.text,
        totalValue: totalValue,
        installmentValue: totalValue / installments,
        store: _storeController.text,
        installments: installments,
        purchaseDate: _purchaseDate,
        firstDueDate: _firstDueDate!,
        isFinished: widget.purchaseToEdit?.isFinished ?? false,
        card: _selectedCard,
        investment: _selectedInvestment,
      );

      final apiService = Provider.of<ApiService>(context, listen: false);
      
      if (widget.purchaseToEdit != null) {
        await apiService.updatePurchase(widget.purchaseToEdit!.id, purchase);
        if (mounted) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Purchase updated successfully')),
          );
        }
      } else {
        await apiService.createPurchase(purchase);
        if (mounted) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Purchase created successfully')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create purchase: $e')),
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
    if (_isLoadingData) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Create Purchase')),
        body: const Center(
          child: Text('Please add a card first before creating purchases'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.purchaseToEdit != null ? 'Edit Purchase' : 'Create Purchase'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _itemController,
                decoration: const InputDecoration(
                  labelText: 'Item',
                  prefixIcon: Icon(Icons.shopping_bag),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the item name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _storeController,
                decoration: const InputDecoration(
                  labelText: 'Store',
                  prefixIcon: Icon(Icons.store),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the store name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _totalValueController,
                decoration: const InputDecoration(
                  labelText: 'Total Value',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the total value';
                  }
                  if (double.tryParse(value) == null || double.parse(value) <= 0) {
                    return 'Please enter a valid value';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _installmentsController,
                decoration: const InputDecoration(
                  labelText: 'Installments',
                  prefixIcon: Icon(Icons.payments),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the number of installments';
                  }
                  final installments = int.tryParse(value);
                  if (installments == null || installments < 1) {
                    return 'Please enter a valid number of installments';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<models.Card>(
                value: _selectedCard,
                decoration: const InputDecoration(
                  labelText: 'Card *',
                  prefixIcon: Icon(Icons.credit_card),
                ),
                items: _cards.map((card) {
                  return DropdownMenuItem<models.Card>(
                    value: card,
                    child: Text('${card.name} (${card.brand})'),
                  );
                }).toList(),
                onChanged: (card) {
                  setState(() {
                    _selectedCard = card;
                    _updateFirstDueDate();
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a card';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                title: const Text('Edit due date manually (for past purchases)'),
                value: _allowManualDueDate,
                onChanged: (value) {
                  setState(() {
                    _allowManualDueDate = value ?? false;
                    if (!_allowManualDueDate) {
                      _updateFirstDueDate();
                    }
                  });
                },
              ),
              if (_selectedCard != null && _firstDueDate != null)
                ListTile(
                  leading: const Icon(Icons.event),
                  title: const Text('First Due Date'),
                  subtitle: Text(DateFormat('dd/MM/yyyy').format(_firstDueDate!)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  enabled: _allowManualDueDate,
                  onTap: _allowManualDueDate
                      ? () => _selectDate(_firstDueDate!, (date) {
                            setState(() => _firstDueDate = date);
                          })
                      : null,
                ),
              if (_selectedCard != null && _firstDueDate != null && !_allowManualDueDate)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'First due date calculated from card (day ${_selectedCard!.dueDate.day})',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Investment>(
                value: _selectedInvestment,
                decoration: const InputDecoration(
                  labelText: 'Investment (Optional)',
                  prefixIcon: Icon(Icons.trending_up),
                ),
                items: [
                  const DropdownMenuItem<Investment>(
                    value: null,
                    child: Text('None'),
                  ),
                  ..._investments.map((investment) {
                    return DropdownMenuItem(
                      value: investment,
                      child: Text('${investment.name} (${investment.returnPercentage.toStringAsFixed(2)}%)'),
                    );
                  }),
                ],
                onChanged: (investment) => setState(() => _selectedInvestment = investment),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Purchase Date'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(_purchaseDate)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _selectDate(_purchaseDate, (date) {
                  setState(() {
                    _purchaseDate = date;
                    _updateFirstDueDate();
                  });
                }),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _savePurchase,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.purchaseToEdit != null ? 'Update Purchase' : 'Create Purchase'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
