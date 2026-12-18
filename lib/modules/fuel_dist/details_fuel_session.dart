import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/constants/app_colors.dart';
import 'package:flutter_eapps/core/models/fuel_dist_model.dart';
import 'package:flutter_eapps/widget/card-widget.dart';
import 'package:flutter_eapps/widget/loading-list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:flutter_eapps/modules/fuel_dist/fuel_dist_provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_eapps/widget/appbar-widget.dart';

class DetailsFuelSessionPage extends ConsumerStatefulWidget {
  final String id;
  const DetailsFuelSessionPage({super.key, required this.id});

  @override
  ConsumerState<DetailsFuelSessionPage> createState() =>
      _DetailsFuelSessionPageState();
}

class Options {
  final String value;
  final String label;
  const Options({required this.value, required this.label});
}

class _DetailsFuelSessionPageState
    extends ConsumerState<DetailsFuelSessionPage> {
  final nf = NumberFormat.decimalPattern('id');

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
    final id = widget.id;
    final session = ref.watch(getDetailFuelSessionProvider(id: id));

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CustAppBar(title: 'Detail Sesi Bahan Bakar'),

            Expanded(
              child: session.when(
                data: (data) {
                  final issues = data.issues ?? [];
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        CardWidget(
                          header: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${data.fuelTruck.code} - ${data.fuelTruck.name}',
                                        softWrap: true,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: AppColors.black,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Gap(4),
                                      Text(
                                        '${DateFormat('EEE, dd MMM yyyy | hh:mm').format(data.openedAt)} - ${data.closedAt != null ? DateFormat('hh:mm').format(data.closedAt!) : 'sekarang'}',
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
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: data.isOpen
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
                                              data.isOpen
                                                  ? Icons
                                                        .check_circle_outline_rounded
                                                  : Icons.lock_outline_rounded,
                                              size: 12,
                                              color: AppColors.white,
                                            ),
                                            const Gap(4),
                                            Text(
                                              data.isOpen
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
                                    ],
                                  ),
                                ],
                              ),
                              Gap(12),
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.tertiary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Driver',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        Text(
                                          data.driver.name,
                                          style: TextStyle(
                                            color: AppColors.black,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text('Shift ${data.shift}'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          content: Column(
                            spacing: 12,
                            children: [
                              Row(
                                spacing: 12,
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.tertiary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Total Liter',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          Text(
                                            '${nf.format(data.issueSummary.totalLiters)} L',
                                            style: TextStyle(
                                              color: AppColors.black,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.tertiary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Unit Terisi',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          Text(
                                            '${data.issueSummary.count} unit',
                                            style: TextStyle(
                                              color: AppColors.black,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                spacing: 12,
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.tertiary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Flowmeter',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          Text(
                                            '${data.openingMeter} - ${data.closingMeter ?? ''}',
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: AppColors.black,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Gap(16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Daftar Pengisian Unit',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.green,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: 2,
                                horizontal: 8,
                              ),
                              child: Text(
                                data.issueSummary.count.toString(),
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Gap(8),
                        if (issues.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('Belum ada pengisian'),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: issues.length,
                            separatorBuilder: (_, __) => const Gap(12),
                            itemBuilder: (_, i) =>
                                _IssueTile(issue: issues[i], nf: nf),
                          ),
                      ],
                    ),
                  );
                },
                loading: () => Center(child: LoadingList()),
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

class _IssueTile extends StatelessWidget {
  final FuelIssueModel issue;
  final NumberFormat nf;
  const _IssueTile({required this.issue, required this.nf});

  IconData get _icon => switch (issue.recipientType) {
    'asset' => Icons.local_shipping_outlined,
    'subcont' => Icons.business_outlined,
    _ => Icons.more_horiz_rounded,
  };

  (String, Color)? get _tag => switch (issue.recipientType) {
    'asset' when issue.isOutOfBudget => (
      'Unit (Non Budget)',
      AppColors.warning,
    ),
    'asset' => ('Unit', AppColors.info),
    'subcont' => ('Subcont', AppColors.secondaryLight),
    'others' => ('Lainnya', AppColors.grey),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final tag = _tag;
    final meta = [
      if (issue.hourMeter != null) 'HM ${nf.format(issue.hourMeter)}',
      DateFormat('HH.mm').format(issue.transactedAt),
    ].join(' · ');
    final note = issue.isVoid
        ? issue.voidReason
        : (issue.isOutOfBudget && (issue.outOfBudgetNote ?? '').isNotEmpty)
        ? 'Non budget: ${issue.outOfBudgetNote}'
        : issue.notes;

    return Opacity(
      opacity: issue.isVoid ? .5 : 1,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: .1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(_icon, size: 20, color: AppColors.primary),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        issue.recipientType == 'subcont' &&
                                issue.recipient.company != null
                            ? '${issue.recipient.code ?? '-'} · ${issue.recipient.company}'
                            : issue.recipient.label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.black,
                        ),
                      ),
                      if (tag != null)
                        Container(
                          margin: const EdgeInsets.only(top: 2, bottom: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: tag.$2.withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag.$1,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: tag.$2,
                            ),
                          ),
                        ),
                      Text(
                        meta,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${nf.format(issue.liters)} L',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                    decoration: issue.isVoid
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ],
            ),
            if (note != null && note.isNotEmpty) ...[
              const Gap(8),
              const Divider(height: 1, color: AppColors.divider),
              const Gap(8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Catatan: $note',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
