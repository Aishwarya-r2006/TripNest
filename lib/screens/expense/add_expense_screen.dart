import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/expense.dart';
import '../../data/models/expense_split.dart';
import '../../widgets/common/participant_avatar.dart';

class AddExpenseScreen extends StatefulWidget {
  final String tripId;
  const AddExpenseScreen({super.key, required this.tripId});
  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedCategory = 'Food';
  String _splitType = 'equal';
  String? _paidById;
  final Map<String, TextEditingController> _customControllers = {};
  final Map<String, TextEditingController> _percentControllers = {};
  List<String> _selectedParticipantIds = [];

  final _categories = ['Food', 'Transport', 'Stay', 'Shopping', 'Activities', 'Others'];

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<TripProvider>(context, listen: false);
    final trip = provider.getTripById(widget.tripId);
    if (trip != null) {
      _paidById = provider.currentUserId;
      _selectedParticipantIds = trip.participants.map((p) => p.id).toList();
      for (final p in trip.participants) {
        _customControllers[p.id] = TextEditingController();
        _percentControllers[p.id] = TextEditingController();
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    for (final c in _customControllers.values) {
      c.dispose();
    }
    for (final c in _percentControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(builder: (context, provider, _) {
      final trip = provider.getTripById(widget.tripId);
      if (trip == null) return const Scaffold(body: Center(child: Text('Trip not found')));

      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor, elevation: 0,
          leading: IconButton(
            icon: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: AppConstants.surfaceGrey, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_rounded, size: 20)),
            onPressed: () => Navigator.pop(context)),
          title: const Text('Add Expense', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)), centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Title
            _label('Title *'),
            TextField(controller: _titleController, decoration: _inputDeco('e.g., Dinner at beach cafe', Icons.receipt_long_rounded)),
            const SizedBox(height: 16),

            // Amount
            _label('Amount *'),
            TextField(controller: _amountController, keyboardType: TextInputType.number,
              decoration: _inputDeco('₹ 0', Icons.currency_rupee_rounded)),
            const SizedBox(height: 16),

            // Category
            _label('Category'),
            SizedBox(height: 42, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: _categories.length, itemBuilder: (c, i) {
              final cat = _categories[i];
              final isSelected = cat == _selectedCategory;
              final color = AppConstants.categoryColors[cat] ?? Colors.grey;
              return GestureDetector(onTap: () => setState(() => _selectedCategory = cat),
                child: AnimatedContainer(duration: const Duration(milliseconds: 200), margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: isSelected ? color.withValues(alpha: 0.15) : AppConstants.surfaceGrey, borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isSelected ? color : Colors.transparent, width: 1.5)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(AppConstants.categoryIcons[cat], size: 16, color: isSelected ? color : AppConstants.textMuted),
                    const SizedBox(width: 6),
                    Text(cat, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isSelected ? color : AppConstants.textSecondary)),
                  ])));
            })),
            const SizedBox(height: 16),

            // Paid By
            _label('Paid By'),
            Container(padding: const EdgeInsets.symmetric(horizontal: 16), decoration: BoxDecoration(color: AppConstants.surfaceGrey, borderRadius: BorderRadius.circular(16)),
              child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: _paidById, isExpanded: true,
                items: trip.participants.map((p) => DropdownMenuItem(value: p.id, child: Row(children: [
                  ParticipantAvatar(name: p.name, size: 24), const SizedBox(width: 10),
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                  if (p.id == provider.currentUserId) const Text(' (You)', style: TextStyle(color: AppConstants.primaryPurple, fontSize: 12)),
                ]))).toList(),
                onChanged: (val) => setState(() => _paidById = val)))),
            const SizedBox(height: 16),

            // Note
            _label('Note (optional)'),
            TextField(controller: _noteController, maxLines: 2, decoration: _inputDeco('Any additional details...', Icons.note_rounded)),
            const SizedBox(height: 20),

            // Split Type
            _label('Split Type'),
            Row(children: ['equal', 'custom', 'percentage'].map((type) {
              final isSelected = type == _splitType;
              return Expanded(child: GestureDetector(onTap: () => setState(() => _splitType = type),
                child: AnimatedContainer(duration: const Duration(milliseconds: 200), margin: EdgeInsets.only(right: type != 'percentage' ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: isSelected ? AppConstants.primaryPurple : AppConstants.surfaceGrey, borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text(type[0].toUpperCase() + type.substring(1), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppConstants.textSecondary))))));
            }).toList()),
            const SizedBox(height: 16),

            // Split among participants
            _label('Split Among'),
            ...trip.participants.map((p) {
              final isSelected = _selectedParticipantIds.contains(p.id);
              return Container(margin: const EdgeInsets.only(bottom: 8), child: Row(children: [
                Checkbox(value: isSelected, activeColor: AppConstants.primaryPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  onChanged: (val) { setState(() { if (val == true) {
                    _selectedParticipantIds.add(p.id);
                  } else {
                    _selectedParticipantIds.remove(p.id);
                  } }); }),
                ParticipantAvatar(name: p.name, size: 28), const SizedBox(width: 10),
                Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14))),
                if (_splitType == 'custom' && isSelected)
                  SizedBox(width: 100, child: TextField(controller: _customControllers[p.id], keyboardType: TextInputType.number,
                    decoration: InputDecoration(hintText: '₹ 0', filled: true, fillColor: AppConstants.surfaceGrey, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)))),
                if (_splitType == 'percentage' && isSelected)
                  SizedBox(width: 80, child: TextField(controller: _percentControllers[p.id], keyboardType: TextInputType.number,
                    decoration: InputDecoration(hintText: '%', filled: true, fillColor: AppConstants.surfaceGrey, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)))),
              ]));
            }),

            // Preview
            if (_splitType == 'equal' && _amountController.text.isNotEmpty && _selectedParticipantIds.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 8), child: Container(padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppConstants.primaryPurple.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(12)),
                child: Text('Each person pays: ₹${((double.tryParse(_amountController.text) ?? 0) / _selectedParticipantIds.length).toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppConstants.primaryPurple, fontSize: 13)))),

            const SizedBox(height: 32),

            // Save Button
            SizedBox(width: double.infinity, height: 56, child: Container(
              decoration: BoxDecoration(gradient: AppConstants.primaryGradient, borderRadius: BorderRadius.circular(18), boxShadow: AppConstants.purpleShadow),
              child: ElevatedButton.icon(onPressed: () => _saveExpense(context, provider),
                icon: const Icon(Icons.check_rounded, color: Colors.white),
                label: const Text('Save Expense', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)))))),
            const SizedBox(height: 40),
          ]),
        ),
      );
    });
  }

  Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)));

  InputDecoration _inputDeco(String hint, IconData icon) => InputDecoration(hintText: hint,
    prefixIcon: Icon(icon, color: AppConstants.primaryPurple), filled: true, fillColor: AppConstants.surfaceGrey,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none));

  void _saveExpense(BuildContext context, TripProvider provider) {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;

    if (title.isEmpty) { _showError('Please enter a title'); return; }
    if (amount <= 0) { _showError('Please enter a valid amount'); return; }
    if (_paidById == null) { _showError('Please select who paid'); return; }
    if (_selectedParticipantIds.isEmpty) { _showError('Select at least one participant'); return; }

    List<ExpenseSplit> splits;
    if (_splitType == 'equal') {
      splits = provider.createEqualSplits(_selectedParticipantIds, amount);
    } else if (_splitType == 'custom') {
      final amounts = <String, double>{};
      double total = 0;
      for (final id in _selectedParticipantIds) {
        final val = double.tryParse(_customControllers[id]?.text ?? '') ?? 0;
        amounts[id] = val; total += val;
      }
      if ((total - amount).abs() > 0.01) { _showError('Custom split total (₹${total.toStringAsFixed(0)}) must equal ₹${amount.toStringAsFixed(0)}'); return; }
      splits = provider.createCustomSplits(amounts);
    } else {
      final percentages = <String, double>{};
      double total = 0;
      for (final id in _selectedParticipantIds) {
        final val = double.tryParse(_percentControllers[id]?.text ?? '') ?? 0;
        percentages[id] = val; total += val;
      }
      if ((total - 100).abs() > 0.01) { _showError('Percentages must total 100% (currently ${total.toStringAsFixed(0)}%)'); return; }
      splits = provider.createPercentageSplits(percentages, amount);
    }

    final expense = Expense(
      id: const Uuid().v4(), tripId: widget.tripId, paidById: _paidById!,
      description: title, amount: amount, category: _selectedCategory,
      splitType: _splitType, splits: splits, createdAt: DateTime.now(),
      note: _noteController.text.trim(),
    );

    provider.addExpense(widget.tripId, expense);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"$title" added! 🎉'),
      behavior: SnackBarBehavior.floating, backgroundColor: AppConstants.successGreen,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),
      behavior: SnackBarBehavior.floating, backgroundColor: AppConstants.errorRed,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }
}
