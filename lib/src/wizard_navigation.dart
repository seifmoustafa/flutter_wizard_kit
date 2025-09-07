import 'package:flutter/material.dart';
import 'wizard_controller.dart';

/// A customizable navigation widget for multi-step wizards.
///
/// This widget provides navigation controls for wizards including
/// previous, next, skip, and complete buttons.
///
/// ## Features:
/// - **Multiple button types**: Previous, next, skip, and complete buttons
/// - **Customizable styling**: Colors, sizes, and button styles
/// - **Smart state management**: Buttons enable/disable based on wizard state
/// - **Platform adaptive**: Uses platform-appropriate button styling
/// - **Accessibility ready**: Proper semantic structure
///
/// ## Usage Example:
/// ```dart
/// WizardNavigation(
///   controller: _wizardController,
///   allowSkip: true,
///   previousText: 'Back',
///   nextText: 'Next',
///   skipText: 'Skip',
///   completeText: 'Finish',
///   color: Colors.blue,
/// )
/// ```
class WizardNavigation extends StatelessWidget {
  /// Creates a [WizardNavigation] widget.
  ///
  /// The [controller] parameter is required.
  const WizardNavigation({
    super.key,
    required this.controller,
    this.allowSkip = false,
    this.previousText = 'Previous',
    this.nextText = 'Next',
    this.skipText = 'Skip',
    this.completeText = 'Complete',
    this.color,
    this.textColor,
    this.backgroundColor,
    this.borderColor,
    this.height = 50.0,
    this.borderRadius = 12.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0),
    this.buttonSpacing = 12.0,
    this.showPrevious = true,
    this.showNext = true,
    this.showSkip = true,
    this.showComplete = true,
    this.previousIcon,
    this.nextIcon,
    this.skipIcon,
    this.completeIcon,
    this.iconSize = 20.0,
    this.iconSpacing = 8.0,
    this.onPrevious,
    this.onNext,
    this.onSkip,
    this.onComplete,
    this.customPrevious,
    this.customNext,
    this.customSkip,
    this.customComplete,
  });

  /// Controller for the wizard.
  final WizardController controller;

  /// Whether to allow skipping steps.
  final bool allowSkip;

  /// Text for the previous button.
  final String previousText;

  /// Text for the next button.
  final String nextText;

  /// Text for the skip button.
  final String skipText;

  /// Text for the complete button.
  final String completeText;

  /// Color of the buttons.
  final Color? color;

  /// Text color of the buttons.
  final Color? textColor;

  /// Background color of the buttons.
  final Color? backgroundColor;

  /// Border color of the buttons.
  final Color? borderColor;

  /// Height of the buttons.
  final double height;

  /// Border radius of the buttons.
  final double borderRadius;

  /// Padding around the navigation controls.
  final EdgeInsetsGeometry padding;

  /// Spacing between buttons.
  final double buttonSpacing;

  /// Whether to show the previous button.
  final bool showPrevious;

  /// Whether to show the next button.
  final bool showNext;

  /// Whether to show the skip button.
  final bool showSkip;

  /// Whether to show the complete button.
  final bool showComplete;

  /// Icon for the previous button.
  final IconData? previousIcon;

  /// Icon for the next button.
  final IconData? nextIcon;

  /// Icon for the skip button.
  final IconData? skipIcon;

  /// Icon for the complete button.
  final IconData? completeIcon;

  /// Size of the icons.
  final double iconSize;

  /// Spacing between icon and text.
  final double iconSpacing;

  /// Called when the previous button is pressed.
  final VoidCallback? onPrevious;

  /// Called when the next button is pressed.
  final VoidCallback? onNext;

  /// Called when the skip button is pressed.
  final VoidCallback? onSkip;

  /// Called when the complete button is pressed.
  final VoidCallback? onComplete;

  /// Custom previous button widget.
  final Widget? customPrevious;

  /// Custom next button widget.
  final Widget? customNext;

  /// Custom skip button widget.
  final Widget? customSkip;

  /// Custom complete button widget.
  final Widget? customComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultColor = color ?? theme.colorScheme.primary;
    final defaultTextColor = textColor ?? theme.colorScheme.onPrimary;
    final defaultBackgroundColor = backgroundColor ?? theme.colorScheme.surface;
    final defaultBorderColor = borderColor ?? theme.colorScheme.outline;

    return Padding(
      padding: padding,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return Row(
            children: [
              // Previous button
              if (showPrevious && controller.hasPrevious) ...[
                Expanded(
                  child: customPrevious ??
                      _buildButton(
                        context,
                        theme,
                        previousText,
                        previousIcon ?? Icons.arrow_back,
                        defaultColor,
                        defaultTextColor,
                        defaultBackgroundColor,
                        defaultBorderColor,
                        () {
                          onPrevious?.call();
                          controller.previousStep();
                        },
                      ),
                ),
                SizedBox(width: buttonSpacing),
              ],

              // Skip button
              if (showSkip && allowSkip && controller.currentStep.canSkip) ...[
                Expanded(
                  child: customSkip ??
                      _buildButton(
                        context,
                        theme,
                        skipText,
                        skipIcon ?? Icons.skip_next,
                        Colors.transparent,
                        defaultColor,
                        Colors.transparent,
                        defaultColor,
                        () {
                          onSkip?.call();
                          controller.skipCurrentStep();
                        },
                      ),
                ),
                SizedBox(width: buttonSpacing),
              ],

              // Next/Complete button
              if (showNext || showComplete) ...[
                Expanded(
                  child: customNext ??
                      customComplete ??
                      _buildButton(
                        context,
                        theme,
                        controller.isLastStep ? completeText : nextText,
                        controller.isLastStep
                            ? (completeIcon ?? Icons.check)
                            : (nextIcon ?? Icons.arrow_forward),
                        defaultColor,
                        defaultTextColor,
                        defaultColor,
                        defaultColor,
                        () {
                          if (controller.isLastStep) {
                            onComplete?.call();
                            controller.complete();
                          } else {
                            onNext?.call();
                            controller.nextStep();
                          }
                        },
                        enabled: controller.isCurrentStepValid,
                      ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    ThemeData theme,
    String text,
    IconData icon,
    Color backgroundColor,
    Color textColor,
    Color fillColor,
    Color borderColor,
    VoidCallback onPressed, {
    bool enabled = true,
  }) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor,
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: iconSize,
                    color:
                        enabled ? textColor : textColor.withValues(alpha: 0.6),
                  ),
                  SizedBox(width: iconSpacing),
                ],
                Text(
                  text,
                  style: TextStyle(
                    color:
                        enabled ? textColor : textColor.withValues(alpha: 0.6),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
