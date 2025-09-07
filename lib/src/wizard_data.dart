/// Data model for wizard step information and state.
///
/// This class represents the data and state of a single wizard step,
/// including validation status, completion status, and custom data.
///
/// ## Usage Example:
/// ```dart
/// WizardData(
///   stepId: 'personal_info',
///   title: 'Personal Information',
///   subtitle: 'Enter your personal details',
///   isCompleted: false,
///   isValid: true,
///   data: {'firstName': 'John', 'lastName': 'Doe'},
///   validationErrors: {},
/// )
/// ```
class WizardData {
  /// Creates a [WizardData] instance.
  ///
  /// The [stepId] and [title] parameters are required.
  const WizardData({
    required this.stepId,
    required this.title,
    this.subtitle,
    this.isCompleted = false,
    this.isValid = true,
    this.data = const {},
    this.validationErrors = const {},
    this.isOptional = false,
    this.isSkippable = false,
    this.customProperties = const {},
  });

  /// Unique identifier for the wizard step.
  final String stepId;

  /// Title of the wizard step.
  final String title;

  /// Optional subtitle or description for the wizard step.
  final String? subtitle;

  /// Whether this step has been completed.
  final bool isCompleted;

  /// Whether this step is currently valid.
  final bool isValid;

  /// Custom data associated with this step.
  final Map<String, dynamic> data;

  /// Validation errors for this step.
  final Map<String, String> validationErrors;

  /// Whether this step is optional.
  final bool isOptional;

  /// Whether this step can be skipped.
  final bool isSkippable;

  /// Custom properties for this step.
  final Map<String, dynamic> customProperties;

  /// Creates a copy of this [WizardData] with the given fields replaced.
  WizardData copyWith({
    String? stepId,
    String? title,
    String? subtitle,
    bool? isCompleted,
    bool? isValid,
    Map<String, dynamic>? data,
    Map<String, String>? validationErrors,
    bool? isOptional,
    bool? isSkippable,
    Map<String, dynamic>? customProperties,
  }) {
    return WizardData(
      stepId: stepId ?? this.stepId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      isCompleted: isCompleted ?? this.isCompleted,
      isValid: isValid ?? this.isValid,
      data: data ?? this.data,
      validationErrors: validationErrors ?? this.validationErrors,
      isOptional: isOptional ?? this.isOptional,
      isSkippable: isSkippable ?? this.isSkippable,
      customProperties: customProperties ?? this.customProperties,
    );
  }

  /// Returns true if this step can proceed to the next step.
  bool get canProceed => isValid && (isCompleted || isOptional);

  /// Returns true if this step can be skipped.
  bool get canSkip => isSkippable || isOptional;

  /// Returns the display name for this step.
  String get displayName => title;

  /// Returns the description for this step.
  String get description => subtitle ?? '';

  @override
  String toString() {
    return 'WizardData('
        'stepId: $stepId, '
        'title: $title, '
        'isCompleted: $isCompleted, '
        'isValid: $isValid, '
        'data: $data'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WizardData &&
        other.stepId == stepId &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.isCompleted == isCompleted &&
        other.isValid == isValid &&
        other.data == data &&
        other.validationErrors == validationErrors &&
        other.isOptional == isOptional &&
        other.isSkippable == isSkippable &&
        other.customProperties == customProperties;
  }

  @override
  int get hashCode {
    return Object.hash(
      stepId,
      title,
      subtitle,
      isCompleted,
      isValid,
      data,
      validationErrors,
      isOptional,
      isSkippable,
      customProperties,
    );
  }
}
