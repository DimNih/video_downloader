import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/history_entry.dart';
import '../../data/repositories/history_repository.dart';

final historyRepositoryProvider = Provider<HistoryRepository>(
  (_) => HistoryRepository(),
);

final historyFilterProvider = StateProvider<String>((_) => 'Semua');

final historyListProvider = FutureProvider<List<HistoryEntry>>((ref) {
  return ref.read(historyRepositoryProvider).getAll();
});

