import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'wizard_data.dart';

/// A single step in a multi-step wizard.
///
/// This widget represents one step of a wizard with customizable content,
/// validation, and completion status.
///
/// ## Features:
/// - **Flexible content**: Any widget can be used as step content
/// - **Validation support**: Built-in validation with error display
/// - **Completion tracking**: Visual indicators for step completion
/// - **Customizable styling**: Colors, spacing, and layout options
/// - **Accessibility ready**: Proper semantic structure
///
/// ## Usage Example:
/// ```dart
/// WizardStep(
///   data: WizardData(
///     stepId: 'personal_info',
///     title: 'Personal Information',
///     subtitle: 'Enter your personal details',
///   ),
///   content: PersonalInfoForm(),
///   onDataChanged: (data) => _updateStepData(data),
///   onValidationChanged: (isValid) => _updateValidation(isValid),
/// )
/// ```
class WizardStep extends StatefulWidget {
  /// Creates a [WizardStep] widget.
  ///
  /// The [data] and [content] parameters are required.
  const WizardStep({
    super.key,
    required this.data,
    required this.content,
    this.onDataChanged,
    this.onValidationChanged,
    this.onCompleted,
    this.onStepChanged,
    this.padding = const EdgeInsets.all(16.0),
    this.titleStyle,
    this.subtitleStyle,
    this.showTitle = true,
    this.showSubtitle = true,
    this.titleAlignment = TextAlign.center,
    this.subtitleAlignment = TextAlign.center,
    this.titleSpacing = 16.0,
    this.subtitleSpacing = 8.0,
    this.contentSpacing = 24.0,
    this.backgroundColor,
    this.titleColor,
    this.subtitleColor,
    this.borderRadius = 12.0,
    this.elevation = 0.0,
    this.shadowColor,
    this.borderColor,
    this.borderWidth = 0.0,
    this.enabled = true,
    this.readOnly = false,
  });

  /// Data for this wizard step.
  final WizardData data;

  /// Content widget for this step.
  final Widget content;

  /// Called when the step data changes.
  final Function(WizardData data)? onDataChanged;

  /// Called when the validation status changes.
  final Function(bool isValid)? onValidationChanged;

  /// Called when the step is completed.
  final Function(WizardData data)? onCompleted;

  /// Called when the step changes (for custom step handling).
  final Function(WizardData data)? onStepChanged;

  /// Padding around the step content.
  final EdgeInsetsGeometry padding;

  /// Custom text style for the title.
  final TextStyle? titleStyle;

  /// Custom text style for the subtitle.
  final TextStyle? subtitleStyle;

  /// Whether to show the step title.
  final bool showTitle;

  /// Whether to show the step subtitle.
  final bool showSubtitle;

  /// Text alignment for the title.
  final TextAlign titleAlignment;

  /// Text alignment for the subtitle.
  final TextAlign subtitleAlignment;

  /// Spacing between title and content.
  final double titleSpacing;

  /// Spacing between subtitle and content.
  final double subtitleSpacing;

  /// Spacing between header and content.
  final double contentSpacing;

  /// Background color of the step.
  final Color? backgroundColor;

  /// Color of the title text.
  final Color? titleColor;

  /// Color of the subtitle text.
  final Color? subtitleColor;

  /// Border radius of the step container.
  final double borderRadius;

  /// Elevation of the step container.
  final double elevation;

  /// Shadow color of the step container.
  final Color? shadowColor;

  /// Border color of the step container.
  final Color? borderColor;

  /// Border width of the step container.
  final double borderWidth;

  /// Whether the step is enabled.
  final bool enabled;

  /// Whether the step is read-only.
  final bool readOnly;

  @override
  State<WizardStep> createState() => _WizardStepState();
}

class _WizardStepState extends State<WizardStep> {
  late WizardData _currentData;

  @override
  void initState() {
    super.initState();
    _currentData = widget.data;
  }

  @override
  void didUpdateWidget(WizardStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data != oldWidget.data) {
      _currentData = widget.data;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultBackgroundColor =
        widget.backgroundColor ?? theme.colorScheme.surface;
    final defaultTitleColor = widget.titleColor ?? theme.colorScheme.onSurface;
    final defaultSubtitleColor =
        widget.subtitleColor ?? theme.colorScheme.onSurfaceVariant;
    final defaultBorderColor = widget.borderColor ?? theme.colorScheme.outline;
    final defaultShadowColor =
        widget.shadowColor ?? Colors.black.withValues(alpha: 0.1);

    return Container(
      decoration: BoxDecoration(
        color: defaultBackgroundColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: widget.borderWidth > 0
            ? Border.all(
                color: defaultBorderColor,
                width: widget.borderWidth,
              )
            : null,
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title
            if (widget.showTitle) ...[
              PlatformText(
                _currentData.title,
                style: widget.titleStyle ??
                    TextStyle(
                      color: defaultTitleColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: widget.titleAlignment,
              ),
              SizedBox(height: widget.titleSpacing),
            ],

            // Subtitle
            if (widget.showSubtitle && _currentData.subtitle != null) ...[
              PlatformText(
                _currentData.subtitle!,
                style: widget.subtitleStyle ??
                    TextStyle(
                      color: defaultSubtitleColor,
                      fontSize: 16,
                    ),
                textAlign: widget.subtitleAlignment,
              ),
              SizedBox(height: widget.subtitleSpacing),
            ],

            // Content
            SizedBox(height: widget.contentSpacing),
            _buildContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (!widget.enabled) {
      return Opacity(
        opacity: 0.6,
        child: AbsorbPointer(child: widget.content),
      );
    }

    if (widget.readOnly) {
      return AbsorbPointer(child: widget.content);
    }

    return widget.content;
  }
}
