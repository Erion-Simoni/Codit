import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/project.dart';
import '../providers/user_provider.dart';
import '../services/xp_service.dart';
import '../widgets/app_background.dart';
import '../widgets/project_html_preview.dart';

class ProjectCompleteScreen extends StatefulWidget {
  final Project project;

  const ProjectCompleteScreen({super.key, required this.project});

  @override
  State<ProjectCompleteScreen> createState() => _ProjectCompleteScreenState();
}

class _ProjectCompleteScreenState extends State<ProjectCompleteScreen> {
  String? _previewHtml;
  bool _loadingPreview = false;
  bool _awarded = false;

  @override
  void initState() {
    super.initState();
    _loadPreview();
    _awardRewards();
  }

  Future<void> _awardRewards() async {
    if (_awarded) return;
    _awarded = true;

    // Update remote XP if available, and also update local mock user stats so the UI feels game-like.
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user == null) return;

    final newXp = user.xp + widget.project.xpReward;
    final newProjectsSubmitted = user.projectsSubmitted + 1;

    userProvider.updateUser(
      xp: newXp,
      projectsSubmitted: newProjectsSubmitted,
    );

    try {
      await XPService().addXP(user.id, widget.project.xpReward);
      if (newProjectsSubmitted == 1) {
        await XPService().addAchievement(user.id, 'first_project_complete');
      }
      if (newProjectsSubmitted == 5) {
        await XPService().addAchievement(user.id, 'project_builder_5');
      }
    } catch (_) {
      // If Firebase isn't configured, keep the local reward UX.
    }
  }

  Future<void> _loadPreview() async {
    final asset = widget.project.completionPreviewAsset;
    if (asset == null || asset.isEmpty) return;

    setState(() {
      _loadingPreview = true;
    });
    String? html;
    try {
      html = await rootBundle.loadString(asset);
    } catch (_) {
      // If the asset is missing, we just don't show the preview panel.
    }

    if (!mounted) return;
    setState(() {
      _previewHtml = html;
      _loadingPreview = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.project.completionSummary;
    final skills = widget.project.skillsLearned ?? const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project complete'),
        centerTitle: true,
      ),
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.project.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.star, size: 18, color: Color(0xFFFFB300)),
                  const SizedBox(width: 6),
                  Text(
                    '+${widget.project.xpReward} XP',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFB300),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_loadingPreview)
                const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
              else if (_previewHtml != null) ...[
                Text(
                  'Preview',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ProjectHtmlPreview(htmlDocument: _previewHtml!),
                const SizedBox(height: 24),
              ],

              if (summary != null && summary.trim().isNotEmpty) ...[
                Text(
                  'What you built',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  summary,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 24),
              ],

              if (skills.isNotEmpty) ...[
                Text(
                  'Skills unlocked',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: skills
                      .map(
                        (s) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withAlpha((0.12 * 255).round()),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary.withAlpha((0.25 * 255).round()),
                            ),
                          ),
                          child: Text(
                            s,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 32),
              ],

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Projects'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

