import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/scheduled_post_model.dart';
import '../../core/services/scheduling_service.dart';

final schedulingServiceProvider = Provider<SchedulingService>((ref) {
  return SchedulingService();
});

final scheduleProvider = StateNotifierProvider<ScheduleNotifier, ScheduleState>((ref) {
  final schedulingService = ref.watch(schedulingServiceProvider);
  return ScheduleNotifier(schedulingService);
});

class ScheduleState {
  final bool isLoading;
  final List<ScheduledPost> scheduledPosts;
  final List<ScheduledPost> upcomingPosts;
  final List<ScheduledPost> overduePosts;
  final ScheduleViewType viewType;
  final DateTime? selectedDate;
  final String? error;

  const ScheduleState({
    this.isLoading = false,
    this.scheduledPosts = const [],
    this.upcomingPosts = const [],
    this.overduePosts = const [],
    this.viewType = ScheduleViewType.list,
    this.selectedDate,
    this.error,
  });

  ScheduleState copyWith({
    bool? isLoading,
    List<ScheduledPost>? scheduledPosts,
    List<ScheduledPost>? upcomingPosts,
    List<ScheduledPost>? overduePosts,
    ScheduleViewType? viewType,
    DateTime? selectedDate,
    String? error,
  }) {
    return ScheduleState(
      isLoading: isLoading ?? this.isLoading,
      scheduledPosts: scheduledPosts ?? this.scheduledPosts,
      upcomingPosts: upcomingPosts ?? this.upcomingPosts,
      overduePosts: overduePosts ?? this.overduePosts,
      viewType: viewType ?? this.viewType,
      selectedDate: selectedDate ?? this.selectedDate,
      error: error ?? this.error,
    );
  }
}

enum ScheduleViewType {
  list,
  calendar,
  upcoming,
}

class ScheduleNotifier extends StateNotifier<ScheduleState> {
  final SchedulingService _schedulingService;

  ScheduleNotifier(this._schedulingService) : super(const ScheduleState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await _schedulingService.initialize();
    await loadScheduledPosts();
  }

  Future<void> loadScheduledPosts() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final allPosts = await _schedulingService.getScheduledPosts();
      final upcomingPosts = await _schedulingService.getUpcomingPosts();
      final overduePosts = await _schedulingService.getOverduePosts();

      state = state.copyWith(
        isLoading: false,
        scheduledPosts: allPosts,
        upcomingPosts: upcomingPosts,
        overduePosts: overduePosts,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> addScheduledPost(ScheduledPost post) async {
    try {
      await _schedulingService.addScheduledPost(post);
      await loadScheduledPosts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateScheduledPost(ScheduledPost post) async {
    try {
      await _schedulingService.updateScheduledPost(post);
      await loadScheduledPosts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteScheduledPost(String postId) async {
    try {
      await _schedulingService.deleteScheduledPost(postId);
      await loadScheduledPosts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void setViewType(ScheduleViewType viewType) {
    state = state.copyWith(viewType: viewType);
  }

  void setSelectedDate(DateTime? date) {
    state = state.copyWith(selectedDate: date);
  }

  List<ScheduledPost> getPostsForDate(DateTime date) {
    return state.scheduledPosts.where((post) {
      return post.scheduledDate.year == date.year &&
             post.scheduledDate.month == date.month &&
             post.scheduledDate.day == date.day;
    }).toList();
  }

  List<ScheduledPost> getScheduledPosts() {
    return state.scheduledPosts.where((post) => post.status == PostStatus.scheduled).toList();
  }

  List<ScheduledPost> getPublishedPosts() {
    return state.scheduledPosts.where((post) => post.status == PostStatus.published).toList();
  }

  List<ScheduledPost> getFailedPosts() {
    return state.scheduledPosts.where((post) => post.status == PostStatus.failed).toList();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void refresh() {
    loadScheduledPosts();
  }
}