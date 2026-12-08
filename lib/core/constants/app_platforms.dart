enum VideoPlatform {
  youtube('YouTube'),
  tiktok('TikTok'),
  instagram('Instagram'),
  twitter('X (Twitter)'),
  facebook('Facebook'),
  dailymotion('Dailymotion'),
  other('Lainnya');

  final String displayName;
  const VideoPlatform(this.displayName);
}

class PlatformMetadata {
  final VideoPlatform platform;
  final String name;
  final String shortTag;
  final List<String> domains;

  const PlatformMetadata({
    required this.platform,
    required this.name,
    required this.shortTag,
    required this.domains,
  });
}

abstract class AppPlatforms {
  static const List<PlatformMetadata> supported = [
    PlatformMetadata(
      platform: VideoPlatform.youtube,
      name: 'YouTube',
      shortTag: 'YT',
      domains: ['youtube.com', 'youtu.be', 'm.youtube.com', 'music.youtube.com'],
    ),
    PlatformMetadata(
      platform: VideoPlatform.tiktok,
      name: 'TikTok',
      shortTag: 'TT',
      domains: ['tiktok.com', 'vt.tiktok.com', 'vm.tiktok.com'],
    ),
    PlatformMetadata(
      platform: VideoPlatform.instagram,
      name: 'Instagram',
      shortTag: 'IG',
      domains: ['instagram.com', 'instagr.am'],
    ),
    PlatformMetadata(
      platform: VideoPlatform.twitter,
      name: 'X / Twitter',
      shortTag: 'X',
      domains: ['twitter.com', 'x.com', 'mobile.twitter.com'],
    ),
    PlatformMetadata(
      platform: VideoPlatform.facebook,
      name: 'Facebook',
      shortTag: 'FB',
      domains: ['facebook.com', 'fb.watch', 'fb.com', 'm.facebook.com'],
    ),
    PlatformMetadata(
      platform: VideoPlatform.dailymotion,
      name: 'Dailymotion',
      shortTag: 'DM',
      domains: ['dailymotion.com', 'dai.ly'],
    ),
  ];
}

