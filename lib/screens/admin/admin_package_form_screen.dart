import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/menu_package_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/package_image_widget.dart';

class AdminPackageFormScreen extends StatefulWidget {
  const AdminPackageFormScreen({super.key, this.existingPackage});

  final MenuPackageModel? existingPackage;

  @override
  State<AdminPackageFormScreen> createState() => _AdminPackageFormScreenState();
}

class _AdminPackageFormScreenState extends State<AdminPackageFormScreen> {
  static const Color _bgCanvas = Color(0xFFF6F4EF);
  static const Color _cardSurface = Color(0xFFFFFFFF);
  static const Color _inkDark = Color(0xFF181820);
  static const Color _inkMuted = Color(0xFF636374);
  static const Color _goldAccent = Color(0xFFB88E2F);
  static const Color _goldSoft = Color(0xFFFBF5E6);
  static const Color _borderSoft = Color(0xFFE6E0D3);

  static const List<String> _categories = [
    'Buffet',
    'Hi-Tea',
    'Gala Dinner',
    'Seminar Catering',
    'Private Dining',
  ];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _imageUrlController;

  late String _selectedCategory;
  bool _isSaving = false;

  bool get _isEditing => widget.existingPackage != null;

  @override
  void initState() {
    super.initState();
    final pkg = widget.existingPackage;
    _nameController = TextEditingController(text: pkg?.packageName ?? '');
    _priceController = TextEditingController(
      text: pkg != null ? pkg.pricePerGuest.toStringAsFixed(2) : '',
    );
    _descriptionController = TextEditingController(
      text: (pkg?.description.isNotEmpty == true)
          ? pkg!.description
          : (pkg?.coursesSummary ?? ''),
    );
    _imageUrlController = TextEditingController(text: pkg?.imageUrl ?? '');

    if (pkg != null && _categories.contains(pkg.category)) {
      _selectedCategory = pkg.category;
    } else {
      _selectedCategory = _categories.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file != null) {
      setState(() => _imageUrlController.text = file.path);
    }
  }

  Future<void> _savePackage() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<AppProvider>();
    final parsedPrice = double.parse(_priceController.text.trim());
    final descText = _descriptionController.text.trim();

    final pkg = MenuPackageModel(
      packageId: widget.existingPackage?.packageId,
      packageName: _nameController.text.trim(),
      category: _selectedCategory,
      pricePerGuest: parsedPrice,
      description: descText,
      coursesSummary: descText,
      imageUrl: _imageUrlController.text.trim(),
    );

    try {
      await provider.addOrUpdatePackage(pkg);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save package: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgCanvas,
      appBar: AppBar(
        backgroundColor: _bgCanvas,
        elevation: 0,
        foregroundColor: _inkDark,
        title: Text(
          _isEditing ? 'Edit Menu Package' : 'Add Menu Package',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PACKAGE PHOTO',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: _goldAccent,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 170,
                              child: PackageImageWidget(
                                imageUrl: _imageUrlController.text.trim(),
                                width: double.infinity,
                                height: 170,
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _inkDark.withOpacity(0.9),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: _pickImage,
                                icon: const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 16,
                                ),
                                label: const Text(
                                  'Upload Photo',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _imageUrlController,
                        onChanged: (_) => setState(() {}),
                        decoration: _inputDecoration(
                          label: 'Image Path or URL (optional)',
                          hint: 'assets/images/buffet.jpg or https://...',
                          icon: Icons.link_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PACKAGE DETAILS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: _goldAccent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        decoration: _inputDecoration(
                          label: 'Package Name',
                          hint: 'e.g. Royal Buffet Package',
                          icon: Icons.restaurant_menu_rounded,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter a package name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration(
                          label: 'Per-Guest Price (RM)',
                          hint: 'e.g. 45.00',
                          icon: Icons.payments_outlined,
                          prefixText: 'RM ',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Enter price per guest';
                          }
                          final parsed = double.tryParse(v.trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Enter a valid positive amount';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: _inputDecoration(
                          label: 'Category',
                          hint: 'Select category',
                          icon: Icons.category_outlined,
                        ),
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c),
                          ),
                        )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedCategory = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: _inputDecoration(
                          label: 'Description / Courses Summary',
                          hint: 'e.g. 8 courses + free flow drinks',
                          icon: Icons.notes_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          foregroundColor: _inkDark,
                          side: const BorderSide(color: _borderSoft),
                          backgroundColor: _cardSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: _inkDark,
                          foregroundColor: _goldSoft,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _isSaving ? null : _savePackage,
                        child: _isSaving
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Text(
                          _isEditing ? 'Save Changes' : 'Create Package',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefixText,
      prefixIcon: Icon(icon, size: 18, color: _inkMuted),
      filled: true,
      fillColor: _bgCanvas,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderSoft),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _goldAccent, width: 1.4),
      ),
    );
  }
}