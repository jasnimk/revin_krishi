import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/storage_service.dart';
import '../../cubit/navigation_cubit.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../../explorer/presentation/pages/crop_explorer_page.dart';
import '../../../explorer/presentation/bloc/crop_explorer_bloc.dart';
import '../../../weather/presentation/pages/weather_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../profile/presentation/widgets/profile_collection_sheet.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final _storageService = getIt<StorageService>();
  bool _hasShownProfileSheet = false;
  DateTime? _lastBackPressed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowProfileSheet();
    });
  }

  void _checkAndShowProfileSheet() {
    if (!_hasShownProfileSheet && !_storageService.isProfileCompleted()) {
      _hasShownProfileSheet = true;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        isDismissible: false,
        enableDrag: false,
        builder: (context) => ProfileCollectionSheet(
          onProfileSaved: (profile) {
            _storageService.saveUserProfile(profile);
          },
          isEditing: false,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
       DashboardPage(),
      BlocProvider(
        create: (context) => getIt<CropExplorerBloc>(),
        child: const CropExplorerPage(),
      ),
      const WeatherPage(),
      const ProfilePage(),
    ];

    return BlocBuilder<NavigationCubit, int>(
      builder: (context, selectedIndex) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;

            // If not on home screen, navigate to home
            if (selectedIndex != 0) {
              context.read<NavigationCubit>().changeTab(0);
              return;
            }

            // If on home screen, show exit confirmation
            final now = DateTime.now();
            if (_lastBackPressed == null ||
                now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
              _lastBackPressed = now;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Press back again to exit'),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  margin: EdgeInsets.only(
                    bottom: 80.h,
                    left: 16.w,
                    right: 16.w,
                  ),
                ),
              );
            } else {
              // Exit the app
              Navigator.of(context).pop();
            }
          },
          child: Scaffold(
            body: IndexedStack(
              index: selectedIndex,
              children: pages,
            ),
            bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: selectedIndex,
              onTap: (index) {
                context.read<NavigationCubit>().changeTab(index);
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.surface,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textLight,
              selectedFontSize: 12.sp,
              unselectedFontSize: 12.sp,
              selectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w400,
              ),
              items: [
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: FaIcon(
                      FontAwesomeIcons.house,
                      size: 20.sp,
                    ),
                  ),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: FaIcon(
                      FontAwesomeIcons.seedling,
                      size: 20.sp,
                    ),
                  ),
                  label: 'Explorer',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: FaIcon(
                      FontAwesomeIcons.cloudSun,
                      size: 20.sp,
                    ),
                  ),
                  label: 'Weather',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: FaIcon(
                      FontAwesomeIcons.user,
                      size: 20.sp,
                    ),
                  ),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }
}
