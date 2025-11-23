import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../db/DB.dart';

class ManageFoodScreen extends StatefulWidget {
  const ManageFoodScreen({super.key});

  @override
  State<ManageFoodScreen> createState() => _ManageFoodScreenState();
}

class _ManageFoodScreenState extends State<ManageFoodScreen> {
  List<Map<String, dynamic>> foods = [];
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final optionsCtrl = TextEditingController();
  final tagCtrl = TextEditingController();
  File? selectedImage;
  List<String> selectedTags = [];

  final List<String> allTags = [
    "Spicy",
    "Sweet",
    "Salty",
    "Vegan",
    "Vegetarian",
    "Gluten-free",
    "Popular",
    "New",
    "Healthy",
    "Low-carb",
    "High-protein",
    "Dairy-free",
    "Nut-free",
    "Organic",
    "Local",
    "Seasonal",
    "Comfort food",
    "Gourmet",
    "Quick meal",
    "Family favorite"
  ];

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  Future<void> _loadFoods() async {
    final db = await DB.database;
    foods = await db.query('foods', orderBy: 'id DESC');
    setState(() {});
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final directory = await getApplicationDocumentsDirectory();
    final name = p.basename(pickedFile.path);
    final savedImage =
    await File(pickedFile.path).copy('${directory.path}/$name');
    setState(() => selectedImage = savedImage);
  }

  void _addCustomTag() {
    final newTag = tagCtrl.text.trim();
    if (newTag.isNotEmpty && !allTags.contains(newTag)) {
      setState(() {
        allTags.add(newTag);
        if (!selectedTags.contains(newTag)) {
          selectedTags.add(newTag);
        }
        tagCtrl.clear();
      });
      // Cacher le clavier
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _addOrEditFood({Map<String, dynamic>? existing}) async {
    if (existing != null) {
      nameCtrl.text = existing['name'];
      priceCtrl.text = existing['price'].toString();
      descCtrl.text = existing['description'] ?? '';
      optionsCtrl.text = existing['options'] ?? '';
      selectedTags = (existing['tags'] ?? '')
          .toString()
          .split(',')
          .where((e) => e.isNotEmpty)
          .toList();
      selectedImage = existing['image'] != null &&
          existing['image'].toString().isNotEmpty
          ? File(existing['image'])
          : null;
    } else {
      nameCtrl.clear();
      priceCtrl.clear();
      descCtrl.clear();
      optionsCtrl.clear();
      tagCtrl.clear();
      selectedTags = [];
      selectedImage = null;
    }

    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFDF8F2),
          title: Text(
            existing == null ? 'Ajouter un plat' : 'Modifier le plat',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.deepOrange, width: 2),
                    ),
                    child: selectedImage == null
                        ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt,
                            size: 40, color: Colors.deepOrange),
                        const SizedBox(height: 8),
                        Text('Choisir une image',
                            style: TextStyle(color: Colors.deepOrange)),
                      ],
                    )
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child:
                      Image.file(selectedImage!, fit: BoxFit.cover),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nom',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.deepOrange),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  decoration: InputDecoration(
                    labelText: 'Prix (€)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.deepOrange),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.deepOrange),
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: optionsCtrl,
                  decoration: InputDecoration(
                    labelText: 'Options (ex: ketchup, spicy, mayo)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.deepOrange),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Tags :",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 8),

                // Section pour ajouter un tag personnalisé
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: tagCtrl,
                        decoration: InputDecoration(
                          labelText: 'Ajouter un tag personnalisé',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.deepOrange),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(Icons.add, color: Colors.deepOrange),
                            onPressed: _addCustomTag,
                          ),
                        ),
                        onSubmitted: (_) => _addCustomTag(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Affichage des tags disponibles
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: allTags.map((tag) {
                    final isSelected = selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: isSelected,
                      selectedColor: Colors.deepOrange.shade100,
                      checkmarkColor: Colors.deepOrange,
                      backgroundColor: Colors.grey.shade200,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.deepOrange : Colors.black87,
                        fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected
                              ? Colors.deepOrange
                              : Colors.grey.shade400,
                        ),
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            selectedTags.add(tag);
                          } else {
                            selectedTags.remove(tag);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),

                // Affichage des tags sélectionnés
                if (selectedTags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Tags sélectionnés :",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: selectedTags.map((tag) {
                      return Chip(
                        label: Text(tag),
                        backgroundColor: Colors.deepOrange.shade100,
                        labelStyle: TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: Colors.deepOrange,
                          ),
                        ),
                        deleteIcon: Icon(Icons.close, size: 16),
                        onDeleted: () {
                          setState(() {
                            selectedTags.remove(tag);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Annuler',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Veuillez entrer un nom pour le plat'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final db = await DB.database;
                final data = {
                  'name': nameCtrl.text.trim(),
                  'price': double.tryParse(priceCtrl.text.trim()) ?? 0.0,
                  'image': selectedImage?.path ?? '',
                  'description': descCtrl.text.trim(),
                  'tags': selectedTags.join(','),
                  'options': optionsCtrl.text.trim(),
                };

                if (existing == null) {
                  await db.insert('foods', data);
                } else {
                  await db.update('foods', data,
                      where: 'id = ?', whereArgs: [existing['id']]);
                }

                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                _loadFoods();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                'Enregistrer',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteFood(int id) async {
    final db = await DB.database;
    await db.delete('foods', where: 'id=?', whereArgs: [id]);
    _loadFoods();
  }

  bool _imageExists(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return false;
    try {
      return File(imagePath).existsSync();
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F2),
      appBar: AppBar(
        title: const Text(
          'Gérer les plats',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: const Color(0xFFFDF8F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepOrange,
        onPressed: () => _addOrEditFood(),
        child: const Icon(Icons.add, color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      body: foods.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fastfood, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Aucun plat ajouté',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: foods.length,
        itemBuilder: (_, i) {
          final f = foods[i];
          final hasImage = _imageExists(f['image']);
          final tags = (f['tags'] ?? '')
              .toString()
              .split(',')
              .where((e) => e.isNotEmpty)
              .toList();

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey.shade200,
                ),
                child: hasImage
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(f['image']),
                    fit: BoxFit.cover,
                  ),
                )
                    : Icon(
                  Icons.fastfood,
                  size: 30,
                  color: Colors.deepOrange,
                ),
              ),
              title: Text(
                f['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    '${f['price']} €',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (f['options'] != null &&
                      f['options'].toString().isNotEmpty)
                    Text(
                      'Options: ${f['options']}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.deepOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.deepOrange.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.deepOrange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.blue.shade600),
                    onPressed: () => _addOrEditFood(existing: f),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red.shade600),
                    onPressed: () => _deleteFood(f['id']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}