import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/card.dart' as models;

class CreateCardScreen extends StatefulWidget {
  final models.Card? cardToEdit;

  const CreateCardScreen({super.key, this.cardToEdit});

  @override
  State<CreateCardScreen> createState() => _CreateCardScreenState();
}

class _CreateCardScreenState extends State<CreateCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _bankController = TextEditingController();
  final _loyaltyProgramsController = TextEditingController();
  
  int _dueDay = DateTime.now().day;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.cardToEdit != null) {
      final card = widget.cardToEdit!;
      _nameController.text = card.name;
      _brandController.text = card.brand;
      _bankController.text = card.bank;
      _loyaltyProgramsController.text = card.loyaltyPrograms.join(", ");
      _dueDay = card.dueDate.day; // Only use the day
    }
  }
  
  // Calculate best purchase day (7 days before due day, handling month rollover)
  int _calculateBestPurchaseDay() {
    // If due day <= 7, we need to go to previous month
    // Example: due day = 5, 7 days before = day 29 of previous month (31 - 7 + 5 = 29)
    if (_dueDay <= 7) {
      return 31 - (7 - _dueDay);
    } else {
      return _dueDay - 7;
    }
  }
  
  // Get due date for API (using current month/year, but only day matters)
  DateTime _getDueDateForApi() {
    final now = DateTime.now();
    // Use current month/year, but the backend will extract only the day
    return DateTime(now.year, now.month, _dueDay);
  }
  
  // Get best purchase date for API
  DateTime _getBestPurchaseDateForApi() {
    final now = DateTime.now();
    final bestDay = _calculateBestPurchaseDay();
    // Use current month/year, but the backend will extract only the day
    return DateTime(now.year, now.month, bestDay);
  }
  
  Future<void> _selectDay() async {
    final selectedDay = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Due Day'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: 31,
              itemBuilder: (context, index) {
                final day = index + 1;
                return ListTile(
                  title: Text('Day $day'),
                  selected: day == _dueDay,
                  onTap: () => Navigator.of(context).pop(day),
                );
              },
            ),
          ),
        );
      },
    );
    
    if (selectedDay != null) {
      setState(() {
        _dueDay = selectedDay;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _bankController.dispose();
    _loyaltyProgramsController.dispose();
    super.dispose();
  }


  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final loyaltyPrograms = _loyaltyProgramsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final dueDate = _getDueDateForApi();
      final bestPurchaseDate = _getBestPurchaseDateForApi();
      
      final card = models.Card(
        id: widget.cardToEdit?.id ?? 0,
        userId: 0,
        name: _nameController.text,
        brand: _brandController.text,
        bank: _bankController.text,
        dueDate: dueDate,
        bestPurchaseDate: bestPurchaseDate,
        loyaltyPrograms: loyaltyPrograms,
      );

      final apiService = Provider.of<ApiService>(context, listen: false);
      
      if (widget.cardToEdit != null) {
        // Update card - will need to add update method to ApiService
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Update card feature coming soon')),
        );
      } else {
        await apiService.createCard(card);
        if (mounted) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Card created successfully')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save card: $e')),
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
        title: Text(widget.cardToEdit != null ? 'Edit Card' : 'Create Card'),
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
                  labelText: 'Card Name *',
                  prefixIcon: Icon(Icons.credit_card),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the card name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _brandController,
                decoration: const InputDecoration(
                  labelText: 'Brand *',
                  prefixIcon: Icon(Icons.label),
                  hintText: 'e.g., Visa, Mastercard',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the brand';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bankController,
                decoration: const InputDecoration(
                  labelText: 'Bank *',
                  prefixIcon: Icon(Icons.account_balance),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the bank name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.event),
                title: const Text('Due Day'),
                subtitle: Text(
                  'Day $_dueDay (Best purchase: Day ${_calculateBestPurchaseDay()})',
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _selectDay,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'The due date is always on day $_dueDay of every month. Best purchase date is automatically calculated as 7 days before (day ${_calculateBestPurchaseDay()}).',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _loyaltyProgramsController,
                decoration: const InputDecoration(
                  labelText: 'Loyalty Programs (comma separated)',
                  prefixIcon: Icon(Icons.stars),
                  hintText: 'e.g., Smiles, AAdvantage, TudoAzul',
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveCard,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.cardToEdit != null ? 'Update Card' : 'Create Card'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
