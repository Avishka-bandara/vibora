import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/glass_card.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Settings',
        subtitle: 'Preferences & System',
        showBackButton: true,
      ),
      body: GradientBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          physics: const BouncingScrollPhysics(),
          children: [
            // Section 1: Video Downloader Preferences
            Text('Video Downloader', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Default Video Resolution'),
                    subtitle: Text('Selected: ${state.defaultVideoQuality}'),
                    trailing: DropdownButton<String>(
                      value: state.defaultVideoQuality,
                      dropdownColor: AppColors.surfaceElevated,
                      underline: const SizedBox(),
                      items: AppConstants.videoResolutions.map((res) {
                        return DropdownMenuItem(value: res, child: Text(res));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) notifier.setDefaultVideoQuality(val);
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 2: Audio Conversion Preferences
            Text('Audio Converter', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Default Audio Format'),
                    subtitle: Text('Selected: ${state.defaultAudioFormat}'),
                    trailing: DropdownButton<String>(
                      value: state.defaultAudioFormat,
                      dropdownColor: AppColors.surfaceElevated,
                      underline: const SizedBox(),
                      items: AppConstants.supportedAudioFormats.map((fmt) {
                        return DropdownMenuItem(value: fmt, child: Text(fmt));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) notifier.setDefaultAudioFormat(val);
                      },
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Default MP3 Bitrate'),
                    subtitle: Text('${state.defaultAudioBitrate} kbps'),
                    trailing: DropdownButton<int>(
                      value: state.defaultAudioBitrate,
                      dropdownColor: AppColors.surfaceElevated,
                      underline: const SizedBox(),
                      items: AppConstants.mp3Bitrates.map((rate) {
                        return DropdownMenuItem(value: rate, child: Text('$rate kbps'));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) notifier.setDefaultAudioBitrate(val);
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 3: Notifications & Storage
            Text('System & Storage', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Download Notifications'),
                    subtitle: const Text('Real-time progress alerts'),
                    activeColor: AppColors.primary,
                    value: state.notificationsEnabled,
                    onChanged: (val) => notifier.setNotificationsEnabled(val),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Downloaded Media Storage'),
                    subtitle: Text(Formatters.formatBytes(state.totalStorageBytes)),
                    trailing: IconButton(
                      icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                      onPressed: () => notifier.refreshStorage(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 4: Compliance & Copyright Guidelines
            Text('Legal & Compliance', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Text('Content Policy', style: AppTypography.titleSmall),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Vibora strictly respects intellectual property rights, platform terms of service, and DRM encryption. The app does not circumvent authentication or access controls. Only download content you own or are legally authorized to access.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Version info
            Center(
              child: Column(
                children: [
                  Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    style: AppTypography.labelMedium.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppConstants.appTagline,
                    style: AppTypography.bodySmall.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
