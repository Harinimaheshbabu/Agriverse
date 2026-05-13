/// Service to provide crop intelligence data with ideal values per crop
class CropIntelligenceService {
  /// Ideal values for different crops
  static const Map<String, Map<String, dynamic>> _cropIdealValues = {
    'Paddy': {
      'idealMoisture': 65.0,
      'idealTemperature': 26.0,
      'idealHumidity': 70.0,
      'idealNPK': {'N': 30, 'P': 20, 'K': 25},
      'growthStages': ['Germination', 'Vegetative', 'Reproductive', 'Maturation'],
    },
    'Cardamom': {
      'idealMoisture': 60.0,
      'idealTemperature': 22.0,
      'idealHumidity': 75.0,
      'idealNPK': {'N': 25, 'P': 15, 'K': 30},
      'growthStages': ['Seedling', 'Vegetative', 'Flowering', 'Fruiting'],
    },
    'Cabbage': {
      'idealMoisture': 70.0,
      'idealTemperature': 18.0,
      'idealHumidity': 65.0,
      'idealNPK': {'N': 35, 'P': 25, 'K': 30},
      'growthStages': ['Germination', 'Seedling', 'Head Formation', 'Maturation'],
    },
    'Cauliflower': {
      'idealMoisture': 70.0,
      'idealTemperature': 18.0,
      'idealHumidity': 65.0,
      'idealNPK': {'N': 35, 'P': 25, 'K': 30},
      'growthStages': ['Germination', 'Seedling', 'Curd Formation', 'Maturation'],
    },
    'Tomato': {
      'idealMoisture': 65.0,
      'idealTemperature': 24.0,
      'idealHumidity': 60.0,
      'idealNPK': {'N': 30, 'P': 20, 'K': 35},
      'growthStages': ['Germination', 'Vegetative', 'Flowering', 'Fruiting'],
    },
    'Potato': {
      'idealMoisture': 70.0,
      'idealTemperature': 20.0,
      'idealHumidity': 70.0,
      'idealNPK': {'N': 25, 'P': 30, 'K': 40},
      'growthStages': ['Sprouting', 'Vegetative', 'Tuber Formation', 'Maturation'],
    },
    'Corn': {
      'idealMoisture': 65.0,
      'idealTemperature': 25.0,
      'idealHumidity': 65.0,
      'idealNPK': {'N': 30, 'P': 20, 'K': 25},
      'growthStages': ['Germination', 'Vegetative', 'Tasseling', 'Maturation'],
    },
    'Wheat': {
      'idealMoisture': 60.0,
      'idealTemperature': 20.0,
      'idealHumidity': 60.0,
      'idealNPK': {'N': 30, 'P': 25, 'K': 20},
      'growthStages': ['Germination', 'Tillering', 'Heading', 'Maturation'],
    },
    'Rice': {
      'idealMoisture': 65.0,
      'idealTemperature': 26.0,
      'idealHumidity': 70.0,
      'idealNPK': {'N': 30, 'P': 20, 'K': 25},
      'growthStages': ['Germination', 'Vegetative', 'Reproductive', 'Maturation'],
    },
  };

  /// Get ideal values for a crop
  static Map<String, dynamic>? getIdealValues(String crop) {
    return _cropIdealValues[crop] ?? _cropIdealValues['Other'];
  }

  /// Get ideal moisture for a crop
  static double getIdealMoisture(String crop) {
    return getIdealValues(crop)?['idealMoisture'] ?? 65.0;
  }

  /// Get ideal temperature for a crop
  static double getIdealTemperature(String crop) {
    return getIdealValues(crop)?['idealTemperature'] ?? 24.0;
  }

  /// Get ideal humidity for a crop
  static double getIdealHumidity(String crop) {
    return getIdealValues(crop)?['idealHumidity'] ?? 65.0;
  }

  /// Get ideal NPK values for a crop
  static Map<String, int> getIdealNPK(String crop) {
    return Map<String, int>.from(
      getIdealValues(crop)?['idealNPK'] ?? {'N': 30, 'P': 20, 'K': 25},
    );
  }

  /// Calculate growth progress percentage based on sowed date and expected harvest date
  static double calculateGrowthProgress({
    required DateTime sowedDate,
    required DateTime expectedHarvestDate,
  }) {
    final now = DateTime.now();
    final totalDays = expectedHarvestDate.difference(sowedDate).inDays;
    final elapsedDays = now.difference(sowedDate).inDays;

    if (totalDays <= 0) return 100.0;
    if (elapsedDays <= 0) return 0.0;
    if (elapsedDays >= totalDays) return 100.0;

    return (elapsedDays / totalDays * 100).clamp(0.0, 100.0);
  }

  /// Determine current growth stage based on progress
  static String getCurrentGrowthStage(String crop, double progress) {
    final stages = getIdealValues(crop)?['growthStages'] as List<dynamic>?;
    if (stages == null || stages.isEmpty) return 'Growing';

    final stageIndex = ((progress / 100) * stages.length).floor();
    return stages[stageIndex.clamp(0, stages.length - 1)].toString();
  }

  /// Get health status based on current vs ideal values
  static String getHealthStatus({
    required double currentMoisture,
    required double idealMoisture,
    required double currentTemperature,
    required double idealTemperature,
  }) {
    final moistureDiff = (currentMoisture - idealMoisture).abs();
    final tempDiff = (currentTemperature - idealTemperature).abs();

    if (moistureDiff <= 10 && tempDiff <= 3) {
      return 'Excellent';
    } else if (moistureDiff <= 15 && tempDiff <= 5) {
      return 'Good';
    } else if (moistureDiff <= 20 && tempDiff <= 8) {
      return 'Fair';
    } else {
      return 'Needs Attention';
    }
  }
}
