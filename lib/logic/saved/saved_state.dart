import 'package:equatable/equatable.dart';

import '../../data/models/note_model.dart';

abstract class SavedState extends Equatable {
  const SavedState();

  @override
  List<Object?> get props => [];
}

class SavedInitial extends SavedState {
  const SavedInitial();
}

class SavedLoading extends SavedState {
  const SavedLoading();
}

class SavedLoaded extends SavedState {
  const SavedLoaded({
    required this.notes,
    required this.savedIds,
  });

  final List<NoteModel> notes;
  final Set<String> savedIds;

  bool isSaved(String noteId) => savedIds.contains(noteId);

  @override
  List<Object?> get props => [notes, savedIds];
}

class SavedError extends SavedState {
  const SavedError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
