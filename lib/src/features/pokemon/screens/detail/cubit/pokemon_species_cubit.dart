import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_species_state.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/use_case/detail_use_case.dart';

/// Loads the species text and evolution line independently of the detail, so
/// a failure here never hides the stats.
@injectable
class PokemonSpeciesCubit extends Cubit<PokemonSpeciesState> {
  new(this._useCase) : super(const PokemonSpeciesState.loading());

  final DetailUseCase _useCase;

  Future<void> load(int id) async {
    _emit(const PokemonSpeciesState.loading());
    final result = await _useCase.getSpecies(id);
    _emit(
      result.when(
        success: (fetched) => PokemonSpeciesSuccess(
          species: fetched.data,
          isFromCache: fetched.isFromCache,
        ),
        failure: PokemonSpeciesState.failure,
      ),
    );
  }

  void _emit(PokemonSpeciesState next) {
    if (!isClosed) emit(next);
  }
}
