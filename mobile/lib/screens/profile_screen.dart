import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Profile Header
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.neonEmerald,
                      AppTheme.electricPurple,
                    ],
                  ),
                ),
                child: const CircleAvatar(
                  radius: 50,
                  backgroundColor: AppTheme.deepSpaceBlue,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Future Engineer',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'member@civilaura.app',
                style: GoogleFonts.dmSans(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 32),

              // Stats Cards
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            '47',
                            style: GoogleFonts.outfit(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.neonEmerald,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tests Taken',
                            style: GoogleFonts.dmSans(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            '89%',
                            style: GoogleFonts.outfit(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.electricPurple,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Accuracy',
                            style: GoogleFonts.dmSans(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Settings
              GlassCard(
                child: Column(
                  children: [
                    _buildSettingItem(Icons.notifications, 'Notifications'),
                    _buildDivider(),
                    _buildSettingItem(Icons.lock, 'Privacy'),
                    _buildDivider(),
                    _buildSettingItem(Icons.help, 'Help & Support'),
                    _buildDivider(),
                    _buildSettingItem(Icons.logout, 'Logout', isDestructive: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingItem(IconData icon, String title, {bool isDestructive = false}) {
    return Builder(
      builder: (context) => ListTile(
        leading: Icon(icon, color: isDestructive ? Colors.red : AppTheme.neonEmerald),
        title: Text(
          title,
          style: GoogleFonts.dmSans(
            color: isDestructive ? Colors.red : Colors.white,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        onTap: () {
          String message;
          if (title == 'Logout') {
            message = 'Logout feature coming soon!';
          } else {
            message = '$title settings opened!';
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: isDestructive ? Colors.red : AppTheme.neonEmerald,
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      color: Colors.white.withOpacity(0.1),
      height: 1,
    );
  }
}
