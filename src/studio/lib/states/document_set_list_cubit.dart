// 文档集列表 Cubit：加载 / 刷新文档集列表。
//
// state: { docsets, loading, error }——UI 只读状态，不在此处做业务逻辑。

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/document_set.dart';
import '../repositories/document_repository.dart';

/// 文档集列表状态。
class DocumentSetListState {
  const DocumentSetListState({
    this.docsets = const [],
    this.loading = false,
    this.error,
  });

  final List<DocumentSet> docsets;
  final bool loading;
  final String? error;

  bool get hasError => error != null;

  DocumentSetListState copyWith({
    List<DocumentSet>? docsets,
    bool? loading,
    String? error,
  }) {
    return DocumentSetListState(
      docsets: docsets ?? this.docsets,
      loading: loading ?? this.loading,
      error: error ?? this.error,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentSetListState &&
        other.docsets.length == docsets.length &&
        _sameDocsets(other.docsets, docsets) &&
        other.loading == loading &&
        other.error == error;
  }

  static bool _sameDocsets(List<DocumentSet> a, List<DocumentSet> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(docsets.length, loading, error);
}

/// 文档集列表 Cubit。
class DocumentSetListCubit extends Cubit<DocumentSetListState> {
  DocumentSetListCubit(this._repository)
    : super(const DocumentSetListState());

  final DocumentRepository _repository;

  /// 加载文档集列表（失败保留原列表 + error，供重试）。
  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final List<DocumentSet> docsets = await _repository.loadDocumentSets();
      if (!isClosed) {
        emit(state.copyWith(docsets: docsets, loading: false));
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(loading: false, error: e.toString()));
      }
    }
  }
}
