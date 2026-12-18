import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/constants/app_colors.dart';
import 'package:flutter_eapps/modules/fuel_dist/add_fuel_dist.dart';
import 'package:flutter_eapps/modules/fuel_dist/fuel_dist_provider.dart';
import 'package:flutter_eapps/widget/appbar-widget.dart';
import 'package:flutter_eapps/widget/loading-list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_eapps/modules/fuel_dist/add_fuel_session.dart';

final fuelDistTabControllerProvider = StateProvider<TabController?>(
  (ref) => null,
);

class FuelDistPage extends ConsumerStatefulWidget {
  const FuelDistPage({super.key});

  @override
  ConsumerState<FuelDistPage> createState() => _FuelDistPageState();
}

class _FuelDistPageState extends ConsumerState<FuelDistPage>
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
              title: 'Distribusi Bahan Bakar',
              trailing: ElevatedButton(
                onPressed: () {
                  context.push('/fuel-distribution/history');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: AppColors.black.withValues(alpha: 0.0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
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
              child: currentSession.when(
                data: (session) {
                  if (session == null) {
                    return AddFuelSessionWidget();
                  }
                  return AddFuelDistWidget(session: session);
                },
                loading: () => const Center(child: LoadingList()),
                error: (e, st) =>
                    Center(child: ErrorList(message: e.toString())),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
