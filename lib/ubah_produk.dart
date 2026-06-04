import 'dart:convert';
import 'dart:io';

import 'package:app_produk/api.dart';
import 'package:app_produk/halaman_produk.dart';
import 'package:app_produk/main.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

class UbahProduk extends StatefulWidget {
  final Map mapData;
  const UbahProduk({super.key, required this.mapData});

  @override
  State<UbahProduk> createState() => _UbahProdukState();
}

class _UbahProdukState extends State<UbahProduk> {
  final formKey = GlobalKey<FormState>();
  TextEditingController idProduk = TextEditingController();
  TextEditingController namaProduk = TextEditingController();
  TextEditingController hargaProduk = TextEditingController();
  final logger = Logger();
  bool isLoading = false;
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

  Future<bool> ubah() async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/edit.php'),
      );

      request.fields['id_produk'] = idProduk.text;
      request.fields['nama_produk'] = namaProduk.text;
      request.fields['harga_produk'] = hargaProduk.text;

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('gambar_produk', imageFile!.path),
        );
      }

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
    idProduk.text = widget.mapData['idProduk'];
    namaProduk.text = widget.mapData['namaProduk'];
    hargaProduk.text = widget.mapData['hargaProduk'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ubah Produk'),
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
                    return "Nama produk tidak boleh kosong!";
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
                    return "Harga produk tidak boleh kosong!";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),
              GestureDetector(
                onTap: pilihGambar,
                child: Container(
                  height: 180,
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
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            '${Api.baseUrl}/upload/${widget.mapData['gambarProduk']}',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(Icons.image, size: 50),
                              );
                            },
                          ),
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

                          try {
                            final result = await ubah();

                            setState(() {
                              isLoading = false;
                            });

                            if (mounted) {
                              if (result) {
                                scaffoldMessengerKey.currentState!.showSnackBar(
                                  const SnackBar(
                                    content: Text('Data berhasil diubah!'),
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
                                    content: Text('Data gagal diubah'),
                                  ),
                                );
                              }
                            }
                          } catch (e) {
                            setState(() {
                              isLoading = false;
                            });
                            logger.e('Terjadi Kesalahan: $e');
                          }
                        }
                      },

                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Ubah'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
