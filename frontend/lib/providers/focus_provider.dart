import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/focus_session.dart';
import '../services/focus_session_service.dart';

enum TimerState { initial, running, paused, completed }

enum TimerMode { focus, shortBreak, longBreak }

class FocusProvider with ChangeNotifier {
  final FocusSessionService _service = FocusSessionService();

  List<FocusSession> _sessions = [];
  FocusSession? _selectedSession;
  bool _isLoading = false;
  String? _errorMessage;

  List<FocusSession> get sessions => _sessions;
  FocusSession? get selectedSession => _selectedSession;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Timer State (Akurat berbasis Timestamp)
  Timer? _tickerTimer;
  TimerState _timerState = TimerState.initial;
  TimerMode _timerMode = TimerMode.focus;
  String _currentActivityName = 'Sesi Fokus Mandiri';
  int _targetMinutes = 25;
  int _elapsedSeconds = 0;
  DateTime? _sessionStartTime;
  DateTime? _pauseTime;
  int _accumulatedSecondsBeforePause = 0;
  int _distractionCount = 0;
  bool _hasPendingDistractionAlert = false;
  bool _shouldShowFinishDialog = false;

  TimerState get timerState => _timerState;
  TimerMode get timerMode => _timerMode;
  bool get isRunning => _timerState == TimerState.running;
  bool get isPaused => _timerState == TimerState.paused;
  String get currentActivityName => _currentActivityName;
  int get targetMinutes => _targetMinutes;
  int get elapsedSeconds => _elapsedSeconds;
  DateTime? get sessionStartTime => _sessionStartTime;
  int get distractionCount => _distractionCount;
  bool get hasPendingDistractionAlert => _hasPendingDistractionAlert;
  bool get shouldShowFinishDialog => _shouldShowFinishDialog;

  void markFinishDialogShown() {
    _shouldShowFinishDialog = false;
    notifyListeners();
  }

  int get remainingSeconds {
    final totalTargetSeconds = _targetMinutes * 60;
    final diff = totalTargetSeconds - _elapsedSeconds;
    return diff > 0 ? diff : 0;
  }

  double get timerProgress {
    final totalTargetSeconds = _targetMinutes * 60;
    if (totalTargetSeconds <= 0) return 0.0;
    return (_elapsedSeconds / totalTargetSeconds).clamp(0.0, 1.0);
  }

  double get countdownProgress {
    final totalTargetSeconds = _targetMinutes * 60;
    if (totalTargetSeconds <= 0) return 1.0;
    return (remainingSeconds / totalTargetSeconds).clamp(0.0, 1.0);
  }

  // API Operations
  Future<void> fetchSessions({int? limit}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _sessions = await _service.getSessions(limit: limit);
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> fetchSessionById(String id) async {
    _isLoading = true;
    _selectedSession = null;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedSession = await _service.getSessionById(id);
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  void clearSelectedSession() {
    _selectedSession = null;
    notifyListeners();
  }

  Future<bool> deleteSession(String id) async {
    try {
      await _service.deleteSession(id);
      _sessions.removeWhere((s) => s.id == id);
      if (_selectedSession?.id == id) {
        _selectedSession = null;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Timer Methods
  void configureTimer({
    required String activityName,
    required int targetMinutes,
    TimerMode? mode,
  }) {
    if (_timerState == TimerState.running) return;
    _currentActivityName = activityName;
    _targetMinutes = targetMinutes;
    if (mode != null) {
      _timerMode = mode;
    }
    _elapsedSeconds = 0;
    _accumulatedSecondsBeforePause = 0;
    _sessionStartTime = null;
    _pauseTime = null;
    _timerState = TimerState.initial;
    notifyListeners();
  }

  void startTimer() {
    if (_timerState == TimerState.running) return;

    if (_timerState == TimerState.initial) {
      _sessionStartTime = DateTime.now();
      _accumulatedSecondsBeforePause = 0;
    } else if (_timerState == TimerState.paused && _pauseTime != null) {
      _sessionStartTime = DateTime.now();
    }

    _timerState = TimerState.running;
    _startPeriodicTicker();
    notifyListeners();
  }

  void _startPeriodicTicker() {
    _tickerTimer?.cancel();
    _tickerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sessionStartTime != null && _timerState == TimerState.running) {
        final currentRunDuration = DateTime.now().difference(_sessionStartTime!).inSeconds;
        _elapsedSeconds = _accumulatedSecondsBeforePause + currentRunDuration;

        final targetSec = _targetMinutes * 60;
        if (_elapsedSeconds >= targetSec) {
          _timerState = TimerState.completed;
          _shouldShowFinishDialog = true;
          _tickerTimer?.cancel();
        }
        notifyListeners();
      }
    });
  }

  void pauseTimer() {
    if (_timerState != TimerState.running) return;

    _tickerTimer?.cancel();
    _pauseTime = DateTime.now();
    if (_sessionStartTime != null) {
      _accumulatedSecondsBeforePause += _pauseTime!.difference(_sessionStartTime!).inSeconds;
      _elapsedSeconds = _accumulatedSecondsBeforePause;
    }
    _timerState = TimerState.paused;
    notifyListeners();
  }

  void resumeTimer() {
    if (_timerState != TimerState.paused) return;
    startTimer();
  }

  void stopAndCompleteTimer() {
    _tickerTimer?.cancel();
    if (_timerState == TimerState.running && _sessionStartTime != null) {
      _accumulatedSecondsBeforePause += DateTime.now().difference(_sessionStartTime!).inSeconds;
      _elapsedSeconds = _accumulatedSecondsBeforePause;
    }
    _timerState = TimerState.completed;
    _shouldShowFinishDialog = true;
    notifyListeners();
  }

  void recordDistraction() {
    if (_timerState == TimerState.running || _timerState == TimerState.paused) {
      _distractionCount++;
      _hasPendingDistractionAlert = true;
      notifyListeners();
    }
  }

  void clearDistractionAlert() {
    _hasPendingDistractionAlert = false;
    notifyListeners();
  }

  void resetTimer() {
    _tickerTimer?.cancel();
    _timerState = TimerState.initial;
    _elapsedSeconds = 0;
    _accumulatedSecondsBeforePause = 0;
    _sessionStartTime = null;
    _pauseTime = null;
    _distractionCount = 0;
    _hasPendingDistractionAlert = false;
    _shouldShowFinishDialog = false;
    notifyListeners();
  }

  Future<FocusSession?> saveCurrentSession({
    required int concentrationLevel,
    required String notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    String finalNotes = notes.trim();
    if (_distractionCount > 0) {
      final distractionNote = 'Tercatat $_distractionCount kali keluar/meninggalkan aplikasi saat sesi fokus.';
      finalNotes = finalNotes.isNotEmpty ? '$finalNotes\n\n$distractionNote' : distractionNote;
    }

    final actualMinutes = (_elapsedSeconds / 60).ceil();
    final sessionToSave = FocusSession(
      id: '',
      userId: '',
      activityName: _currentActivityName,
      startTime: _sessionStartTime ?? DateTime.now().subtract(Duration(seconds: _elapsedSeconds)),
      endTime: DateTime.now(),
      durationMinutes: actualMinutes > 0 ? actualMinutes : 1,
      targetDurationMinutes: _targetMinutes,
      concentrationLevel: concentrationLevel,
      notes: finalNotes,
      status: 'completed',
      createdAt: DateTime.now(),
    );

    try {
      final saved = await _service.createSession(sessionToSave);
      _sessions.insert(0, saved);
      resetTimer();
      _isLoading = false;
      notifyListeners();
      return saved;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    super.dispose();
  }
}
