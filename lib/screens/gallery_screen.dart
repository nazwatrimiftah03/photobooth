import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/photo_store.dart';
import '../theme.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late Future<List<PhotoItem>> _future = PhotoStore.list();

  void _reload() => setState(() => _future = PhotoStore.list());

  void _open(PhotoItem p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(p.frame),
        content: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(File(p.path), fit: BoxFit.contain),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await PhotoStore.delete(p);
              _reload();
            },
            child: const Text('Hapus',
                style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Share.shareXFiles([XFile(p.path)]);
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kAppGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded)),
                const Text('Galeri',
                    style:
                    TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 12),
              Expanded(
                child: FutureBuilder<List<PhotoItem>>(
                  future: _future,
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final items = snap.data!;
                    if (items.isEmpty) {
                      return Center(
                        child: Text('Belum ada foto. Yuk foto dulu! 📸',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7))),
                      );
                    }
                    return GridView.builder(
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.55,
                      ),
                      itemCount: items.length,
                      itemBuilder: (_, i) => GestureDetector(
                        onTap: () => _open(items[i]),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(File(items[i].path),
                              fit: BoxFit.cover, cacheWidth: 500),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}