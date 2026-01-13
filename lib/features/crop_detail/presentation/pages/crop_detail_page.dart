import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/custom_snackbar.dart';
import '../bloc/crop_detail_bloc.dart';
import '../bloc/crop_detail_event.dart';
import '../bloc/crop_detail_state.dart';
import '../widgets/crop_header.dart';
import '../widgets/metric_card.dart';
import '../widgets/irrigation_advisory_card.dart';
import '../widgets/fertilizer_section.dart';
import '../widgets/expert_help_card.dart';

class CropDetailPage extends StatefulWidget {
  final int cropId;
  final String? cropName;

  const CropDetailPage({
    super.key,
    required this.cropId,
    this.cropName,
  });

  @override
  State<CropDetailPage> createState() => _CropDetailPageState();
}

class _CropDetailPageState extends State<CropDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<CropDetailBloc>().add(LoadCropDetail(widget.cropId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Crop Details',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black),
            onPressed: () => CustomSnackbar.comingSoon(context),
          ),
        ],
      ),
      body: BlocBuilder<CropDetailBloc, CropDetailState>(
        builder: (context, state) {
          if (state is CropDetailLoading) {
            return const LoadingView();
          }

          if (state is CropDetailError) {
            return ErrorStateView(
              message: state.message,
              onRetry: () {
                context.read<CropDetailBloc>().add(LoadCropDetail(widget.cropId));
              },
            );
          }

          if (state is CropDetailLoaded) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CropHeader(
                    crop: state.crop,
                    growthStage: 'Vegetative Growth Stage',
                    growthDay: state.crop.growthDays,
                  ),
                  SizedBox(height: 16.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: MetricCard(
                                icon: Icons.water_drop,
                                iconColor: Colors.blue,
                                label: 'WATER',
                                value: state.crop.waterRequirement,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: MetricCard(
                                icon: Icons.landscape,
                                iconColor: Colors.brown,
                                label: 'SOIL',
                                value: state.crop.soilType,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: MetricCard(
                                icon: Icons.thermostat,
                                iconColor: Colors.orange,
                                label: 'TEMP',
                                value: state.crop.temperatureRange,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        IrrigationAdvisoryCard(
                          schedule: state.irrigationSchedule,
                        ),
                        SizedBox(height: 20.h),
                        FertilizerSection(
                          recommendations: state.fertilizerRecommendations,
                          advisoryNote: state.advisoryNote,
                        ),
                        SizedBox(height: 20.h),
                        const ExpertHelpCard(),
                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
