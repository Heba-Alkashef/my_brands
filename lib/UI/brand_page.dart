import 'package:brands_application/Data/brand.dart';
import 'package:flutter/material.dart';
import '../data/api_client.dart';
import 'products_page.dart';

class BrandPage extends StatefulWidget {
  const BrandPage({super.key});
  @override
  State<BrandPage> createState() => _BrandPageState();
}

class _BrandPageState extends State<BrandPage> {
  late Future<List<Brand>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiClient.getBrands();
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
          title: const Text(
            'ماركات عالمية',
            style: TextStyle(fontSize: 16, color: Color(0xFF111827)),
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
                child: const Icon(Icons.arrow_back, size: 20),
              ),
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<List<Brand>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text('خطأ: ${snap.error}'));
              }
              final brands = snap.data ?? [];
              if (brands.isEmpty)
                return const Center(child: Text('لا توجد ماركات'));

              return GridView.builder(
                itemCount: brands.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, i) {
                  final b = brands[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductsPage(brandId: b.id, brandName: b.name),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: (b.imageUrl != null && b.imageUrl!.isNotEmpty)
                            ? Image.network(
                                b.imageUrl!,
                                errorBuilder: (_, __, ___) =>
                                    Text(b.name, textAlign: TextAlign.center),
                              )
                            : Text(b.name, textAlign: TextAlign.center),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
