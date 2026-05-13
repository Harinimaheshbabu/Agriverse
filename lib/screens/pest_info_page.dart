import 'package:flutter/material.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import '../theme/theme.dart';

class PestDiseasePage extends StatelessWidget {
  const PestDiseasePage({super.key});

  // FINAL DATA WITH CAUSE + EFFECT
  final List<Map<String, String>> pests = const [
    {
      "name": "Aphids",
      "image": "assets/pests/aphids.png",
      "cause": "Sap sucking insects.",
      "effect": "Leaves curl & turn yellow."
    },
    {
      "name": "Brown Sting Bug",
      "image": "assets/pests/brown_sting.png",
      "cause": "Piercing toxin feeding.",
      "effect": "Spots & yield reduction."
    },
    {
      "name": "Caterpillar",
      "image": "assets/pests/caterpillar.png",
      "cause": "Chews tender leaves.",
      "effect": "Holes & defoliation."
    },
    {
      "name": "Codling Moth",
      "image": "assets/pests/codling_moth.png",
      "cause": "Larvae bore inside fruits.",
      "effect": "Fruit rot & drop."
    },
    {
      "name": "Alternaria Leaf Spot",
      "image": "assets/pests/alternaria.png",
      "cause": "Fungal moisture infection.",
      "effect": "Brown leaf lesions."
    },
    {
      "name": "Anthracnose",
      "image": "assets/pests/anthracnose.png",
      "cause": "Spread in humid climate.",
      "effect": "Fruit rot & yield loss."
    },
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.pestDiseases,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pests.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,          // 2 columns like sample
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.72,     // adjusts height alignment
          ),
          itemBuilder: (context, index) {
            final item = pests[index];

            final l10n = AppLocalizations.of(context)!;
            final colorScheme = Theme.of(context).colorScheme;

            return Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  // IMAGE BOX
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.asset(
                      item["image"]!,
                      height: 110,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // NAME
                  Text(
                    item["name"]!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // CAUSE
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      "${l10n.cause} ${item["cause"]!}",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // EFFECT
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      "${l10n.effect} ${item["effect"]!}",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        color: colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
