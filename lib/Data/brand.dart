class Brand {
  final int id;
  final String name;
  final String? imageUrl;

  Brand({required this.id, required this.name, this.imageUrl});

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
    id: (json['i_id'] ?? 0) is int
        ? json['i_id']
        : int.tryParse('${json['i_id']}') ?? 0,
    name: json['s_name']?.toString() ?? '',
    imageUrl: json['s_image_url']?.toString(),
  );
}
