/// Service to manage crop harvest date calculations
class CropHarvestService {
  /// Map of crop names to their typical harvest period in days from sowing
  static const Map<String, int> _cropHarvestDays = {
    'Paddy': 120,        // ~4 months
    'Cardamom': 730,    // ~2 years (perennial)
    'Cabbage': 90,      // ~3 months
    'Cauliflower': 80,  // ~2.5 months
    'Tomato': 90,       // ~3 months
    'Potato': 100,      // ~3.5 months
    'Corn': 90,         // ~3 months
    'Wheat': 120,       // ~4 months
    'Rice': 120,        // ~4 months
    'Other': 90,        // Default 3 months
  };

  /// Get expected harvest days for a crop
  /// Returns default of 90 days if crop not found
  static int getHarvestDays(String crop) {
    return _cropHarvestDays[crop] ?? 90;
  }

  /// Calculate expected harvest date based on sowed date and crop type
  /// Returns null if sowedDate is null
  static DateTime? calculateExpectedHarvestDate({
    required String crop,
    DateTime? sowedDate,
  }) {
    if (sowedDate == null) return null;
    
    final harvestDays = getHarvestDays(crop);
    return sowedDate.add(Duration(days: harvestDays));
  }

  /// Calculate days remaining until harvest
  /// Returns null if expectedHarvestDate is null
  /// Returns negative number if harvest date has passed
  static int? getDaysUntilHarvest(DateTime? expectedHarvestDate) {
    if (expectedHarvestDate == null) return null;
    
    final now = DateTime.now();
    final difference = expectedHarvestDate.difference(now);
    return difference.inDays;
  }

  /// Get formatted countdown string
  /// Returns "X days left" or "Harvested" or "Harvest in X days"
  static String getCountdownText(DateTime? expectedHarvestDate) {
    final days = getDaysUntilHarvest(expectedHarvestDate);
    if (days == null) return 'Harvest date not set';
    if (days < 0) return 'Harvested ${-days} days ago';
    if (days == 0) return 'Harvest today!';
    return '$days days left';
  }
}
