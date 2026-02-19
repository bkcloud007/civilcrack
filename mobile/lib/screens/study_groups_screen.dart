import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../core/services/supabase_service.dart';
import '../core/services/auth_service.dart';
import '../widgets/glass_card.dart';

class StudyGroup {
  final String id;
  final String name;
  final String description;
  final String createdBy;
  final int memberCount;
  final String? iconEmoji;
  final bool isPrivate;
  final DateTime createdAt;

  StudyGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.createdBy,
    required this.memberCount,
    this.iconEmoji,
    required this.isPrivate,
    required this.createdAt,
  });

  factory StudyGroup.fromJson(Map<String, dynamic> json) {
    return StudyGroup(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      createdBy: json['created_by'],
      memberCount: json['member_count'] ?? 0,
      iconEmoji: json['icon_emoji'],
      isPrivate: json['is_private'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class StudyGroupsScreen extends StatefulWidget {
  const StudyGroupsScreen({Key? key}) : super(key: key);

  @override
  State<StudyGroupsScreen> createState() => _StudyGroupsScreenState();
}

class _StudyGroupsScreenState extends State<StudyGroupsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<StudyGroup> _myGroups = [];
  List<StudyGroup> _discoverGroups = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadGroups();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadGroups() async {
    try {
      final userId = AuthService.currentUserId;
      if (userId == null) return;

      // Get my groups
      final myGroupsData = await SupabaseService.client
          .from('study_group_members')
          .select('study_group_id')
          .eq('user_id', userId);

      final myGroupIds = (myGroupsData as List).map((m) => m['study_group_id']).toList();

      if (myGroupIds.isNotEmpty) {
        final groupsData = await SupabaseService.client
            .from('study_groups')
            .select()
            .in_('id', myGroupIds);

        _myGroups = (groupsData as List)
            .map((g) => StudyGroup.fromJson(g))
            .toList();
      }

      // Get public groups for discovery
      final discoverData = await SupabaseService.client
          .from('study_groups')
          .select()
          .eq('is_private', false)
          .not('id', 'in', myGroupIds.isEmpty ? [''] : myGroupIds)
          .limit(20);

      _discoverGroups = (discoverData as List)
          .map((g) => StudyGroup.fromJson(g))
          .toList();

      setState(() => _loading = false);
    } catch (e) {
      print('Failed to load groups: $e');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.cardDark,
        title: Text(
          'Study Groups',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.neonEmerald,
          labelColor: AppTheme.neonEmerald,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'My Groups'),
            Tab(text: 'Discover'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: AppTheme.neonEmerald),
            onPressed: _showCreateGroupDialog,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildGroupsList(_myGroups, isMember: true),
                _buildGroupsList(_discoverGroups, isMember: false),
              ],
            ),
    );
  }

  Widget _buildGroupsList(List<StudyGroup> groups, {required bool isMember}) {
    if (groups.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isMember ? Icons.group_off : Icons.explore_off,
              size: 64,
              color: Colors.white30,
            ),
            const SizedBox(height: 16),
            Text(
              isMember ? 'No study groups yet' : 'No groups to discover',
              style: GoogleFonts.dmSans(color: Colors.white60),
            ),
            if (isMember) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _showCreateGroupDialog,
                icon: const Icon(Icons.add),
                label: const Text('Create Group'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.neonEmerald,
                  foregroundColor: AppTheme.deepSpaceBlue,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        return _buildGroupCard(groups[index], isMember: isMember);
      },
    );
  }

  Widget _buildGroupCard(StudyGroup group, {required bool isMember}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.neonEmerald.withOpacity(0.3),
                        AppTheme.electricPurple.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      group.iconEmoji ?? '📚',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              group.name,
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (group.isPrivate) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.lock,
                              size: 16,
                              color: Colors.orange,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.people,
                            size: 14,
                            color: AppTheme.neonEmerald,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${group.memberCount} members',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: AppTheme.neonEmerald,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (group.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                group.description,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: Colors.white70,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (isMember) {
                        Navigator.pushNamed(
                          context,
                          '/study-group-chat',
                          arguments: group,
                        );
                      } else {
                        _joinGroup(group);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.neonEmerald,
                      foregroundColor: AppTheme.deepSpaceBlue,
                    ),
                    child: Text(
                      isMember ? 'Open Chat' : 'Join Group',
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (isMember) ...[
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.exit_to_app, color: Colors.red),
                    onPressed: () => _leaveGroup(group),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateGroupDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    bool isPrivate = false;
    String selectedEmoji = '📚';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppTheme.cardDark,
          title: Text(
            'Create Study Group',
            style: GoogleFonts.outfit(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Emoji picker
                Wrap(
                  spacing: 8,
                  children: ['📚', '💡', '🎯', '🚀', '⚡', '🔥', '📊', '🏆']
                      .map((emoji) => GestureDetector(
                            onTap: () => setState(() => selectedEmoji = emoji),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: selectedEmoji == emoji
                                    ? AppTheme.neonEmerald.withOpacity(0.2)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selectedEmoji == emoji
                                      ? AppTheme.neonEmerald
                                      : Colors.transparent,
                                ),
                              ),
                              child: Text(emoji, style: const TextStyle(fontSize: 24)),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  style: GoogleFonts.dmSans(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Group Name',
                    labelStyle: GoogleFonts.dmSans(color: Colors.white60),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  style: GoogleFonts.dmSans(color: Colors.white),
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    labelStyle: GoogleFonts.dmSans(color: Colors.white60),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  title: Text(
                    'Private Group',
                    style: GoogleFonts.dmSans(color: Colors.white),
                  ),
                  subtitle: Text(
                    'Invite-only group',
                    style: GoogleFonts.dmSans(color: Colors.white60, fontSize: 12),
                  ),
                  value: isPrivate,
                  onChanged: (val) => setState(() => isPrivate = val ?? false),
                  activeColor: AppTheme.neonEmerald,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.dmSans(color: Colors.white60)),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  _createGroup(
                    nameController.text.trim(),
                    descController.text.trim(),
                    selectedEmoji,
                    isPrivate,
                  );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.neonEmerald),
              child: Text(
                'Create',
                style: GoogleFonts.dmSans(color: AppTheme.deepSpaceBlue),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createGroup(String name, String description, String emoji, bool isPrivate) async {
    final userId = AuthService.currentUserId;
    if (userId == null) return;

    try {
      // Create group
      final groupData = await SupabaseService.client
          .from('study_groups')
          .insert({
            'name': name,
            'description': description,
            'icon_emoji': emoji,
            'is_private': isPrivate,
            'created_by': userId,
          })
          .select()
          .single();

      // Add creator as member
      await SupabaseService.client.from('study_group_members').insert({
        'study_group_id': groupData['id'],
        'user_id': userId,
        'role': 'admin',
      });

      // Reload groups
      _loadGroups();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Group "$name" created!'),
            backgroundColor: AppTheme.neonEmerald,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create group: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _joinGroup(StudyGroup group) async {
    final userId = AuthService.currentUserId;
    if (userId == null) return;

    try {
      await SupabaseService.client.from('study_group_members').insert({
        'study_group_id': group.id,
        'user_id': userId,
        'role': 'member',
      });

      _loadGroups();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Joined "${group.name}"!'),
            backgroundColor: AppTheme.neonEmerald,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to join group: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _leaveGroup(StudyGroup group) async {
    final userId = AuthService.currentUserId;
    if (userId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: Text('Leave Group?', style: GoogleFonts.outfit(color: Colors.white)),
        content: Text(
          'Are you sure you want to leave "${group.name}"?',
          style: GoogleFonts.dmSans(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.dmSans(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Leave', style: GoogleFonts.dmSans()),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await SupabaseService.client
          .from('study_group_members')
          .delete()
          .eq('study_group_id', group.id)
          .eq('user_id', userId);

      _loadGroups();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Left "${group.name}"'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to leave group: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
