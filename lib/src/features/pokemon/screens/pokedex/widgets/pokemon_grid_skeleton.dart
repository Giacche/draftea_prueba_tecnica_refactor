import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/src/config/theme/app_radius.dart';
import 'package:pokedex_app/src/config/theme/app_spacing.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/widgets/pokemon_grid.dart';
import 'package:pokedex_app/src/widgets/skeleton.dart';

class PokemonGridSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: pokemonGridDelegate,
      itemCount: 12,
      itemBuilder: (context, index) =>
          const SkeletonBox(borderRadius: AppRadius.borderLg),
    );
  }
}
