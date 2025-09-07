import 'package:flutter/material.dart';
import 'wizard_data.dart';

/// A controller for managing multi-step wizard state and navigation.
///
/// This controller provides methods to navigate between wizard steps,
/// manage step data, validation, and completion status.
///
/// ## Features:
/// - **Step navigation**: Next, previous, and jump to specific steps
/// - **Data management**: Store and retrieve step data
/// - **Validation tracking**: Track validation status for each step
/// - **Completion tracking**: Track which steps are completed
/// - **Callbacks**: Notify listeners of step changes and completion
///
/// ## Usage Example:
/// ```dart
/// final controller = WizardController(
///   steps: [
///     WizardData(stepId: 'step1', title: 'Step 1'),
///     WizardData(stepId: 'step2', title: 'Step 2'),
///     WizardData(stepId: 'step3', title: 'Step 3'),
///   ],
///   onStepChanged: (index, data) => print('Step $index: ${data.title}'),
///   onCompleted: () => _navigateToSuccessScreen(),
/// );
///
/// // Navigate to next step
/// controller.nextStep();
///
/// // Update step data
/// controller.updateStepData('step1', {'name': 'John'});
/// ```
class WizardController extends ChangeNotifier {
  /// Creates a [WizardController].
  ///
  /// The [steps] parameter is required.
  WizardController({
    required this.steps,
    this.onStepChanged,
    this.onCompleted,
    this.onPrevious,
    this.onNext,
    this.onDataChanged,
    this.onValidationChanged,
    this.allowSkip = false,
    this.requireValidation = true,
    this.autoComplete = true,
  }) : _currentStepIndex = 0 {
    _initializeSteps();
  }

  /// List of wizard steps.
  final List<WizardData> steps;

  /// Called when the current step changes.
  final Function(int index, WizardData data)? onStepChanged;

  /// Called when the wizard is completed.
  final VoidCallback? onCompleted;

  /// Called when navigating to previous step.
  final Function(int index, WizardData data)? onPrevious;

  /// Called when navigating to next step.
  final Function(int index, WizardData data)? onNext;

  /// Called when step data changes.
  final Function(String stepId, Map<String, dynamic> data)? onDataChanged;

  /// Called when step validation changes.
  final Function(String stepId, bool isValid)? onValidationChanged;

  /// Whether steps can be skipped.
  final bool allowSkip;

  /// Whether validation is required before proceeding.
  final bool requireValidation;

  /// Whether to automatically complete the wizard when reaching the last step.
  final bool autoComplete;

  int _currentStepIndex;
  Map<String, WizardData> _stepData = {};

  /// Current step index (0-based).
  int get currentStepIndex => _currentStepIndex;

  /// Total number of steps.
  int get totalSteps => steps.length;

  /// Current step data.
  WizardData get currentStep => steps[_currentStepIndex];

  /// Whether there is a previous step.
  bool get hasPrevious => _currentStepIndex > 0;

  /// Whether there is a next step.
  bool get hasNext => _currentStepIndex < totalSteps - 1;

  /// Whether this is the first step.
  bool get isFirstStep => _currentStepIndex == 0;

  /// Whether this is the last step.
  bool get isLastStep => _currentStepIndex == totalSteps - 1;

  /// Whether the wizard is completed.
  bool get isCompleted =>
      _currentStepIndex == totalSteps - 1 && _isCurrentStepValid();

  /// Whether the current step is valid.
  bool get isCurrentStepValid => _isCurrentStepValid();

  /// Whether the current step is completed.
  bool get isCurrentStepCompleted => _isCurrentStepCompleted();

  /// Progress percentage (0.0 to 1.0).
  double get progress => (_currentStepIndex + 1) / totalSteps;

  /// Number of completed steps.
  int get completedStepsCount {
    int count = 0;
    for (int i = 0; i <= _currentStepIndex; i++) {
      if (_isStepCompleted(i)) count++;
    }
    return count;
  }

  /// Number of valid steps.
  int get validStepsCount {
    int count = 0;
    for (int i = 0; i <= _currentStepIndex; i++) {
      if (_isStepValid(i)) count++;
    }
    return count;
  }

  void _initializeSteps() {
    for (final step in steps) {
      _stepData[step.stepId] = step;
    }
  }

  /// Navigate to the next step.
  ///
  /// Returns true if navigation was successful, false otherwise.
  Future<bool> nextStep() async {
    if (!hasNext) {
      if (autoComplete) {
        complete();
      }
      return false;
    }

    if (!_canProceedToNext()) {
      return false;
    }

    _currentStepIndex++;
    _notifyStepChanged();
    onNext?.call(_currentStepIndex, currentStep);
    return true;
  }

  /// Navigate to the previous step.
  ///
  /// Returns true if navigation was successful, false otherwise.
  Future<bool> previousStep() async {
    if (!hasPrevious) {
      return false;
    }

    _currentStepIndex--;
    _notifyStepChanged();
    onPrevious?.call(_currentStepIndex, currentStep);
    return true;
  }

  /// Jump to a specific step.
  ///
  /// Returns true if navigation was successful, false otherwise.
  Future<bool> jumpToStep(int stepIndex) async {
    if (stepIndex < 0 ||
        stepIndex >= totalSteps ||
        stepIndex == _currentStepIndex) {
      return false;
    }

    _currentStepIndex = stepIndex;
    _notifyStepChanged();
    return true;
  }

  /// Jump to a specific step by ID.
  ///
  /// Returns true if navigation was successful, false otherwise.
  Future<bool> jumpToStepById(String stepId) async {
    final stepIndex = steps.indexWhere((step) => step.stepId == stepId);
    if (stepIndex == -1) {
      return false;
    }

    return jumpToStep(stepIndex);
  }

  /// Skip the current step.
  ///
  /// Returns true if skip was successful, false otherwise.
  Future<bool> skipCurrentStep() async {
    if (!allowSkip || !currentStep.canSkip) {
      return false;
    }

    return nextStep();
  }

  /// Complete the wizard.
  void complete() {
    onCompleted?.call();
  }

  /// Reset the wizard to the first step.
  void reset() {
    _currentStepIndex = 0;
    _stepData.clear();
    _initializeSteps();
    _notifyStepChanged();
  }

  /// Update data for a specific step.
  void updateStepData(String stepId, Map<String, dynamic> data) {
    final step = _stepData[stepId];
    if (step != null) {
      final updatedStep = step.copyWith(data: data);
      _stepData[stepId] = updatedStep;
      onDataChanged?.call(stepId, data);
      notifyListeners();
    }
  }

  /// Update validation status for a specific step.
  void updateStepValidation(String stepId, bool isValid,
      {Map<String, String>? errors}) {
    final step = _stepData[stepId];
    if (step != null) {
      final updatedStep = step.copyWith(
        isValid: isValid,
        validationErrors: errors ?? step.validationErrors,
      );
      _stepData[stepId] = updatedStep;
      onValidationChanged?.call(stepId, isValid);
      notifyListeners();
    }
  }

  /// Mark a specific step as completed.
  void markStepCompleted(String stepId, {Map<String, dynamic>? data}) {
    final step = _stepData[stepId];
    if (step != null) {
      final updatedStep = step.copyWith(
        isCompleted: true,
        data: data ?? step.data,
      );
      _stepData[stepId] = updatedStep;
      notifyListeners();
    }
  }

  /// Get data for a specific step.
  Map<String, dynamic>? getStepData(String stepId) {
    return _stepData[stepId]?.data;
  }

  /// Get validation status for a specific step.
  bool? getStepValidation(String stepId) {
    return _stepData[stepId]?.isValid;
  }

  /// Get completion status for a specific step.
  bool? getStepCompletion(String stepId) {
    return _stepData[stepId]?.isCompleted;
  }

  /// Get all step data as a map.
  Map<String, Map<String, dynamic>> getAllStepData() {
    final result = <String, Map<String, dynamic>>{};
    for (final entry in _stepData.entries) {
      result[entry.key] = entry.value.data;
    }
    return result;
  }

  bool _canProceedToNext() {
    if (!requireValidation) return true;

    final currentStepData = _stepData[currentStep.stepId];
    if (currentStepData == null) return true;

    return currentStepData.canProceed;
  }

  bool _isCurrentStepValid() {
    final stepData = _stepData[currentStep.stepId];
    return stepData?.isValid ?? true;
  }

  bool _isCurrentStepCompleted() {
    final stepData = _stepData[currentStep.stepId];
    return stepData?.isCompleted ?? false;
  }

  bool _isStepValid(int stepIndex) {
    if (stepIndex < 0 || stepIndex >= totalSteps) return false;
    final stepData = _stepData[steps[stepIndex].stepId];
    return stepData?.isValid ?? true;
  }

  bool _isStepCompleted(int stepIndex) {
    if (stepIndex < 0 || stepIndex >= totalSteps) return false;
    final stepData = _stepData[steps[stepIndex].stepId];
    return stepData?.isCompleted ?? false;
  }

  void _notifyStepChanged() {
    notifyListeners();
    onStepChanged?.call(_currentStepIndex, currentStep);
  }
}
