import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/note_repository.dart';
import 'saved_event.dart';
import 'saved_state.dart';

class SavedBloc extends Bloc<SavedEvent, SavedState> {
  SavedBloc({required NoteRepository noteRepository})
      : _repository = noteRepository,
        super(const SavedInitial()) {
    on<LoadSavedNotes>(_onLoadSavedNotes);
    on<ToggleSaveNote>(_onToggleSaveNote);
    on<RemoveSavedNote>(_onRemoveSavedNote);
  }

  final NoteRepository _repository;

  Future<void> _onLoadSavedNotes(
    LoadSavedNotes event,
    Emitter<SavedState> emit,
  ) async {
    emit(const SavedLoading());
    try {
      final notes = await _repository.getSavedNotes();
      emit(
        SavedLoaded(
          notes: notes,
          savedIds: notes.map((n) => n.id).toSet(),
        ),
      );
    } catch (e) {
      emit(SavedError('Failed to load saved notes: $e'));
    }
  }

  Future<void> _onToggleSaveNote(
    ToggleSaveNote event,
    Emitter<SavedState> emit,
  ) async {
    try {
      if (_repository.isNoteSaved(event.note.id)) {
        await _repository.removeSavedNote(event.note.id);
      } else {
        await _repository.saveNote(event.note);
      }
      final notes = await _repository.getSavedNotes();
      emit(
        SavedLoaded(
          notes: notes,
          savedIds: notes.map((n) => n.id).toSet(),
        ),
      );
    } catch (e) {
      emit(SavedError('Failed to update saved notes: $e'));
    }
  }

  Future<void> _onRemoveSavedNote(
    RemoveSavedNote event,
    Emitter<SavedState> emit,
  ) async {
    try {
      await _repository.removeSavedNote(event.noteId);
      final notes = await _repository.getSavedNotes();
      emit(
        SavedLoaded(
          notes: notes,
          savedIds: notes.map((n) => n.id).toSet(),
        ),
      );
    } catch (e) {
      emit(SavedError('Failed to remove saved note: $e'));
    }
  }
}
