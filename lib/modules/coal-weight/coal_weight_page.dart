import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/constants/app_colors.dart';
import 'package:flutter_eapps/modules/fuel_dist/fuel_dist_provider.dart';
import 'package:flutter_eapps/widget/appbar-widget.dart';
import 'package:flutter_eapps/widget/loading-list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_eapps/modules/fuel_dist/add_fuel_session.dart';

class CoalWeightPage extends ConsumerStatefulWidget {
  const CoalWeightPage({super.key});

  @override
  ConsumerState<CoalWeightPage> createState() => _CoalWeightPageState();
}

class _CoalWeightPageState extends ConsumerState<CoalWeightPage>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSession = ref.watch(getCurrentFuelSessionProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CustAppBar(
              title: 'Berat Batu Bara',
              trailing: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: AppColors.black.withValues(alpha: 0.0),
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.receipt_long,
                      size: 24,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: Maintenance(message: "Fitur Sedang Dalam Pengembangan"),
            ),
          ],
        ),
      ),
    );
  }
}
