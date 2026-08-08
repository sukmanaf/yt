import '../../data/models/category_model.dart';
import '../repositories/video_repository.dart';

class GetCategories {
  final VideoRepository _repository;

  GetCategories(this._repository);

  Future<List<CategoryModel>> execute() {
    return _repository.getCategories();
  }
}
