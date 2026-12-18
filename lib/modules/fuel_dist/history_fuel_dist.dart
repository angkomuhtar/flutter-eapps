import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/constants/app_colors.dart';
import 'package:flutter_eapps/widget/card-widget.dart';
import 'package:flutter_eapps/widget/loading-list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:flutter_eapps/modules/fuel_dist/fuel_dist_provider.dart';
import 'package:flutter_eapps/widget/dropdown-widget.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as Picker;
import 'package:flutter_eapps/widget/appbar-widget.dart';

class HistoryFuelDistPage extends ConsumerStatefulWidget {
  const HistoryFuelDistPage({super.key});

  @override
  ConsumerState<HistoryFuelDistPage> createState() =>
      _HistoryFuelDistPageState();
}

class Options {
  final String value;
  final String label;
  const Options({required this.value, required this.label});
}

class _HistoryFuelDistPageState extends ConsumerState<HistoryFuelDistPage> {
  final _scrollController = ScrollController();
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String selectedFilter = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isLoadingMore) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      _hasMore = ref.read(historyFuelSessionProvider.notifier).hasMore;
      if (!_hasMore) return;
      _isLoadingMore = true;
      ref.read(historyFuelSessionProvider.notifier).loadMore().then((_) {
        _isLoadingMore = false;
      });
    }
  }

  void _setFilter(String filter) {
    setState(() {
      selectedFilter = filter;
    });
    ref.read(historyFuelSessionProvider.notifier).setFilter(filter);
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyFuelSessionProvider);
    final hasMore = ref.read(historyFuelSessionProvider.notifier).hasMore;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CustAppBar(title: 'History Sesi Bahan Bakar'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                spacing: 8,
                children: [
                  TypeButton(
                    text: 'Semua',
                    isSelected: selectedFilter == '',
                    onTap: () {
                      _setFilter('');
                    },
                  ),
                  TypeButton(
                    text: 'Aktif',
                    isSelected: selectedFilter == 'open',
                    onTap: () {
                      _setFilter('open');
                    },
                  ),
                  TypeButton(
                    text: 'Selesai',
                    isSelected: selectedFilter == 'closed',
                    onTap: () {
                      _setFilter('closed');
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: historyAsync.when(
                data: (data) {
                  if (data.isEmpty) {
                    return Center(
                      child: EmptyList(message: 'Belum ada laporan'),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(historyFuelSessionProvider.notifier).refresh(),
                    child: Stack(
                      children: [
                        ListView.separated(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                          itemCount: data.length + 1,
                          separatorBuilder: (context, index) => Gap(12),
                          itemBuilder: (context, index) {
                            if (index == data.length) {
                              if (!hasMore) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Semua data sudah ditampilkan',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColors.secondaryLight,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            final item = data[index];
                            return GestureDetector(
                              onTap: () {
                                context.push('/fuel-session/${item.id}');
                              },
                              child: CardWidget(
                                header: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${item.fuelTruck.code} - ${item.fuelTruck.name}',
                                          softWrap: true,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: AppColors.black,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Gap(4),
                                        Text(
                                          'Driver ${item.driver.name}',
                                          softWrap: true,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.blueGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: item.isOpen
                                                ? AppColors.primary
                                                : AppColors.grey,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                item.isOpen
                                                    ? Icons
                                                          .check_circle_outline_rounded
                                                    : Icons
                                                          .lock_outline_rounded,
                                                size: 12,
                                                color: AppColors.white,
                                              ),
                                              const Gap(4),
                                              Text(
                                                item.isOpen
                                                    ? 'Sesi Aktif'
                                                    : 'Selesai',
                                                style: const TextStyle(
                                                  color: AppColors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Gap(4),
                                        Text(
                                          'Shift ${item.shift}',
                                          softWrap: true,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.blueGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                content: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Mulai',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                DateFormat(
                                                  'dd MMM yyyy - HH:mm',
                                                ).format(item.openedAt),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Selesai',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                item.status == 'open'
                                                    ? 'Masih Berjalan'
                                                    : DateFormat(
                                                        'dd MMM yyyy - HH:mm',
                                                      ).format(item.openedAt),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  AppColors.white,
                                  AppColors.white.withValues(alpha: 0.8),
                                  AppColors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                loading: () => Center(child: LoadingList()),
                error: (e, st) => Center(child: ErrorList()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TypeButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const TypeButton({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? AppColors.white : AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
