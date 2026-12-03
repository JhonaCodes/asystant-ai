import 'package:material_ui/material_ui.dart';

import 'package:asystant_core/asystant_core.dart';

import 'package:asystant_ai/src/l10n/asystant_strings.dart';
import 'package:asystant_ai/src/model/assistant_step.dart';
import 'package:asystant_ai/src/model/asystant_action_policy.dart';
import 'package:asystant_ai/src/theme/asystant_theme.dart';
import 'package:asystant_ai/src/widgets/asystant_glyph.dart';
import 'package:asystant_ai/src/widgets/chat_activity_pulse.dart';
import 'package:asystant_ai/src/widgets/asystant_sensitivity_badge.dart';
import 'package:asystant_ai/src/widgets/step_outcome_presentation.dart';

/// What the assistant did in a turn: live while it works, a record after.
///
/// The header toggles the list of steps. A live turn starts open, so the
/// person follows it; a finished one starts folded into one line, such as
/// "3 steps · completed", and opens only when the person taps it.
class ChatActivityCard extends StatefulWidget {
  const ChatActivityCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.steps,
    required this.strings,
    this.tone,
    this.live = false,
    this.closingStep,
  });

  /// What the assistant is doing while [live]; how many steps it took after.
  final String title;

  /// Under [title] while [live]; after it, on the same line, how it ended.
  final String subtitle;

  final AsystantGlyphKind icon;

  final List<AssistantStep> steps;

  final AsystantStrings strings;

  /// Icon color; the primary color when null.
  final Color? tone;

  /// Pulses the icon while the turn runs, and starts the card open.
  final bool live;

  /// The last row of a live card: analyzing or drafting.
  final String? closingStep;

  @override
  State<ChatActivityCard> createState() => _ChatActivityCardState();
}

class _ChatActivityCardState extends State<ChatActivityCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.live;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AsystantTheme.of(context);
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(tokens.radius / 2);
    return Container(
      margin: EdgeInsets.only(bottom: tokens.spacing + 4),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: radius,
      ),
      child: Column(
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              borderRadius: radius,
              child: Container(
                // At least one action height: on a phone this line is the
                // only way to reach a finished turn's steps.
                constraints: BoxConstraints(minHeight: tokens.actionHeight),
                padding: EdgeInsets.all(tokens.spacing - 4),
                child: Row(
                  children: [
                    Semantics(
                      label: widget.title,
                      liveRegion: widget.live,
                      child: ChatActivityPulse(
                        active: widget.live,
                        child: AsystantGlyph(
                          widget.icon,
                          color: widget.tone ?? colors.primary,
                        ),
                      ),
                    ),
                    SizedBox(width: tokens.spacing - 4),
                    Expanded(
                      child: widget.live
                          ? _LiveHeading(
                              title: widget.title,
                              subtitle: widget.subtitle,
                            )
                          : _FinishedHeading(
                              steps: widget.title,
                              ending: widget.subtitle,
                            ),
                    ),
                    AsystantGlyph(
                      _expanded
                          ? AsystantGlyphKind.chevronUp
                          : AsystantGlyphKind.chevron,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: EdgeInsets.all(tokens.spacing - 4),
              child: Column(
                children: [
                  _ActivityRow(
                    icon: AsystantGlyphKind.inbox,
                    label: widget.strings.requestReceived,
                    outcome: StepOutcome.done,
                    strings: widget.strings,
                  ),
                  for (final step in widget.steps)
                    _ActivityRow(
                      icon: AsystantGlyphKind.tool,
                      label: switch (step) {
                        AssistantStep(showsProgress: true, :final progressLabel)
                            when progressLabel.isNotEmpty =>
                          '${step.title} · $progressLabel',
                        _ => step.title,
                      },
                      outcome: step.outcome,
                      strings: widget.strings,
                      progress: step.showsProgress ? step.progress : null,
                      images: step.images,
                      sensitivity: step.sensitivity,
                    ),
                  if (widget.closingStep case final label?)
                    _ActivityRow(
                      icon: AsystantGlyphKind.writing,
                      label: label,
                      outcome: StepOutcome.running,
                      strings: widget.strings,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the assistant is doing, over the line that says it is working.
class _LiveHeading extends StatelessWidget {
  const _LiveHeading({required this.title, required this.subtitle});

  final String title;

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(title, style: text.bodyMedium),
        Text(
          subtitle,
          style: text.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// A finished turn in one line: how many steps it took, then how it ended.
class _FinishedHeading extends StatelessWidget {
  const _FinishedHeading({required this.steps, required this.ending});

  final String steps;

  final String ending;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: steps,
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: ' · $ending'),
        ],
      ),
      maxLines: 1,
      overflow: .ellipsis,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: colors.onSurfaceVariant),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.label,
    required this.outcome,
    required this.strings,
    this.progress,
    this.images = const [],
    this.sensitivity,
  });

  final AsystantGlyphKind icon;

  final String label;

  final StepOutcome outcome;

  final AsystantStrings strings;

  /// How far a running tool has come, from 0 to 1; null shows no bar.
  final double? progress;

  /// What the tool returned for the model to look at, shown under the label.
  final List<AsystantAttachment> images;

  final AsystantSensitivity? sensitivity;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      vertical: AsystantTheme.of(context).spacing / 3,
    ),
    child: _WithStepImages(
      images: images,
      child: _ActivityLine(
        icon: icon,
        label: label,
        outcome: outcome,
        strings: strings,
        progress: progress,
        sensitivity: sensitivity,
      ),
    ),
  );

  static const double _iconSize = 16;
}

/// The images go under the whole row, so the icons stay beside the label.
class _WithStepImages extends StatelessWidget {
  const _WithStepImages({required this.images, required this.child});

  final List<AsystantAttachment> images;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = AsystantTheme.of(context);
    return switch (images) {
      [] => child,
      [_, ...] => Column(
        crossAxisAlignment: .start,
        children: [
          child,
          Padding(
            padding: EdgeInsets.only(
              left: _ActivityRow._iconSize + tokens.spacing - 4,
              top: tokens.spacing / 2,
            ),
            child: _StepImages(images: images),
          ),
        ],
      ),
    };
  }
}

/// The step's icon, label, optional badge and progress, and its outcome.
class _ActivityLine extends StatelessWidget {
  const _ActivityLine({
    required this.icon,
    required this.label,
    required this.outcome,
    required this.strings,
    this.progress,
    this.sensitivity,
  });

  final AsystantGlyphKind icon;

  final String label;

  final StepOutcome outcome;

  final AsystantStrings strings;

  final double? progress;

  final AsystantSensitivity? sensitivity;

  @override
  Widget build(BuildContext context) {
    final tokens = AsystantTheme.of(context);
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        SizedBox.square(
          dimension: _ActivityRow._iconSize,
          child: FittedBox(child: AsystantGlyph(icon)),
        ),
        SizedBox(width: tokens.spacing - 4),
        Expanded(
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                  if (sensitivity case final level?) ...[
                    SizedBox(width: tokens.spacing / 2),
                    AsystantSensitivityBadge(
                      sensitivity: level,
                      strings: strings,
                      compact: true,
                    ),
                  ],
                ],
              ),
              if (progress case final value?)
                Padding(
                  padding: EdgeInsets.only(top: tokens.spacing / 3),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 2,
                    semanticsLabel: label,
                  ),
                ),
            ],
          ),
        ),
        Tooltip(
          message: outcome.toLabel(strings),
          child: SizedBox.square(
            dimension: 15,
            child: FittedBox(
              child: AsystantGlyph(
                outcome.toGlyph(),
                color: outcome.toColor(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The images a tool returned, as thumbnails the person can look at.
class _StepImages extends StatelessWidget {
  const _StepImages({required this.images});

  final List<AsystantAttachment> images;

  @override
  Widget build(BuildContext context) {
    final tokens = AsystantTheme.of(context);
    final colors = Theme.of(context).colorScheme;
    final height = tokens.stepImageHeight;
    // Decoded at the size it is drawn, not at the size the tool rendered it.
    final cacheHeight = (height * MediaQuery.devicePixelRatioOf(context))
        .round();
    return Wrap(
      spacing: tokens.spacing / 2,
      runSpacing: tokens.spacing / 2,
      children: [
        for (final image in images)
          DecoratedBox(
            position: .foreground,
            decoration: BoxDecoration(
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(tokens.radius / 4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radius / 4),
              child: Image.memory(
                image.bytes,
                height: height,
                fit: .contain,
                cacheHeight: cacheHeight,
                gaplessPlayback: true,
                semanticLabel: image.filename,
                errorBuilder: (context, error, stackTrace) =>
                    SizedBox.square(dimension: height),
              ),
            ),
          ),
      ],
    );
  }
}
