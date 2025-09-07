import 'package:flutter/material.dart';
import 'wizard_controller.dart';
import 'wizard_step.dart';
import 'wizard_progress.dart';
import 'wizard_navigation.dart';

/// A comprehensive multi-step wizard widget.
///
/// This widget provides a complete wizard interface with step navigation,
/// progress indication, and customizable styling.
///
/// ## Features:
/// - **Step management**: Automatic step rendering and navigation
/// - **Progress tracking**: Visual progress indicator
/// - **Navigation controls**: Previous, next, skip, and complete buttons
/// - **Customizable styling**: Colors, spacing, and layout options
/// - **Validation support**: Built-in validation and error handling
/// - **Accessibility ready**: Proper semantic structure
///
/// ## Usage Example:
/// ```dart
/// WizardWidget(
///   controller: _wizardController,
///   steps: [
///     WizardStep(
///       data: WizardData(stepId: 'step1', title: 'Step 1'),
///       content: Step1Content(),
///     ),
///     WizardStep(
///       data: WizardData(stepId: 'step2', title: 'Step 2'),
///       content: Step2Content(),
///     ),
///   ],
///   showProgress: true,
///   showNavigation: true,
///   allowSkip: true,
/// )
/// ```
class WizardWidget extends StatefulWidget {
  /// Creates a [WizardWidget] widget.
  ///
  /// The [controller] and [steps] parameters are required.
  const WizardWidget({
    super.key,
    required this.controller,
    required this.steps,
    this.showProgress = true,
    this.showNavigation = true,
    this.allowSkip = true,
    this.progressPosition = ProgressPosition.top,
    this.navigationPosition = NavigationPosition.bottom,
    this.padding = const EdgeInsets.all(16.0),
    this.stepSpacing = 24.0,
    this.progressSpacing = 16.0,
    this.navigationSpacing = 16.0,
    this.backgroundColor,
    this.stepBackgroundColor,
    this.progressColor,
    this.navigationColor,
    this.borderRadius = 12.0,
    this.elevation = 0.0,
    this.shadowColor,
    this.onStepChanged,
    this.onCompleted,
    this.onError,
    this.customProgress,
    this.customNavigation,
  });

  /// Controller for managing wizard state.
  final WizardController controller;

  /// List of wizard steps.
  final List<WizardStep> steps;

  /// Whether to show the progress indicator.
  final bool showProgress;

  /// Whether to show the navigation controls.
  final bool showNavigation;

  /// Whether to allow skipping steps.
  final bool allowSkip;

  /// Position of the progress indicator.
  final ProgressPosition progressPosition;

  /// Position of the navigation controls.
  final NavigationPosition navigationPosition;

  /// Padding around the entire wizard.
  final EdgeInsetsGeometry padding;

  /// Spacing between steps.
  final double stepSpacing;

  /// Spacing around the progress indicator.
  final double progressSpacing;

  /// Spacing around the navigation controls.
  final double navigationSpacing;

  /// Background color of the wizard.
  final Color? backgroundColor;

  /// Background color of individual steps.
  final Color? stepBackgroundColor;

  /// Color of the progress indicator.
  final Color? progressColor;

  /// Color of the navigation controls.
  final Color? navigationColor;

  /// Border radius of the wizard container.
  final double borderRadius;

  /// Elevation of the wizard container.
  final double elevation;

  /// Shadow color of the wizard container.
  final Color? shadowColor;

  /// Called when the current step changes.
  final Function(int index)? onStepChanged;

  /// Called when the wizard is completed.
  final VoidCallback? onCompleted;

  /// Called when an error occurs.
  final Function(String error)? onError;

  /// Custom progress widget.
  final Widget? customProgress;

  /// Custom navigation widget.
  final Widget? customNavigation;

  @override
  State<WizardWidget> createState() => _WizardWidgetState();
}

class _WizardWidgetState extends State<WizardWidget> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    setState(() {});
    widget.onStepChanged?.call(widget.controller.currentStepIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultBackgroundColor =
        widget.backgroundColor ?? theme.colorScheme.surface;
    final defaultShadowColor =
        widget.shadowColor ?? Colors.black.withValues(alpha: 0.1);

    return Container(
      decoration: BoxDecoration(
        color: defaultBackgroundColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        boxShadow: widget.elevation > 0
            ? [
                BoxShadow(
                  color: defaultShadowColor,
                  blurRadius: widget.elevation,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: widget.padding,
        child: Column(
          children: [
            // Progress indicator
            if (widget.showProgress &&
                widget.progressPosition == ProgressPosition.top) ...[
              widget.customProgress ?? _buildProgress(),
              SizedBox(height: widget.progressSpacing),
            ],

            // Current step
            Expanded(
              child: _buildCurrentStep(),
            ),

            // Navigation controls
            if (widget.showNavigation &&
                widget.navigationPosition == NavigationPosition.bottom) ...[
              SizedBox(height: widget.navigationSpacing),
              widget.customNavigation ?? _buildNavigation(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProgress() {
    return WizardProgress(
      controller: widget.controller,
      color: widget.progressColor,
    );
  }

  Widget _buildCurrentStep() {
    final currentIndex = widget.controller.currentStepIndex;

    if (currentIndex < 0 || currentIndex >= widget.steps.length) {
      return const Center(
        child: Text('No step available'),
      );
    }

    final currentStep = widget.steps[currentIndex];

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(currentIndex),
        child: currentStep,
      ),
    );
  }

  Widget _buildNavigation() {
    return WizardNavigation(
      controller: widget.controller,
      allowSkip: widget.allowSkip,
      color: widget.navigationColor,
    );
  }
}

/// Position options for the progress indicator.
enum ProgressPosition {
  /// Progress indicator at the top.
  top,

  /// Progress indicator at the bottom.
  bottom,

  /// No progress indicator.
  none,
}

/// Position options for the navigation controls.
enum NavigationPosition {
  /// Navigation controls at the bottom.
  bottom,

  /// Navigation controls at the top.
  top,

  /// No navigation controls.
  none,
}
