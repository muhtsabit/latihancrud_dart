import 'dart:convert';

import 'package:app_produk/detail_produk.dart';
import 'package:app_produk/tambah_produk.dart';
import 'package:app_produk/ubah_produk.dart';
import 'package:app_produk/api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:intl/intl.dart';

class HalamanProduk extends StatefulWidget {
  const HalamanProduk({super.key});

  @override
  State<HalamanProduk> createState() => _HalamanProdukState();
}

class _HalamanProdukState extends State<HalamanProduk> {
  final rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool isDeleteLoading = false;
  List _listData = [];
  bool _loading = true;
  final logger = Logger();

  Future<void> _getData() async {
    try {
      final respon = await http.get(Uri.parse('${Api.baseUrl}/read.php'));

      if (respon.statusCode == 200) {
        final data = jsonDecode(respon.body);
        setState(() {
          _listData = data;
          _loading = false;
        });
      }
    } catch (e) {
      logger.e("Kesalahan terjadi: $e");

      setState(() {
        _loading = false;
      });
    }
  }

  Future _hapusData(String? id) async {
    try {
      final respon = await http.post(
        Uri.parse('${Api.baseUrl}/delete.php'),
        body: {"id_produk": "$id"},
      );
      if (respon.statusCode == 200) {
        final data = jsonDecode(respon.body);

        if (data['success'] == true) {
          return true;
        }
      }
      return false;
    } catch (e) {
      logger.e("Kesalahan hapus data: $e");
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Halaman Produk'),
        backgroundColor: const Color.fromARGB(255, 250, 237, 202),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _listData.length,
              itemBuilder: (context, index) {
                return Card(
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailProduk(
                            mapData: {
                              'idProduk': _listData[index]['id_produk']
                                  .toString(),
                              'namaProduk': _listData[index]['nama_produk']
                                  .toString(),
                              'hargaProduk': _listData[index]['harga_produk']
                                  .toString(),
                              'gambarProduk': _listData[index]['gambar_produk']
                                  .toString(),
                            },
                          ),
                        ),
                      );
                    },
                    child: ListTile(
                      title: Text(_listData[index]['nama_produk']),
                      subtitle: Text(
                        rupiah.format(
                          int.parse(
                            _listData[index]['harga_produk'].toString(),
                          ),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UbahProduk(
                                    mapData: {
                                      'idProduk': _listData[index]['id_produk']
                                          .toString(),
                                      'namaProduk':
                                          _listData[index]['nama_produk']
                                              .toString(),
                                      'hargaProduk':
                                          _listData[index]['harga_produk']
                                              .toString(),
                                      'gambarProduk':
                                          _listData[index]['gambar_produk']
                                              .toString(),
                                    },
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text('Konfirmasi'),
                                    content: const Text(
                                      'Yakin ingin menghapus data ini?',
                                    ),
                                    actions: [
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Batal'),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color.fromARGB(
                                            255,
                                            250,
                                            237,
                                            202,
                                          ),
                                        ),

                                        onPressed: isDeleteLoading
                                            ? null
                                            : () async {
                                                setState(() {
                                                  isDeleteLoading = true;
                                                });

                                                final hasil = await _hapusData(
                                                  _listData[index]['id_produk'],
                                                );

                                                setState(() {
                                                  isDeleteLoading = false;
                                                });

                                                Navigator.pop(context);

                                                if (hasil == true) {
                                                  _getData();

                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Data berhasil dihapus',
                                                      ),
                                                    ),
                                                  );
                                                } else {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Data gagal dihapus',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                        child: isDeleteLoading
                                            ? const SizedBox(
                                                height: 20,
                                                width: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : const Text('Hapus'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.delete),
                          ),
                        ],
                      ),

                      leading: _listData[index]['gambar_produk'] != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                '${Api.baseUrl}/upload/${_listData[index]['gambar_produk']}',
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.image),
                            ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 250, 237, 202),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TambahProduk()),
          );
          _getData();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
