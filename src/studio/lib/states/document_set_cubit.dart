// 当前文档集 Cubit：单页状态——章节目录 + 当前章节 + 阅读/编辑模式 + 保存。
//
// 用户旅程：加载文档集（章节目录）→ 默认进阅读器（自动选中第一章）
// → 切换编辑 → 草稿更新（updateContent）→ 保存（Repository 持久化 → 回阅读）。
//
// state: { docset, chapters, currentChapter, mode(reading/editing), isSaving, error }

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/document.dart';
import '../models/document_set.dart';
import '../repositories/document_repository.dart';

/// 文档集页模式：阅读（默认）/ 编辑。
enum DocumentSetMode { reading, editing }

/// 当前文档集状态。
class DocumentSetState {
  const DocumentSetState({
    this.docset,
    this.currentChapter,
    this.mode = DocumentSetMode.reading,
    this.draftContent,
    this.isSaving = false,
    this.error,
  });

  /// 文档集（含章节目录）；null = 尚未加载 / 加载失败。
  final DocumentSet? docset;

  /// 当前章节（含正文）；null = 尚未选中。
  final Document? currentChapter;

  /// 阅读 / 编辑模式。
  final DocumentSetMode mode;

  /// 编辑中草稿（未保存内容）；仅编辑模式有效。
  final String? draftContent;

  /// 保存中。
  final bool isSaving;

  final String? error;

  List<DocumentRef> get chapters => docset?.sortedChapters ?? const [];

  DocumentSetState copyWith({
    DocumentSet? docset,
    Document? currentChapter,
    DocumentSetMode? mode,
    String? draftContent,
    bool? isSaving,
    String? error,
    bool clearError = false,
  }) {
    return DocumentSetState(
      docset: docset ?? this.docset,
      currentChapter: currentChapter ?? this.currentChapter,
      mode: mode ?? this.mode,
      draftContent: draftContent ?? this.draftContent,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentSetState &&
        other.docset?.id == docset?.id &&
        other.currentChapter?.id == currentChapter?.id &&
        other.mode == mode &&
        other.draftContent == draftContent &&
        other.isSaving == isSaving &&
        other.error == error;
  }

  @override
  int get hashCode =>
      Object.hash(docset?.id, currentChapter?.id, mode, draftContent, isSaving, error);
}

/// 当前文档集 Cubit。
class DocumentSetCubit extends Cubit<DocumentSetState> {
  DocumentSetCubit(this._repository) : super(const DocumentSetState());

  final DocumentRepository _repository;

  /// 加载文档集（含章节目录），默认选中第一章进入阅读器。
  Future<void> load(String id) async {
    emit(state.copyWith(error: null, clearError: true));
    try {
      final DocumentSet docset = await _repository.loadDocumentSet(id);
      emit(state.copyWith(docset: docset));
      final List<DocumentRef> chapters = docset.sortedChapters;
      if (chapters.isNotEmpty) {
        await selectChapter(chapters.first.id);
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(error: e.toString()));
      }
    }
  }

  /// 选择章节：加载正文 → 回阅读模式（丢弃未保存草稿）。
  Future<void> selectChapter(String docId) async {
    final DocumentSet? docset = state.docset;
    if (docset == null) {
      return;
    }
    emit(state.copyWith(error: null, clearError: true));
    try {
      final Document document = await _repository.loadDocument(docset.id, docId);
      if (!isClosed) {
        emit(
          state.copyWith(
            currentChapter: document,
            mode: DocumentSetMode.reading,
            draftContent: document.content,
            error: null,
            clearError: true,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(error: e.toString()));
      }
    }
  }

  /// 阅读 → 编辑模式（草稿 = 当前内容）。
  void enterEdit() {
    final Document? chapter = state.currentChapter;
    if (chapter == null) {
      return;
    }
    emit(
      state.copyWith(
        mode: DocumentSetMode.editing,
        draftContent: chapter.content,
      ),
    );
  }

  /// 编辑 → 阅读模式（未保存修改丢弃）。
  void exitEdit() {
    emit(state.copyWith(mode: DocumentSetMode.reading));
  }

  /// 编辑中内容更新（草稿状态，未持久化）。
  void updateContent(String text) {
    if (state.mode != DocumentSetMode.editing) {
      return;
    }
    emit(state.copyWith(draftContent: text));
  }

  /// 保存生效：Repository 持久化 → 回阅读模式 + 内容更新。
  Future<void> save() async {
    final Document? chapter = state.currentChapter;
    final String? draft = state.draftContent;
    if (chapter == null || draft == null || state.mode != DocumentSetMode.editing) {
      return;
    }
    emit(state.copyWith(isSaving: true, error: null, clearError: true));
    try {
      final Document updated = chapter.copyWith(content: draft);
      await _repository.saveDocument(updated);
      if (!isClosed) {
        emit(
          state.copyWith(
            currentChapter: updated,
            mode: DocumentSetMode.reading,
            draftContent: updated.content,
            isSaving: false,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, error: e.toString()));
      }
    }
  }
}
