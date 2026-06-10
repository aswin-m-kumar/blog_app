import 'package:blog_app/features/blog/data/models/blog_model.dart';
import 'package:hive/hive.dart';

abstract interface class BlogLocalDataSource {
  void uploadLocalBlogs({required List<BlogModel> blogs});
  List<BlogModel> loadBlogs();
}

class BlogLocalDataSourceImpl implements BlogLocalDataSource {
  final Box _box;
  BlogLocalDataSourceImpl(this._box);

  @override
  List<BlogModel> loadBlogs() {
    List<BlogModel> blogs = [];
    for (int i = 0; i < _box.length; i++) {
      final data = _box.get(i.toString());
      if (data != null) {
        blogs.add(BlogModel.fromJson(Map<String, dynamic>.from(data)));
      }
    }
    return blogs;
  }

  @override
  void uploadLocalBlogs({required List<BlogModel> blogs}) {
    _box.clear();
    for (int i = 0; i < blogs.length; i++) {
      _box.put(i.toString(), blogs[i].toJson());
    }
  }
}
