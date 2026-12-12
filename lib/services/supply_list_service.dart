import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/supply_item.dart';

class SupplyListService {
  static final SupplyListService instance = SupplyListService._internal();

  SupplyListService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<SupplyItem>> getItems() async {
    final data = await _supabase
        .from('supply_items')
        .select()
        .order('created_at', ascending: true);

    return data.map((map) {
      return SupplyItem(
        id: map['id'],
        name: map['name'],
        isChecked: map['is_checked'] as bool? ?? false,
        price: (map['price'] as num?)?.toDouble(),
      );
    }).toList();
  }

  Future<void> addItem(String name) async {
    await _supabase.from('supply_items').insert({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name,
      'is_checked': false,
    });
  }

  Future<void> toggleItem(String id, bool isChecked) async {
    await _supabase
        .from('supply_items')
        .update({'is_checked': isChecked})
        .eq('id', id);
  }

  Future<void> setPrice(String id, double? price) async {
    await _supabase
        .from('supply_items')
        .update({'price': price})
        .eq('id', id);
  }

  Future<void> removeItem(String id) async {
    await _supabase.from('supply_items').delete().eq('id', id);
  }

  Future<void> clearChecked() async {
    await _supabase.from('supply_items').delete().eq('is_checked', true);
  }
}
