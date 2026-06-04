import 'dart:convert';
import 'dart:io';

import 'package:app_produk/api.dart';
import 'package:app_produk/halaman_produk.dart';
import 'package:app_produk/main.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

class TambahProduk extends StatefulWidget {
  const TambahProduk({super.key});

  @override
  State<TambahProduk> createState() => _TambahProdukState();
}

class _TambahProdukState extends State<TambahProduk> {
  bool isLoading = false;
  final formKey = GlobalKey<FormState>();
  TextEditingController namaProduk = TextEditingController();
  TextEditingController hargaProduk = TextEditingController();
  final logger = Logger();
  File? imageFile;
  final picker = ImagePicker();

  Future pilihGambar() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        imageFile = File(pickedFile.path);
      });
    }
  }

  Future<bool> tambah() async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/create.php'),
      );

      request.fields['nama_produk'] = namaProduk.text;
      request.fields['harga_produk'] = hargaProduk.text;
      request.files.add(
        await http.MultipartFile.fromPath('gambar_produk', imageFile!.path),
      );

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      logger.i(responseData);
      final data = jsonDecode(responseData);
      return data['success'];
    } catch (e) {
      logger.e('Terjadi kesalahan: $e');

      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Produk'),
        backgroundColor: const Color.fromARGB(255, 250, 237, 202),
      ),

      body: Form(
        key: formKey,
        child: Container(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              TextFormField(
                controller: namaProduk,
                decoration: InputDecoration(
                  hintText: 'Nama Produk',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Nama produk tidak boleh kosong!';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: hargaProduk,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Harga Produk',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Harga produk tidak boleh kosong!';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),
              GestureDetector(
                onTap: pilihGambar,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: imageFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),

                          child: Image.file(imageFile!, fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image, size: 50),
                            SizedBox(height: 10),
                            Text('Pilih Gambar Produk'),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 250, 237, 202),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                onPressed: isLoading
                    ? null
                    : () async {
                        if (formKey.currentState!.validate()) {
                          setState(() {
                            isLoading = true;
                          });

                          if (imageFile == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Pilih gambar terlebih dahulu!'),
                              ),
                            );
                            setState(() {
                              isLoading = false;
                            });

                            return;
                          }

                          try {
                            final result = await tambah();

                            setState(() {
                              isLoading = false;
                            });

                            if (mounted) {
                              if (result) {
                                scaffoldMessengerKey.currentState!.showSnackBar(
                                  const SnackBar(
                                    content: Text('Data berhasil ditambah!'),
                                  ),
                                );

                                navigatorKey.currentState!.pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (context) => const HalamanProduk(),
                                  ),

                                  (route) => false,
                                );
                              } else {
                                scaffoldMessengerKey.currentState!.showSnackBar(
                                  const SnackBar(
                                    content: Text('Data gagal ditambah!'),
                                  ),
                                );
                              }
                            }
                          } catch (e) {
                            setState(() {
                              isLoading = false;
                            });

                            logger.e('Terjadi kesalahan: $e');
                          }
                        }
                      },

                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,

                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Tambah'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
