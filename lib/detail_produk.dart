import 'package:app_produk/api.dart';
import 'package:flutter/material.dart';

class DetailProduk extends StatelessWidget {
  final Map mapData;
  const DetailProduk({super.key, required this.mapData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: const Color.fromARGB(255, 250, 237, 202),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 12,
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    '${Api.baseUrl}/upload/${mapData['gambarProduk']}',
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 220,
                        color: Colors.grey[300],
                        child: const Center(child: Icon(Icons.image, size: 50)),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),
                ListTile(
                  title: const Text('ID Produk'),
                  subtitle: Text(mapData['idProduk']),
                ),
                ListTile(
                  title: const Text('Nama Produk'),
                  subtitle: Text(mapData['namaProduk']),
                ),
                ListTile(
                  title: const Text('Harga Produk'),
                  subtitle: Text(mapData['hargaProduk']),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
