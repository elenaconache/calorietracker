import 'dart:async';
import 'package:calorietracker/feature/auth/domain/auth_repository.dart';
import 'package:calorietracker/feature/diary/domain/diary_state_extension.dart';
import 'package:calorietracker/feature/diary/logic/diary_event.dart';
import 'package:calorietracker/shared/data/helper/async_state.dart';
import 'package:calorietracker/shared/data/helper/failure.dart';
import 'package:calorietracker/shared/data/model/diary_entry.dart';
import 'package:calorietracker/shared/data/model/meal.dart';
import 'package:calorietracker/shared/data/model/meal_entries_list.dart';
import 'package:calorietracker/shared/data/model/user.dart';
import 'package:calorietracker/shared/data/service/database/diary_entry_repository.dart';
import 'package:calorietracker/shared/data/service/database/diary_logging_service.dart';
import 'package:calorietracker/shared/data/service/date_change_service.dart';
import 'package:calorietracker/shared/data/service/logging_service.dart';
import 'package:calorietracker/shared/extension/local_diary_entry_list_extension.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'diary_state.dart';
part 'diary_bloc.freezed.dart';

@injectable
class DiaryBloc extends Bloc<DiaryEvent, DiaryState> {
  final AuthRepository _authRepository;
  final DiaryEntryRepository _diaryEntryRepository;
  final DiaryLoggingService _diaryLoggingService;
  final LoggingService _loggingService;
  final DateChangeService _dateChangeService;

  StreamSubscription<List<MealEntriesList>>? _diarySubscription;

  DiaryBloc(this._authRepository, this._diaryEntryRepository, this._diaryLoggingService, this._loggingService, this._dateChangeService)
    : super(InitialDiaryState(selectedDay: DateTime.now(), selectedDayMealEntries: AsyncState.initial())) {
    on<DiaryEvent>((event, emit) async {
      await event.when(
        toggleMacroPercentage: () async => await _onToggleMacroPercentage(emit),
        requestAuthSubscription: () async => await _onAuthSubscriptionRequested(emit),
        selectDay: (date) async => await _onDaySelected(date, emit),
        enterEditMode: () async => await _onEnterEditMode(emit),
        exitEditMode: () async => await _onExitEditMode(emit),
        removeSingleDiaryEntry: (localId) async => _onRemoveEntry(localId),
        removeCheckedDiaryEntries: () async => await _onRemoveCheckedEntries(emit),
        dayCheckChanged: (bool? checked) async => await _onDayCheckChanged(checked, emit),
        mealCheckChanged: (bool? checked, Meal meal) async => await _onMealCheckChanged(checked, meal, emit),
        diaryEntryCheckChanged: (bool checked, DiaryEntry entry) async => await _onEntryCheckChanged(checked, entry, emit),
        refreshDiary: () async => await _onDiaryRefresh(emit),
        dayChanged: () async => await _onAppDateChanged(emit),
        requestAppDateSubscription: () async => await _onAppDateSubscriptionRequested(emit),
      );
    });
  }

  FutureOr<void> _onToggleMacroPercentage(Emitter<DiaryState> emit) {
    emit(state.copyWith(macrosPercentageEnabled: !state.macrosPercentageEnabled));
  }

  Future<void> _onAuthSubscriptionRequested(Emitter<DiaryState> emit) async {
    // Listen for auth changes and fetch diary data when user is available
    await emit.forEach(
      _authRepository.selectedUserStream,
      onData: (user) {
        if (user == null) {
          _loggingService.info('Null user');
          return state.copyWith(selectedDayMealEntries: AsyncState.failure(GeneralFailure(message: 'Null user')));
        }
        // When we have a user, fetch diary data for the current day
        add(DiaryEvent.selectDay(date: state.selectedDay));
        return state;
      },
      onError: (error, stackTrace) {
        _loggingService.handle(error, stackTrace);
        return state.copyWith(selectedDayMealEntries: AsyncState.failure(GeneralFailure(message: 'Error in user stream')));
      },
    );
  }

  Future<void> _onDaySelected(DateTime date, Emitter<DiaryState> emit) async {
    emit(state.copyWith(selectedDay: date));
    await _subscribeToCurrentUserDiary(emit, _authRepository.selectedUser!);
  }

  Future<void> _subscribeToCurrentUserDiary(Emitter<DiaryState> emit, User user) async {
    await _diarySubscription?.cancel();

    _diarySubscription = _diaryEntryRepository
        .watchDisplayDiaryEntries(date: state.selectedDay, username: user.username)
        .map((localDiaryEntries) => localDiaryEntries.mealEntriesList)
        .listen(
          (_) {
            if (!isClosed) {
              add(DiaryEvent.refreshDiary());
            }
          },
          onError: (error, stackTrace) {
            _loggingService.handle(error, stackTrace);
          },
        );
  }

  @override
  Future<void> close() {
    _diarySubscription?.cancel();
    return super.close();
  }

  Future<void> _onEnterEditMode(Emitter<DiaryState> emit) async {
    emit(state.copyWith(editMode: true));
  }

  Future<void> _onExitEditMode(Emitter<DiaryState> emit) async {
    emit(state.copyWith(editMode: false, checkedEntries: []));
  }

  void _onRemoveEntry(int localId) {
    _diaryLoggingService.markDeletedDiaryEntryLocally(localId: localId);
  }

  Future<void> _onRemoveCheckedEntries(Emitter<DiaryState> emit) async {
    final checkedEntries = state.checkedEntries;

    await _diaryLoggingService.deleteDiaryEntries(entries: checkedEntries);
    emit(state.copyWith(checkedEntries: [], editMode: false));
  }

  Future<void> _onDayCheckChanged(bool? checked, Emitter<DiaryState> emit) async {
    final List<DiaryEntry> checkedEntries;
    if (checked ?? false) {
      checkedEntries = state.dayEntries;
    } else {
      checkedEntries = [];
    }
    emit(state.copyWith(checkedEntries: checkedEntries));
  }

  Future<void> _onMealCheckChanged(bool? checked, Meal meal, Emitter<DiaryState> emit) async {
    var currentlyChecked = List<DiaryEntry>.from(state.checkedEntries);
    if (checked ?? false) {
      final newlyChecked = state
          .getMealEntries(meal: meal)
          .where((entry) => currentlyChecked.none((checkedEntry) => entry.localId == checkedEntry.localId));
      currentlyChecked.addAll(newlyChecked);
    } else {
      final alreadyChecked = state
          .getMealEntries(meal: meal)
          .where((entry) => currentlyChecked.any((checkedEntry) => entry.localId == checkedEntry.localId));
      currentlyChecked.removeWhere((element) => alreadyChecked.any((checkedEntry) => checkedEntry.localId == element.localId));
    }
    emit(state.copyWith(checkedEntries: currentlyChecked));
  }

  Future<void> _onEntryCheckChanged(bool checked, DiaryEntry entry, Emitter<DiaryState> emit) async {
    var currentlyChecked = List<DiaryEntry>.from(state.checkedEntries);
    if (checked) {
      currentlyChecked.add(entry);
    } else {
      currentlyChecked.removeWhere((element) => element.localId == entry.localId);
    }
    emit(state.copyWith(checkedEntries: currentlyChecked));
  }

  Future<void> _onDiaryRefresh(Emitter<DiaryState> emit) async {
    emit(state.copyWith(selectedDayMealEntries: AsyncState.loading()));
    final username = _authRepository.selectedUser?.username;
    try {
      final entries = _diaryEntryRepository.getDisplayDiaryEntries(date: state.selectedDay, username: username!);
      emit(state.copyWith(selectedDayMealEntries: AsyncState.success(entries.mealEntriesList)));
    } catch (e, stack) {
      _loggingService.handle(e, stack);
      emit(state.copyWith(selectedDayMealEntries: AsyncState.failure(GeneralFailure(message: 'Error in display-ready local diary entries stream'))));
    }
  }

  Future<void> _onAppDateChanged(Emitter<DiaryState> emit) async {
    // This will force a refresh of today's diary data
    final today = DateTime.now();
    if (today != state.selectedDay) {
      emit(state.copyWith(selectedDay: today));
      await _subscribeToCurrentUserDiary(emit, _authRepository.selectedUser!);
    }
  }

  Future<void> _onAppDateSubscriptionRequested(Emitter<DiaryState> emit) async {
    await emit.forEach(
      _dateChangeService.dateChangeStream,
      onData: (date) {
        add(DiaryEvent.selectDay(date: date));
        return state;
      },
      onError: (error, stackTrace) {
        _loggingService.handle(error, stackTrace);
        return state;
      },
    );
  }
}
