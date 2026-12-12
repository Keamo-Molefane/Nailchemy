import 'package:flutter/material.dart';

import '../models/supply_item.dart';
import '../services/supply_list_service.dart';
import '../theme/app_colors.dart';

/// R45 or R45.50 — no ".00" clutter on whole amounts.
String _rand(double amount) => amount == amount.roundToDouble()
    ? 'R${amount.toStringAsFixed(0)}'
    : 'R${amount.toStringAsFixed(2)}';

class SupplyListPage extends StatefulWidget {
  const SupplyListPage({super.key});

  @override
  State<SupplyListPage> createState() => _SupplyListPageState();
}

class _SupplyListPageState extends State<SupplyListPage> {
  final _controller = TextEditingController();
  List<SupplyItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    List<SupplyItem> items;
    try {
      items = await SupplyListService.instance.getItems();
    } catch (_) {
      items = [];
    }
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _addItem() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    _controller.clear();
    await SupplyListService.instance.addItem(name);
    _load();
  }

  Future<void> _toggleItem(SupplyItem item) async {
    await SupplyListService.instance.toggleItem(item.id, !item.isChecked);
    _load();
  }

  Future<void> _editPrice(SupplyItem item) async {
    // null = dismissed; otherwise the new price (which may be cleared).
    final result = await showDialog<({double? price})>(
      context: context,
      builder: (_) => _PriceDialog(item: item),
    );
    if (result == null) return;

    await SupplyListService.instance.setPrice(item.id, result.price);
    _load();
  }

  Future<void> _removeItem(SupplyItem item) async {
    await SupplyListService.instance.removeItem(item.id);
    _load();
  }

  Future<void> _clearChecked() async {
    await SupplyListService.instance.clearChecked();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final checkedCount = _items.where((e) => e.isChecked).length;
    final total = _items.fold<double>(0, (sum, e) => sum + (e.price ?? 0));
    final stillToGet = _items
        .where((e) => !e.isChecked)
        .fold<double>(0, (sum, e) => sum + (e.price ?? 0));
    final hasPrices = _items.any((e) => e.price != null);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _addItem(),
                  decoration: InputDecoration(
                    hintText: 'What are you running low on? ✨',
                    filled: true,
                    fillColor: AppColors.softBlush,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _addItem,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.deepMauve,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        if (checkedCount > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _clearChecked,
                  child: const Text(
                    'Clear checked ✨',
                    style: TextStyle(color: AppColors.deepMauve),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: _items.isEmpty
              ? const _EmptyStash()
              : ListView(
                  padding: const EdgeInsets.only(bottom: 100, top: 4),
                  children: _items
                      .map(
                        (item) => _SupplyRow(
                          item: item,
                          onToggle: () => _toggleItem(item),
                          onDismissed: () => _removeItem(item),
                          onPriceTap: () => _editPrice(item),
                        ),
                      )
                      .toList(),
                ),
        ),
        if (hasPrices)
          _TotalBar(
            total: total,
            stillToGet: checkedCount > 0 ? stillToGet : null,
          ),
      ],
    );
  }
}

class _SupplyRow extends StatelessWidget {
  final SupplyItem item;
  final VoidCallback onToggle;
  final VoidCallback onDismissed;
  final VoidCallback onPriceTap;

  const _SupplyRow({
    required this.item,
    required this.onToggle,
    required this.onDismissed,
    required this.onPriceTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.dustyLavender.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.deepMauve),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.softBlush,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.dustyLavender.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggle,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.isChecked ? AppColors.deepMauve : null,
                  border: Border.all(color: AppColors.deepMauve, width: 1.5),
                ),
                alignment: Alignment.center,
                child: item.isChecked
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.name,
                style: TextStyle(
                  fontSize: 15,
                  color: item.isChecked
                      ? AppColors.slateBlue
                      : AppColors.deepPlum,
                  decoration: item.isChecked
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onPriceTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dustyLavender.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.price == null ? '+ R' : _rand(item.price!),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: item.price == null
                        ? AppColors.slateBlue
                        : AppColors.deepMauve,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Owns its text controller so it is only disposed once the dialog has
/// fully closed (disposing it earlier crashes mid close-animation).
class _PriceDialog extends StatefulWidget {
  final SupplyItem item;

  const _PriceDialog({required this.item});

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _controller = TextEditingController(
    text: widget.item.price == null
        ? ''
        : _rand(widget.item.price!).substring(1), // without the "R"
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim().replaceAll(',', '.');
    Navigator.pop(context, (price: double.tryParse(text)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cream,
      title: Text(widget.item.name),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(labelText: 'Price', prefixText: 'R '),
      ),
      actions: [
        if (widget.item.price != null)
          TextButton(
            onPressed: () => Navigator.pop(context, (price: null)),
            child: const Text('Remove price'),
          ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.deepMauve),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _TotalBar extends StatelessWidget {
  final double total;

  /// Shown once some items are ticked off: what's left to spend.
  final double? stillToGet;

  const _TotalBar({required this.total, this.stillToGet});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.deepMauve,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Text('🧾', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: stillToGet == null
                ? const Text(
                    'Total',
                    style: TextStyle(color: AppColors.softBlush, fontSize: 14),
                  )
                : Text(
                    '${_rand(stillToGet!)} still to get',
                    style: const TextStyle(
                      color: AppColors.softBlush,
                      fontSize: 13,
                    ),
                  ),
          ),
          Text(
            _rand(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStash extends StatelessWidget {
  const _EmptyStash();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🧪', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            const Text(
              "Your cabinet's fully stocked ✨",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.deepPlum,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Add anything you run low on and keep the magic flowing.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.slateBlue, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
