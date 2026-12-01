import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project.dart';
import '../providers/project_provider.dart';
import '../widgets/app_background.dart';
import '../utils/code_validation.dart';
import '../widgets/fake_compiler_sheet.dart';
import '../widgets/code_compiler_visual.dart';
import '../widgets/code_compiler_editor.dart';
import 'project_complete_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final Project project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  final PageController _pageController = PageController();
  int _currentStepIndex = 0;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _validated = {};
  final Map<String, String?> _validationMessage = {};
  final Map<String, bool> _hintVisible = {};
  int _lastStepIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(ProjectStep step, {String? initialOverride}) {
    return _controllers.putIfAbsent(step.id, () {
      final initial = (initialOverride != null && initialOverride.isNotEmpty)
          ? initialOverride
          : (step.starterCode != null && step.starterCode!.isNotEmpty)
              ? step.starterCode!
              : CodeValidation.skeletonize(
                  step.codeSnippet,
                  languageHint: _languageForProject(),
                );
      return TextEditingController(text: initial);
    });
  }

  // Make ALL steps with codeSnippet interactive by default.
  bool _isStepInteractive(ProjectStep step) {
    if (step.interactionType.toLowerCase() == 'type') return true;
    return step.codeSnippet.trim().isNotEmpty;
  }

  String _languageForProject() {
    final c = widget.project.category.toLowerCase();
    if (c.contains('python')) return 'python';
    if (c.contains('web')) return 'html';
    if (c.contains('javascript')) return 'javascript';
    if (c.contains('systems')) return 'javascript';
    return 'javascript';
  }

  bool _isStepUnlocked(ProjectStep step) {
    if (!_isStepInteractive(step)) return true;
    return _validated[step.id] == true;
  }

  void _checkStep(ProjectStep step) {
    if (!_isStepInteractive(step)) return;
    final user = _controllerFor(step).text;

    bool ok;
    final mode = step.validationMode.toLowerCase().trim();
    if (mode == 'required_substrings') {
      ok = CodeValidation.containsAllSubstrings(user, step.requiredSubstrings);
    } else if (mode == 'normalized_exact') {
      ok = CodeValidation.matchesNormalizedExact(user, step.codeSnippet);
    } else if (mode == 'auto') {
      ok = CodeValidation.autoValidate(
        user: user,
        solution: step.codeSnippet,
        languageHint: _languageForProject(),
      );
    } else {
      ok = CodeValidation.autoValidate(
        user: user,
        solution: step.codeSnippet,
        languageHint: _languageForProject(),
      );
    }

    setState(() {
      _validated[step.id] = ok;
      _validationMessage[step.id] = ok ? 'Looks good — you can continue.' : 'Not quite yet. Check the requirements and try again.';
    });

    FakeCompilerSheet.show(
      context: context,
      language: _languageForProject(),
      success: ok,
      headline: ok ? 'All checks passed.' : 'Fix the issues and try again.',
      details: ok ? null : (step.hint.isNotEmpty ? step.hint : null),
    );

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Step complete!')),
      );
    }
  }

  void _nextStep() {
    final currentStep = widget.project.steps[_currentStepIndex];
    if (!_isStepUnlocked(currentStep)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check your code to unlock the next step.')),
      );
      return;
    }

    if (_currentStepIndex < widget.project.steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      Provider.of<ProjectProvider>(context, listen: false)
          .markStepCompleted(widget.project.steps[_currentStepIndex].id);
    } else {
      // Finish project
      Provider.of<ProjectProvider>(context, listen: false)
          .markStepCompleted(widget.project.steps[_currentStepIndex].id);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ProjectCompleteScreen(project: widget.project),
        ),
      );
    }
  }

  void _previousStep() {
    if (_currentStepIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.title, style: const TextStyle(fontSize: 16)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: (_currentStepIndex + 1) / widget.project.steps.length,
            backgroundColor: Theme.of(context).dividerColor.withAlpha((0.1 * 255).round()),
            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
          ),
        ),
      ),
      body: AppBackground(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(), // Disable swipe to force button use
                onPageChanged: (index) {
                  setState(() {
                    _currentStepIndex = index;
                  });
                  _prefillStepFromPrevious(index);
                  _lastStepIndex = index;
                },
                itemCount: widget.project.steps.length,
                itemBuilder: (context, index) {
                  return _buildStepContent(widget.project.steps[index], index);
                },
              ),
            ),
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(ProjectStep step, int index) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final isInteractive = _isStepInteractive(step);
    final controller = isInteractive ? _controllerFor(step) : null;
    final validated = _validated[step.id] == true;
    final message = _validationMessage[step.id];
    final hintShown = _hintVisible[step.id] == true;
    final lang = _languageForProject();
    final diffColor = _diffColor(widget.project.difficulty);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: step counter + tags + XP ──
          Row(
            children: [
              Text(
                'Step ${index + 1} of ${widget.project.steps.length}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              _buildTag(widget.project.difficulty, diffColor),
              const SizedBox(width: 6),
              _buildTag(lang.toUpperCase(), Theme.of(context).colorScheme.primary),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (isLight ? const Color(0xFF1E3A8A) : const Color(0xFF00D4FF)).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt, size: 13, color: isLight ? const Color(0xFF1E3A8A) : const Color(0xFF00D4FF)),
                    const SizedBox(width: 3),
                    Text(
                      '+${_stepXp(step, index)} XP',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isLight ? const Color(0xFF1E3A8A) : const Color(0xFF00D4FF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            step.title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          _buildInfoSection('Objective', step.objective, Icons.track_changes, Colors.blue),
          const SizedBox(height: 16),
          _buildInfoSection('Why it matters', step.why, Icons.lightbulb_outline, Colors.amber),
          const SizedBox(height: 16),
          _buildInfoSection('Instruction', step.instruction, Icons.play_arrow, Colors.green),
          const SizedBox(height: 24),

          if ((step.beforeExample != null && step.beforeExample!.trim().isNotEmpty) ||
              (step.whatChanged != null && step.whatChanged!.trim().isNotEmpty)) ...[
            Text(
              'Challenge context',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (step.beforeExample != null && step.beforeExample!.trim().isNotEmpty) ...[
              _buildInfoSection('Before (example)', step.beforeExample!, Icons.history, Colors.deepPurple),
              const SizedBox(height: 12),
            ],
            if (step.whatChanged != null && step.whatChanged!.trim().isNotEmpty) ...[
              _buildInfoSection('What this step adds', step.whatChanged!, Icons.add_circle_outline, Colors.teal),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
          ],

          // ── Interactive code editor ──
          if (isInteractive) ...[
            Row(
              children: [
                Text(
                  'Your code',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 10),
                if (validated)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withAlpha((0.15 * 255).round()),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.green.withAlpha((0.35 * 255).round())),
                    ),
                    child: const Text(
                      'Passed',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            CodeCompilerEditor(
              controller: controller!,
              language: lang,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _checkStep(step),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Check code'),
                ),
                const SizedBox(width: 8),
                if (step.hint.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _hintVisible[step.id] = !hintShown),
                    icon: Icon(hintShown ? Icons.visibility_off : Icons.visibility, size: 16),
                    label: Text(hintShown ? 'Hide hint' : 'Show hint'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    final initial = (step.starterCode != null && step.starterCode!.isNotEmpty)
                        ? step.starterCode!
                        : CodeValidation.skeletonize(
                            step.codeSnippet,
                            languageHint: _languageForProject(),
                          );
                    controller.text = initial;
                    setState(() {
                      _validated.remove(step.id);
                      _validationMessage.remove(step.id);
                    });
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // ── Hint card (shown when hint button is toggled) ──
            if (hintShown && step.hint.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.25)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info, size: 16, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        step.hint,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Tip: you must pass "Check code" to unlock the solution and continue.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withAlpha((0.65 * 255).round()),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 10),
              Text(
                message,
                style: TextStyle(
                  color: validated
                      ? Colors.green
                      : Theme.of(context).colorScheme.onSurface.withAlpha((0.75 * 255).round()),
                  fontWeight: validated ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
            // ── Success card ──
            if (validated) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF10B981).withOpacity(0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Step Complete!',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '+${_stepXp(step, index)} XP earned. Great work!',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],

          // ── Reference solution with CodeCompilerVisual ──
          if (step.codeSnippet.isNotEmpty) ...[
            Text(
              isInteractive ? 'Reference solution (unlocks after passing)' : 'Code Snippet',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (isInteractive && !validated)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withAlpha((0.2 * 255).round())),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha((0.35 * 255).round()),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, color: Theme.of(context).colorScheme.onSurface.withAlpha((0.7 * 255).round())),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Solve the step and press "Check code" to unlock the reference solution.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withAlpha((0.8 * 255).round()),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              CodeCompilerVisual(
                code: step.codeSnippet,
                language: lang,
              ),
            const SizedBox(height: 24),
          ],

          // ── Expected Output with terminal styling ──
          if (step.expectedOutput.isNotEmpty) ...[
            Text(
              'Expected Output',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0B1220),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withAlpha((0.2 * 255).round())),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFF5F56), shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFFBD2E), shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF27C93F), shape: BoxShape.circle)),
                      const SizedBox(width: 10),
                      Text('TERMINAL', style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 10, color: Colors.white38)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    step.expectedOutput,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      color: Colors.greenAccent,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],


          const SizedBox(height: 40),
        ],
      ),
    );
  }

  int _stepXp(ProjectStep step, int index) {
    // Distribute the project's total XP across steps, with a small bonus for the last step.
    final total = widget.project.xpReward;
    final count = widget.project.steps.length;
    if (count == 0) return 0;
    final base = total ~/ count;
    if (index == count - 1) return total - base * (count - 1);
    return base;
  }

  Color _diffColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return const Color(0xFF10B981);
      case 'intermediate':
        return const Color(0xFFF59E0B);
      case 'advanced':
        return const Color(0xFFEF4444);
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, String content, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withAlpha((0.8 * 255).round()),
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    final currentStep = widget.project.steps[_currentStepIndex];
    final nextEnabled = _isStepUnlocked(currentStep);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor.withAlpha((0.1 * 255).round())),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.05 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (_currentStepIndex > 0)
              TextButton(
                onPressed: _previousStep,
                child: const Text('Previous'),
              )
            else
              const SizedBox(width: 80), // Placeholder to keep alignment
            
            ElevatedButton(
              onPressed: nextEnabled ? _nextStep : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _currentStepIndex < widget.project.steps.length - 1 ? 'Next Step' : 'Complete Project',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _prefillStepFromPrevious(int index) {
    if (index <= 0) return;
    if (index >= widget.project.steps.length) return;

    final prev = widget.project.steps[index - 1];
    final next = widget.project.steps[index];

    if (!_isStepInteractive(next)) return;

    // Only carry code forward when navigating forward.
    if (index <= _lastStepIndex) return;

    final prevText = _isStepInteractive(prev) ? _controllerFor(prev).text : '';
    if (prevText.trim().isEmpty) return;

    // If user already started typing in the next step, don't overwrite it.
    if (_controllers.containsKey(next.id) && _controllers[next.id]!.text.trim().isNotEmpty) {
      return;
    }

    _controllerFor(next, initialOverride: prevText);
  }
}
