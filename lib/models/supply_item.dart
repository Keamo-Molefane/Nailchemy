class SupplyItem {
  final String id;
  final String name;
  final bool isChecked;

  /// Optional price in Rand, so the list can add up a total.
  final double? price;

  SupplyItem({
    required this.id,
    required this.name,
    this.isChecked = false,
    this.price,
  });
}
