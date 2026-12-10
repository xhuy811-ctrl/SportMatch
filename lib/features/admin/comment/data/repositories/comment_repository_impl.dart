
import 'package:sportmatch/features/admin/comment/data/data/comment_remote_datasource.dart';
import 'package:sportmatch/features/admin/comment/data/model/comment_model.dart';
import 'package:sportmatch/features/admin/comment/domain/entities/comment.dart';
import 'package:sportmatch/features/admin/comment/domain/repositories/comment_repository.dart';

class CommentRepositoryImpl extends CommentRepository {
  final CommentRemoteDatasource commentRemoteDatasource;

  CommentRepositoryImpl(this.commentRemoteDatasource);

  @override
  Future<void> createComment(Comment comment) async {
    CommentModel commentModel = CommentModel.fromEntity(comment);
    await commentRemoteDatasource.add(commentModel);
  }

  @override
  Future<List<Comment>> getCommentById(String restaurantId) async {
    List<CommentModel> comments = await commentRemoteDatasource.getAllById(
      restaurantId,
    );
    return comments;
  }
}
