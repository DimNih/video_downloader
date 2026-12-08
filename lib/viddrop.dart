// Core
export 'core/constants/app_colors.dart';
export 'core/constants/app_platforms.dart';
export 'core/errors/app_exception.dart';
export 'core/network/dio_client.dart';
export 'core/theme/app_theme.dart';
export 'core/utils/formatters.dart';
export 'core/utils/url_validator.dart';

// App
export 'app.dart';

// Feature: Downloader
export 'features/downloader/data/extractors/base_extractor.dart';
export 'features/downloader/data/extractors/dailymotion_extractor.dart';
export 'features/downloader/data/extractors/direct_url_extractor.dart';
export 'features/downloader/data/extractors/extractor_orchestrator.dart';
export 'features/downloader/data/extractors/facebook_extractor.dart';
export 'features/downloader/data/extractors/instagram_extractor.dart';
export 'features/downloader/data/extractors/tiktok_extractor.dart';
export 'features/downloader/data/extractors/twitter_extractor.dart';
export 'features/downloader/data/extractors/youtube_extractor.dart';
export 'features/downloader/data/extractors/ytdlp_extractor.dart';
export 'features/downloader/data/models/video_model.dart';
export 'features/downloader/data/services/download_service.dart';
export 'features/downloader/presentation/controllers/downloader_controller.dart';
export 'features/downloader/presentation/screens/home_screen.dart';
export 'features/downloader/presentation/widgets/platform_chips.dart';
export 'features/downloader/presentation/widgets/url_input_card.dart';
export 'features/downloader/presentation/widgets/video_result_card.dart';

// Feature: History
export 'features/history/data/models/history_entry.dart';
export 'features/history/data/repositories/history_repository.dart';
export 'features/history/presentation/controllers/history_controller.dart';
export 'features/history/presentation/screens/history_screen.dart';

// Feature: Shell & Shared
export 'features/shell/presentation/screens/main_shell.dart';
export 'shared/widgets/app_buttons.dart';
export 'shared/widgets/app_surface.dart';
