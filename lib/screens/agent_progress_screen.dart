import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/agent_state.dart';
import '../providers/agent_provider.dart';
import '../widgets/glass_container.dart';

class AgentProgressScreen extends ConsumerStatefulWidget {
  final int days;

  const AgentProgressScreen({
    super.key,
    required this.days,
  });

  @override
  ConsumerState<AgentProgressScreen> createState() => _AgentProgressScreenState();
}

class _AgentProgressScreenState extends ConsumerState<AgentProgressScreen> {

  @override
  void initState() {
    super.initState();
    // Run the analysis pipeline immediately after UI paints
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(agentProvider.notifier).runAnalysis(widget.days);
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(agentProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Side-effects Listener for routing
    ref.listen<AgentState>(agentProvider, (previous, next) {
      if (next.status == AgentStatus.completed) {
        context.go('/summary');
      } else if (next.status == AgentStatus.error) {
        context.go('/error', extra: {
          'message': next.errorMessage ?? 'An unexpected error occurred during analysis.',
          'retryAction': () {
            ref.read(agentProvider.notifier).reset();
            context.go('/home');
          }
        });
      }
    });

    final steps = AgentStep.values;
    final currentStepIndex = state.currentStep != null ? steps.indexOf(state.currentStep!) : -1;

    return Scaffold(
      body: Stack(
        children: [
          // Background ambient glows
          Positioned(
            top: 100,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.04),
                    blurRadius: 100,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  
                  // Header
                  Text(
                    'MailMind AI Agent',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Consulting your inbox logs and extracting intelligence...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.black54,
                      fontSize: 13.5,
                    ),
                  ),

                  const Spacer(),

                  // Pulsing Mascot Orb
                  _buildBrainOrb(state),

                  const Spacer(),

                  // Overall progress slider bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              state.currentStep?.description ?? 'Analyzing...',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${(state.progress * 100).toInt()}%',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Custom Linear Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          children: [
                            Container(
                              height: 6,
                              color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
                            ),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: constraints.maxWidth * state.progress,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Theme.of(context).colorScheme.primary,
                                        Theme.of(context).colorScheme.primary.withOpacity(0.7),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ).animate().fade(duration: 400.ms),

                  const SizedBox(height: 28),

                  // Console Live Activity Log Feed inside GlassContainer
                  GlassContainer(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: _buildLivePipeline(context, steps, currentStepIndex, state),
                    ),
                  ).animate().fade(delay: 150.ms, duration: 400.ms).slideY(begin: 0.1),

                  const SizedBox(height: 16),
                  
                  // Active sub-logs text details
                  Container(
                    padding: const EdgeInsets.all(12),
                    alignment: Alignment.center,
                    child: Text(
                      state.message,
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: isDark ? Colors.grey : Colors.grey[700],
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrainOrb(AgentState state) {
    final color = Theme.of(context).colorScheme.primary;
    return Center(
      child: SizedBox(
        width: 190,
        height: 190,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer decoration ring
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.withOpacity(0.12),
                  width: 1.5,
                ),
              ),
            )
            .animate(onPlay: (c) => c.repeat())
            .rotate(duration: 12.seconds),

            // Pulsing gradient shadow center orb
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.04),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.18 * state.progress),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                ],
              ),
            )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scale(
              begin: const Offset(0.85, 0.85),
              end: const Offset(1.15, 1.15),
              duration: 2.seconds,
              curve: Curves.easeInOut,
            ),

            // Main circular progress loader
            SizedBox(
              width: 155,
              height: 155,
              child: CircularProgressIndicator(
                value: state.progress,
                strokeWidth: 4.5,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                backgroundColor: color.withOpacity(0.08),
              ),
            ),

            // Center Text Info
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${(state.progress * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: color,
                    shadows: [
                      Shadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'COMPILING',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack);
  }

  Widget _buildLivePipeline(BuildContext context, List<AgentStep> steps, int activeIndex, AgentState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = Theme.of(context).colorScheme.primary;

    if (activeIndex == -1) return const SizedBox();

    final listItems = <Widget>[];

    // Show a sliding window centered around activeIndex (e.g. from activeIndex - 2 to activeIndex + 1)
    for (var i = activeIndex - 2; i <= activeIndex + 1; i++) {
      if (i < 0 || i >= steps.length) continue;

      final step = steps[i];
      final isCompleted = i < activeIndex;
      final isActive = i == activeIndex;

      double opacity = 0.3;
      Color stepColor = Colors.grey;
      Widget statusIcon = const Icon(Icons.circle_outlined, size: 14, color: Colors.grey);

      if (isCompleted) {
        opacity = (i == activeIndex - 1) ? 0.75 : 0.45;
        stepColor = isDark ? Colors.white70 : Colors.black87;
        statusIcon = const Icon(
          Icons.check_circle_rounded,
          size: 16,
          color: Colors.green,
        );
      } else if (isActive) {
        opacity = 1.0;
        stepColor = color;
        statusIcon = SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        );
      } else {
        opacity = 0.15;
        stepColor = isDark ? Colors.white24 : Colors.black26;
        statusIcon = Icon(Icons.circle_outlined, size: 14, color: stepColor);
      }

      listItems.add(
        Opacity(
          opacity: opacity,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Row(
              children: [
                statusIcon,
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    step.description.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                      color: stepColor,
                      letterSpacing: 0.5,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                    ),
                  ).animate(onPlay: (c) => c.repeat()).fade(duration: 600.ms),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: listItems,
    );
  }
}
