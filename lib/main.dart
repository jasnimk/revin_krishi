import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/app_theme.dart';
import 'core/di/injection_container.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'features/navigation/cubit/navigation_cubit.dart';
import 'features/navigation/presentation/pages/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await setupDependencyInjection();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Revin Krishi',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(.75),
              ),
              child: child!,
            );
          },
          home: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => getIt<NavigationCubit>(),
              ),
              BlocProvider(
                create: (context) => getIt<DashboardBloc>(),
              ),
            ],
            child: const MainPage(),
          ),
        );
      },
    );
  }
}
