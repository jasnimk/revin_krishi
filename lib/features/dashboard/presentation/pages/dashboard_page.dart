import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/custom_snackbar.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/storage_service.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../widgets/weather_card.dart';
import '../widgets/crop_card.dart';
import '../widgets/advisory_card.dart';
import '../widgets/task_item.dart';
import '../widgets/shimmer/dashboard_shimmer.dart';
import '../../data/models/crop_summary_model.dart';
import '../../../crop_detail/presentation/pages/crop_detail_page.dart';
import '../../../crop_detail/presentation/bloc/crop_detail_bloc.dart';

class DashboardPage extends StatefulWidget {
  

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _storageService = getIt<StorageService>();
  String _userName = 'Farmer';

  @override
  void initState() {
    super.initState();
    _loadUserNameSync();
    _storageService.profileNotifier.addListener(_onProfileChanged);
    context.read<DashboardBloc>().add(const LoadDashboard());
  }

  @override
  void dispose() {
    _storageService.profileNotifier.removeListener(_onProfileChanged);
    super.dispose();
  }

  void _onProfileChanged() {
    final profile = _storageService.profileNotifier.value;
    if (profile != null && profile.name.isNotEmpty) {
      if (mounted) {
        setState(() {
          _userName = profile.name;
        });
      }
    }
  }

  void _loadUserNameSync() {
    final profile = _storageService.getUserProfile();
    if (profile != null && profile.name.isNotEmpty) {
      _userName = profile.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            toolbarHeight: 80.h,
            title: state is DashboardLoaded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _getGreeting(),
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14.sp,
                            color: Colors.white70,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${state.data.location.city}, ${state.data.location.state}',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.white70,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Text(
                    _getGreeting(),
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                onPressed: () => CustomSnackbar.comingSoon(context),
              ),
              IconButton(
                icon: const Icon(Icons.account_circle, color: Colors.white),
                onPressed: () => CustomSnackbar.comingSoon(context),
              ),
            ],
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, DashboardState state) {
    if (state is DashboardLoading) {
      return const DashboardShimmer();
    }

    if (state is DashboardError) {
      return ErrorStateView(
        message: state.message,
        onRetry: () {
          context.read<DashboardBloc>().add(const LoadDashboard());
        },
      );
    }

    if (state is DashboardLoaded) {
      final data = state.data;

      return RefreshIndicator(
        onRefresh: () async {
          context.read<DashboardBloc>().add(const LoadDashboard());
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WeatherCard(weather: data.weather),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Active Crops',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        TextButton(
                          onPressed: () => CustomSnackbar.comingSoon(context),
                          child: Text(
                            'View All',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    SizedBox(
                      height: 240.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: data.crops.length,
                        itemBuilder: (context, index) {
                          final crop = data.crops[index];
                          return CropCard(
                            crop: crop,
                            onTap: () => _navigateToCropDetail(context, crop),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'Daily Advisory',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    AdvisoryCard(advisory: data.advisory),
                    SizedBox(height: 24.h),
                    Text(
                      'Upcoming Tasks',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: data.tasks.length,
                      itemBuilder: (context, index) {
                        return TaskItem(task: data.tasks[index]);
                      },
                    ),
                    SizedBox(height: 20.h),
                ],
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning, $_userName';
    if (hour < 17) return 'Good Afternoon, $_userName';
    return 'Good Evening, $_userName';
  }

  void _navigateToCropDetail(BuildContext context, CropSummaryModel crop) {
    // Map crop names to API IDs (mock mapping for demonstration)
    final cropIdMap = {
      'Rice': 1,
      'Tomato': 3,
      'Wheat': 2,
    };

    final cropId = cropIdMap[crop.name] ?? 1; // Default to 1 if not found

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (context) => getIt<CropDetailBloc>(),
          child: CropDetailPage(
            cropId: cropId,
            cropName: crop.name,
          ),
        ),
      ),
    );
  }
}
