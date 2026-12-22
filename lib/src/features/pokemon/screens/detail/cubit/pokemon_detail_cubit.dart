import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_detail_state.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/use_case/detail_use_case.dart';

@injectable
class PokemonDetailCubit extends Cubit<PokemonDetailState> {
  new(this._useCase) : super(const PokemonDetailState.loading());

  final DetailUseCase _useCase;

  Future<void> load(int id) async {
    _emit(const PokemonDetailState.loading());
    final result = await _useCase.getDetail(id);
    _emit(
      result.when(
        success: (fetched) => PokemonDetailSuccess(
          detail: fetched.data,
          isFromCache: fetched.isFromCache,
        ),
        failure: PokemonDetailState.failure,
      ),
    );
  }

  void _emit(PokemonDetailState next) {
    if (!isClosed) emit(next);
  }
}
