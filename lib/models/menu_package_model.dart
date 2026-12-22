class MenuPackageModel {
  final int? packageId;
  final String packageName;
  final String description;
  final String category;
  final double pricePerGuest;
  final String imageUrl;
  final String coursesSummary;

  MenuPackageModel({
    this.packageId,
    required this.packageName,
    required this.description,
    required this.category,
    required this.pricePerGuest,
    required this.imageUrl,
    this.coursesSummary = 'Chef curated multi-course tasting & welcome mocktails',
  });

  Map<String, dynamic> toMap() {
    return {
      'package_id': packageId,
      'package_name': packageName,
      'description': description,
      'category': category,
      'price_per_guest': pricePerGuest,
      'image_url': imageUrl,
      'courses_summary': coursesSummary,
    };
  }

  factory MenuPackageModel.fromMap(Map<String, dynamic> map) {
    return MenuPackageModel(
      packageId: map['package_id'] as int?,
      packageName: map['package_name'] as String,
      description: map['description'] as String,
      category: (map['category'] as String?) ?? 'Fine Dining',
      pricePerGuest: (map['price_per_guest'] as num).toDouble(),
      imageUrl: map['image_url'] as String,
      coursesSummary: (map['courses_summary'] as String?) ?? '',
    );
  }
}
