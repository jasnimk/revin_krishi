import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/custom_snackbar.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/models/crop_model.dart';
import '../bloc/crop_explorer_bloc.dart';
import '../bloc/crop_explorer_event.dart';
import '../bloc/crop_explorer_state.dart';
import '../widgets/crop_card.dart';
import '../widgets/shimmer/crop_explorer_shimmer.dart';
import '../../../crop_detail/presentation/pages/crop_detail_page.dart';
import '../../../crop_detail/presentation/bloc/crop_detail_bloc.dart';

class CropExplorerPage extends StatefulWidget {
  const CropExplorerPage({super.key});

  @override
  State<CropExplorerPage> createState() => _CropExplorerPageState();
}

class _CropExplorerPageState extends State<CropExplorerPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CropExplorerBloc>().add(const LoadCrops());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Crop Explorer',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            color: AppColors.text,
            onPressed: () => CustomSnackbar.comingSoon(context),
          ),
        ],
      ),
      body: BlocBuilder<CropExplorerBloc, CropExplorerState>(
        builder: (context, state) {
          if (state is CropExplorerLoading) {
            return const CropExplorerShimmer();
          }

          if (state is CropExplorerError) {
            return ErrorStateView(
              message: state.message,
              onRetry: () {
                context.read<CropExplorerBloc>().add(const LoadCrops());
              },
            );
          }

          if (state is CropExplorerEmpty) {
            return EmptyStateView(
              message: 'No crops found',
              icon: Icons.search_off,
              action: ElevatedButton(
                onPressed: () {
                  _searchController.clear();
                  context.read<CropExplorerBloc>().add(const LoadCrops());
                },
                child: const Text('Clear Search'),
              ),
            );
          }

          if (state is CropExplorerLoaded) {
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      _buildSearchBar(context, state),
                      SizedBox(height: 16.h),
                      _buildCategoryChips(context, state),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.all(16.w),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                    ),
                    itemCount: state.filteredCrops.length,
                    itemBuilder: (context, index) {
                      final crop = state.filteredCrops[index];
                      return CropCard(
                        crop: crop,
                        onTap: () => _navigateToCropDetail(context, crop),
                      );
                    },
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, CropExplorerLoaded state) {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        context.read<CropExplorerBloc>().add(SearchCrops(value));
      },
      decoration: InputDecoration(
        hintText: 'Search crop (e.g., Rice, Wheat)',
        hintStyle: TextStyle(
          fontSize: 14.sp,
          color: AppColors.textLight,
        ),
        prefixIcon: Icon(
          Icons.search,
          color: AppColors.textLight,
          size: 20.sp,
        ),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 12.h,
        ),
      ),
    );
  }

  Widget _buildCategoryChips(BuildContext context, CropExplorerLoaded state) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: CropCategory.values.map((category) {
          final isSelected = state.selectedCategory == category;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: FilterChip(
              label: Text(category.displayName),
              selected: isSelected,
              onSelected: (selected) {
                context.read<CropExplorerBloc>().add(FilterCrops(category));
              },
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.text,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 8.h,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _navigateToCropDetail(BuildContext context, CropModel crop) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (context) => getIt<CropDetailBloc>(),
          child: CropDetailPage(
            cropId: crop.id,
            cropName: crop.commonName,
          ),
        ),
      ),
    );
  }
}
