import 'package:flutter/material.dart';
import '../core/theme.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadItem {
  String title;
  String size;
  bool isSelected;

  _DownloadItem(this.title, this.size, {this.isSelected = false});
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  final List<_DownloadItem> _downloads = [
    _DownloadItem('Python Basics: Environment Setup', '42 MB'),
    _DownloadItem('React Hooks Deep Dive', '156 MB'),
    _DownloadItem('Network Security Fundamentals', '89 MB'),
  ];

  bool _isSelectionMode = false;

  int get _totalSizeMB {
    return _downloads.fold(0, (sum, item) {
      final size = int.tryParse(item.size.split(' ')[0]) ?? 0;
      return sum + size;
    });
  }

  int get _selectedCount => _downloads.where((d) => d.isSelected).length;

  void _toggleSelection(_DownloadItem item) {
    setState(() {
      item.isSelected = !item.isSelected;
    });
  }

  void _deleteItem(_DownloadItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Delete Download?',
            style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
        content: Text('This will remove "${item.title}" from your device.',
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black54
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6))),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _downloads.remove(item));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Download deleted'),
                    backgroundColor: Colors.green),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteSelected() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Delete $_selectedCount items?',
            style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
        content: Text('This action cannot be undone.',
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black54
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6))),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _downloads.removeWhere((d) => d.isSelected);
                _isSelectionMode = false;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('$_selectedCount items deleted'),
                    backgroundColor: Colors.green),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showManageStorageDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Storage Management',
                  style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _buildStorageOption(Icons.delete_sweep, 'Clear All Downloads',
                  'Free up $_totalSizeMB MB', Colors.redAccent, () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: Theme.of(context).cardColor,
                    title: Text('Clear All Downloads?',
                        style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
                    content: Text(
                        'This will delete all downloaded content.',
                        style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : kGrey)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel',
                            style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : kGrey)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() => _downloads.clear());
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('All downloads cleared'),
                                backgroundColor: Colors.green),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent),
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              _buildStorageOption(Icons.auto_delete, 'Auto-delete Completed',
                  'Remove courses after 30 days', kPrimary, () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Auto-delete enabled for completed courses')),
                );
              }),
              const SizedBox(height: 12),
              _buildStorageOption(Icons.sd_storage, 'Storage Location',
                  'Internal storage', kGrey, () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Storage location options coming soon!')),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStorageOption(IconData icon, String title, String subtitle,
      Color color, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
      subtitle: Text(subtitle,
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontSize: 12)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: Theme.of(context).colorScheme.surface,
    );
  }

  void _downloadAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Download All Courses?',
            style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
        content: Text(
            'This will download all available courses for offline use. Make sure you\'re on Wi-Fi.',
            style: TextStyle(
                color:
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Starting bulk download...'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 3),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary),
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Downloads'),
        centerTitle: true,
        actions: _isSelectionMode
            ? [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isSelectionMode = false;
                      for (var d in _downloads) d.isSelected = false;
                    });
                  },
                  child: Text('Cancel',
                      style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6))),
                ),
                if (_selectedCount > 0)
                  TextButton(
                    onPressed: _deleteSelected,
                    child: Text('Delete ($_selectedCount)',
                        style: const TextStyle(color: Colors.redAccent)),
                  ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.checklist),
                  onPressed: () => setState(() => _isSelectionMode = true),
                ),
              ],
      ),
      body: _downloads.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                _buildStorageBar(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _downloads.length,
                    itemBuilder: (context, index) =>
                        _buildDownloadItem(_downloads[index]),
                  ),
                ),
                _buildActionButtons(),
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.file_download_off_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
          const SizedBox(height: 24),
          Text('No Downloads',
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('Download courses to watch offline',
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.6))),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _downloadAll,
            icon: const Icon(Icons.download),
            label: const Text('Browse Courses'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageBar() {
    final usedMB = _totalSizeMB;
    final totalMB = 2000;
    final percent = usedMB / totalMB;

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Storage Used',
                  style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              Text('$usedMB MB / ${(totalMB / 1000).toStringAsFixed(1)} GB',
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                      fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: Theme.of(context).brightness == Brightness.light ? Colors.black12 : Colors.white10,
              color: percent > 0.8
                  ? Colors.redAccent
                  : Theme.of(context).colorScheme.primary,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text('${(percent * 100).toStringAsFixed(0)}% used',
              style: TextStyle(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildDownloadItem(_DownloadItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: item.isSelected
            ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
            : null,
      ),
      child: Row(
        children: [
          if (_isSelectionMode)
            Checkbox(
              value: item.isSelected,
              onChanged: (_) => _toggleSelection(item),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
          Icon(Icons.movie_outlined,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                Text(item.size,
                    style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.6),
                        fontSize: 12)),
              ],
            ),
          ),
          if (!_isSelectionMode)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Opening video player...')),
                    );
                  },
                  icon: Icon(Icons.play_circle_outline,
                      color: Theme.of(context).colorScheme.primary, size: 24),
                ),
                IconButton(
                  onPressed: () => _deleteItem(item),
                  icon: Icon(Icons.delete_outline,
                      color: Colors.redAccent, size: 20),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _showManageStorageDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).cardColor,
                foregroundColor: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Manage Storage'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _downloadAll,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Download All'),
            ),
          ),
        ],
      ),
    );
  }
}
