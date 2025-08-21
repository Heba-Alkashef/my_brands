import 'package:brands_application/Data/products.dart';
import 'package:flutter/material.dart';
import '../data/api_client.dart';

class ProductsPage extends StatefulWidget {
  final int brandId;
  final String brandName;
  const ProductsPage({
    super.key,
    required this.brandId,
    required this.brandName,
  });

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late Future<List<ProductItem>> _future;

  @override
  void initState() {
    super.initState();
    if (ApiClient.authToken == null || ApiClient.authToken!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => Navigator.pop(context),
      );
    } else {
      _loadProducts();
    }
  }

  void _loadProducts() {
    setState(() {
      _future = ApiClient.getProductsByBrand(storeBrandId: widget.brandId);
    });
  }

  Future<void> _reload() async {
    _loadProducts();
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.white,
          title: Text(
            widget.brandName,
            style: const TextStyle(fontSize: 16, color: Color(0xFF111827)),
          ),
          foregroundColor: const Color(0xFF111827),
          leadingWidth: 72,
          leading: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  size: 20,
                  color: Color(0xFF111827),
                ),
              ),
            ),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _reload,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FutureBuilder<List<ProductItem>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('خطأ: ${snap.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _reload,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  );
                }
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const Center(child: Text('لا توجد منتجات متاحة'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.only(bottom: 16, top: 8),
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.74,
                  ),
                  itemBuilder: (_, i) => _ProductCard(item: items[i]),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductItem item;
  const _ProductCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                  ? Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (item.hasDiscount)
                Text(
                  '${item.price.toStringAsFixed(0)} ر.س',
                  style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 12,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (item.hasDiscount) const SizedBox(width: 6),
              Text(
                '${item.finalPrice.toStringAsFixed(0)} ر.س',
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    color: const Color(0xFFF3F4F6),
    child: const Icon(Icons.broken_image, color: Color(0xFF9CA3AF)),
  );
}
