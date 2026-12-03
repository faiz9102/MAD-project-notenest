import 'package:equatable/equatable.dart';

import '../../data/models/note_model.dart';

abstract class SavedEvent extends Equatable {
  const SavedEvent();

  @override
  List<Object?> get props => [];
}

class LoadSavedNotes extends SavedEvent {
  const LoadSavedNotes();
}

class ToggleSaveNote extends SavedEvent {
  const ToggleSaveNote(this.note);

  final NoteModel note;

  @override
  List<Object?> get props => [note];
}

class RemoveSavedNote extends SavedEvent {
  const RemoveSavedNote(this.noteId);

  final String noteId;

  @override
  List<Object?> get props => [noteId];
}
