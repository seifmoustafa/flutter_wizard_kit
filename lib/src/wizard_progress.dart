import 'package:flutter/material.dart';
import 'wizard_controller.dart';

/// A customizable progress indicator for multi-step wizards.
///
/// This widget displays the current progress of a wizard with various
/// visual styles and customization options.
///
/// ## Features:
/// - **Multiple styles**: Linear, circular, and step-based progress
/// - **Customizable appearance**: Colors, sizes, and animations
/// - **Real-time updates**: Automatically updates with wizard progress
/// - **Accessibility ready**: Proper semantic structure
///
/// ## Usage Example:
/// ```dart
/// WizardProgress(
///   controller: _wizardController,
///   style: ProgressStyle.linear,
///   color: Colors.blue,
///   backgroundColor: Colors.grey.shade300,
///   height: 8.0,
///   borderRadius: 4.0,
/// )
/// ```
class WizardProgress extends StatelessWidget {
  /// Creates a [WizardProgress] widget.
  ///
  /// The [controller] parameter is required.
  const WizardProgress({
    super.key,
    required this.controller,
    this.style = ProgressStyle.linear,
    this.color,
    this.backgroundColor,
    this.height = 8.0,
    this.width,
    this.borderRadius = 4.0,
    this.showPercentage = false,
    this.showStepNumbers = false,
    this.animationDuration = const Duration(milliseconds: 300),
    this.padding = const EdgeInsets.all(16.0),
    this.textStyle,
    this.textColor,
  });

  /// Controller for the wizard.
  final WizardController controller;

  /// Style of the progress indicator.
  final ProgressStyle style;

  /// Color of the progress indicator.
  final Color? color;

  /// Background color of the progress indicator.
  final Color? backgroundColor;

  /// Height of the progress indicator.
  final double height;

  /// Width of the progress indicator.
  final double? width;

  /// Border radius of the progress indicator.
  final double borderRadius;

  /// Whether to show percentage text.
  final bool showPercentage;

  /// Whether to show step numbers.
  final bool showStepNumbers;

  /// Duration of progress animations.
  final Duration animationDuration;

  /// Padding around the progress indicator.
  final EdgeInsetsGeometry padding;

  /// Custom text style for progress text.
  final TextStyle? textStyle;

  /// Color of the progress text.
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultColor = color ?? theme.colorScheme.primary;
    final defaultBackgroundColor =
        backgroundColor ?? theme.colorScheme.surfaceVariant;
    final defaultTextColor = textColor ?? theme.colorScheme.onSurface;

    return Padding(
      padding: padding,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          switch (style) {
            case ProgressStyle.linear:
              return _buildLinearProgress(
                theme,
                defaultColor,
                defaultBackgroundColor,
                defaultTextColor,
              );
            case ProgressStyle.circular:
              return _buildCircularProgress(
                theme,
                defaultColor,
                defaultBackgroundColor,
                defaultTextColor,
              );
            case ProgressStyle.steps:
              return _buildStepsProgress(
                theme,
                defaultColor,
                defaultBackgroundColor,
                defaultTextColor,
              );
          }
        },
      ),
    );
  }

  Widget _buildLinearProgress(
    ThemeData theme,
    Color progressColor,
    Color backgroundColor,
    Color textColor,
  ) {
    return Column(
      children: [
        Container(
          width: width ?? double.infinity,
          height: height,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: LinearProgressIndicator(
              value: controller.progress,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
        ),
        if (showPercentage || showStepNumbers) ...[
          const SizedBox(height: 8),
          _buildProgressText(theme, textColor),
        ],
      ],
    );
  }

  Widget _buildCircularProgress(
    ThemeData theme,
    Color progressColor,
    Color backgroundColor,
    Color textColor,
  ) {
    final size = width ?? height * 4;

    return Column(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              // Background circle
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  shape: BoxShape.circle,
                ),
              ),
              // Progress circle
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: controller.progress,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  strokeWidth: height,
                ),
              ),
              // Center text
              if (showPercentage || showStepNumbers)
                Center(
                  child: _buildProgressText(theme, textColor),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepsProgress(
    ThemeData theme,
    Color progressColor,
    Color backgroundColor,
    Color textColor,
  ) {
    return Column(
      children: [
        Row(
          children: List.generate(controller.totalSteps, (index) {
            final isActive = index <= controller.currentStepIndex;
            final isCompleted = index < controller.currentStepIndex;

            return Expanded(
              child: Row(
                children: [
                  // Step indicator
                  Container(
                    width: height * 2,
                    height: height * 2,
                    decoration: BoxDecoration(
                      color: isActive ? progressColor : backgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive ? progressColor : backgroundColor,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? Icon(
                              Icons.check,
                              size: height,
                              color: Colors.white,
                            )
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: isActive ? Colors.white : textColor,
                                fontSize: height * 0.8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  // Connector line
                  if (index < controller.totalSteps - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: isCompleted ? progressColor : backgroundColor,
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
        if (showPercentage || showStepNumbers) ...[
          const SizedBox(height: 8),
          _buildProgressText(theme, textColor),
        ],
      ],
    );
  }

  Widget _buildProgressText(ThemeData theme, Color textColor) {
    final percentage = (controller.progress * 100).round();
    final currentStep = controller.currentStepIndex + 1;
    final totalSteps = controller.totalSteps;

    String text = '';
    if (showPercentage && showStepNumbers) {
      text = 'Step $currentStep of $totalSteps ($percentage%)';
    } else if (showPercentage) {
      text = '$percentage%';
    } else if (showStepNumbers) {
      text = 'Step $currentStep of $totalSteps';
    }

    return Text(
      text,
      style: textStyle ??
          TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
    );
  }
}

/// Style options for the progress indicator.
enum ProgressStyle {
  /// Linear progress bar.
  linear,

  /// Circular progress indicator.
  circular,

  /// Step-based progress with numbered indicators.
  steps,
}
