class ProductItem {
  final int id;
  final String name;
  final String? description;
  final double finalPrice;
  final double price;
  final bool hasDiscount;
  final String? imageUrl;
  final double rate;
  final int rateCount;

  ProductItem({
    required this.id,
    required this.name,
    this.description,
    required this.finalPrice,
    required this.price,
    required this.hasDiscount,
    this.imageUrl,
    required this.rate,
    required this.rateCount,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    String? pickImage(Map<String, dynamic>? img) {
      if (img == null) return null;
      final u = img['s_image_url']?.toString();
      return (u != null && u.isNotEmpty) ? u : null;
    }

    String? image =
        pickImage(json['main_image'] as Map<String, dynamic>?) ??
        pickImage(json['thump_image'] as Map<String, dynamic>?) ??
        ((json['images'] is List && (json['images'] as List).isNotEmpty)
            ? (((json['images'] as List).first as Map)['s_image_url']
                  ?.toString())
            : null);

    double toDouble(dynamic v) =>
        (v is num) ? v.toDouble() : double.tryParse('${v ?? 0}') ?? 0;
    int toInt(dynamic v) =>
        (v is num) ? v.toInt() : int.tryParse('${v ?? 0}') ?? 0;

    return ProductItem(
      id: toInt(json['i_id']),
      name: json['s_name']?.toString() ?? '',
      description: json['s_description']?.toString(),
      finalPrice: toDouble(json['d_final_price']),
      price: toDouble(json['d_price']),
      hasDiscount:
          (json['i_has_discount'] == true) ||
          (json['i_has_discount'] is num && json['i_has_discount'] != 0),
      imageUrl: image,
      rate: toDouble(json['d_rate']),
      rateCount: toInt(json['d_rate_count']),
    );
  }
}
