import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../core/app_theme.dart';
import '../models/circle_model.dart';
import '../providers/circle_provider.dart';
import 'circle_details_screen.dart';

class CreateCircleScreen extends StatefulWidget {
  const CreateCircleScreen({super.key});

  @override
  State<CreateCircleScreen> createState() => _CreateCircleScreenState();
}

class _CreateCircleScreenState extends State<CreateCircleScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _intervalController = TextEditingController(text: '1');
  final _memberController = TextEditingController();

  String _type = 'Monthly';
  DateTime _startDate = DateTime.now();
  final List<MemberModel> _members = [];

  void _addMember() {
    final name = _memberController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _members.add(MemberModel(name: name));
      _memberController.clear();
    });
  }

  Future _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  String _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random();
    final suffix = List.generate(5, (_) => chars[rand.nextInt(chars.length)]).join();
    return 'CIR$suffix';
  }

  Future _createCircle() async {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final interval = int.tryParse(_intervalController.text.trim()) ?? 1;

    if (name.isEmpty || amount <= 0 || _members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'أكمل اسم الجمعية، المبلغ، وأضف عضواً واحداً على الأقل',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
      return;
    }

    final circle = CircleModel(
      id: _generateCode(),
      name: name,
      type: _type,
      amount: amount,
      interval: interval < 1 ? 1 : interval,
      startDate: _startDate,
      adminId: FirebaseAuth.instance.currentUser?.uid ?? '',
      members: List.from(_members),
      payments: {},
    );

    final provider = Provider.of<CircleProvider>(context, listen: false);
    await provider.createCircle(circle);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CircleDetailsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إنشاء جمعية جديدة')),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryDark, AppTheme.primaryLight],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _nameController,
                decoration: _inputDec('اسم الجمعية (مثال: جمعية الصحاب)', Icons.label),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _type,
                      dropdownColor: AppTheme.primaryDark,
                      decoration: _inputDec('النوع', Icons.repeat),
                      items: const [
                        DropdownMenuItem(value: 'Daily', child: Text('يومية')),
                        DropdownMenuItem(value: 'Weekly', child: Text('أسبوعية')),
                        DropdownMenuItem(value: 'Monthly', child: Text('شهرية')),
                      ],
                      onChanged: (val) => setState(() => _type = val ?? 'Monthly'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _intervalController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDec('الفاصل (كل كام؟)', Icons.timelapse),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: _inputDec('المبلغ لكل عضو (جنيه)', Icons.attach_money),
              ),
              const SizedBox(height: 12),
              ListTile(
                tileColor: Colors.black26,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.calendar_today, color: AppTheme.gold),
                title: Text(
                  'تاريخ البداية: ${DateFormat('dd MMM yyyy').format(_startDate)}',
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: const Text('تغيير', style: TextStyle(color: AppTheme.gold)),
                onTap: _pickDate,
              ),
              const SizedBox(height: 20),
              const Text(
                'إضافة الأعضاء (يمكنك سحبهم لترتيب الأدوار)',
                style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _memberController,
                      onSubmitted: (_) => _addMember(),
                      decoration: _inputDec('اسم العضو', Icons.person_add),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addMember,
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_members.isNotEmpty)
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _members.length,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex -= 1;
                      final item = _members.removeAt(oldIndex);
                      _members.insert(newIndex, item);
                    });
                  },
                  itemBuilder: (ctx, i) => Card(
                    key: ValueKey('member_${i}_${_members[i].name}'),
                    color: AppTheme.cardBg,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.gold,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(color: AppTheme.primaryDark),
                        ),
                      ),
                      title: Text(_members[i].name),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => setState(() => _members.removeAt(i)),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _createCircle,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('إنشاء الجمعية وتوليد الكود'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppTheme.gold),
      filled: true,
      fillColor: Colors.black26,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}