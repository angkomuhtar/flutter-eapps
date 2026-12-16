import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/constants/app_colors.dart';
import 'package:flutter_eapps/core/models/asset_model.dart';
import 'package:flutter_eapps/core/models/fuel_dist_model.dart';
import 'package:flutter_eapps/widget/alert-widget.dart';
import 'package:flutter_eapps/widget/text-input.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:flutter_eapps/modules/fuel_dist/fuel_dist_provider.dart';
import 'package:flutter_eapps/widget/dropdown-widget.dart';
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as Picker;
import 'package:flutter_eapps/widget/loading-widget.dart';

class AddFuelDistWidget extends ConsumerStatefulWidget {
  final FuelSessionModel session;

  const AddFuelDistWidget({super.key, required this.session});

  @override
  ConsumerState<AddFuelDistWidget> createState() => _AddFuelDistWidgetState();
}

class Options {
  final String value;
  final String label;
  const Options({required this.value, required this.label});
}

class _AddFuelDistWidgetState extends ConsumerState<AddFuelDistWidget> {
  final _formKey = GlobalKey<FormState>();
  final _formData = <String, dynamic>{};
  final _searchController = TextEditingController();
  final _assetController = TextEditingController();
  final _subContAssetController = TextEditingController();
  final _dateTimeController = TextEditingController();

  int selectedSubcont = 0;
  DateTime? _startSession;
  String _selectedTypes = 'asset';
  bool is_budget = false;
  SubContModel? _selectedSubcont;
  SubContUnitModel? _selectedSubcontUnit;

  String formatDurationHumanReadable(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '$hours jam $minutes menit';
    }
    return '$minutes menit';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _assetController.dispose();
    _subContAssetController.dispose();
    _dateTimeController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(fuelIssueProvider.notifier).syncPending());
    _formData['recipient_type'] = _selectedTypes;
    _startSession = DateTime.now();
    _dateTimeController.text = DateFormat(
      'dd MMM yy HH:mm',
    ).format(_startSession!);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    _formData['id'] = widget.session.id;

    LoadingWidget.show(context, message: 'Menyimpan distribusi...');

    final label = switch (_selectedTypes) {
      'asset' => _assetController.text,
      'subcont' => _selectedSubcontUnit?.hull_number ?? '-',
      _ => _formData['recipient_note']?.toString() ?? '-',
    };
    final (success, errorMessage, savedOffline) = await ref
        .read(fuelIssueProvider.notifier)
        .submit(_formData, label: label);

    if (!mounted) return;

    LoadingWidget.hide(context);

    if (success) {
      _formKey.currentState!.reset();
      setState(() {
        _startSession = DateTime.now();
        _dateTimeController.text = DateFormat(
          'dd MMM yy HH:mm',
        ).format(_startSession!);
        _assetController.clear();
        _selectedSubcont = null;
        _selectedSubcontUnit = null;
        selectedSubcont = 0;
        is_budget = false;
        _formData
          ..clear()
          ..['recipient_type'] = _selectedTypes;
      });

      if (savedOffline) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tersimpan offline, akan disinkronkan'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        await AlertWidget.show(
          context: context,
          title: 'Berhasil',
          description: 'Berhasil Mencatat Distribusi',
          type: 'success',
        );
        ref.invalidate(getCurrentFuelSessionProvider);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage ?? 'Gagal menyimpan distribusi'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final currentBudget = ref.watch(getCurrentBudgetProvider).valueOrNull;
    final subcontCompanies = ref.watch(getSubContProvider).valueOrNull;
    final subcontUnit =
        (ref.watch(getSubContUnitProvider).valueOrNull ??
                const <SubContUnitModel>[])
            .where((unit) => unit.companyId == selectedSubcont)
            .toList();

    final nf = NumberFormat.decimalPattern('id');
    final pending = ref
        .watch(pendingFuelIssuesProvider)
        .where((item) => item.sessionId == session.id)
        .toList();
    final failed = ref
        .watch(failedFuelIssuesProvider)
        .where((item) => item.sessionId == session.id)
        .toList();
    final pendingLiters = pending.fold<double>(0, (sum, e) => sum + e.liters);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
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
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.grey)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 12,
                                      color: AppColors.white,
                                    ),
                                    Gap(4),
                                    Text(
                                      "Sesi Aktif",
                                      style: TextStyle(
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
                                'Shift ${session.shift} - Mulai ${DateFormat('HH:mm').format(session.openedAt)}',
                                softWrap: true,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            ],
                          ),
                          Gap(8),
                          ElevatedButton(
                            onPressed: pending.isEmpty && failed.isEmpty
                                ? () {}
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                side: BorderSide(color: AppColors.primary),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              spacing: 4,
                              children: [
                                const Text(
                                  'Tutup Sesi',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Gap(12),
                      Text(
                        '${session.fuelTruck.code} - ${session.fuelTruck.name}',
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColors.black,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Driver : ${session.driver.name}',
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                      Gap(12),
                    ],
                  ),
                ),
                Gap(12),
                Row(
                  spacing: 16,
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
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sisa Stok',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '${nf.format(session.stock_liters - pendingLiters)} L',
                              style: TextStyle(
                                color: AppColors.black,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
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
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Distribusi',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '${nf.format(session.issueSummary.totalLiters + pendingLiters)} L - ${session.issueSummary.count + pending.length} Unit',
                              style: TextStyle(
                                color: AppColors.black,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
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
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 16),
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
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Form Distribusi BBM',
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        DateFormat('dd MMM yyyy').format(DateTime.now()),
                        softWrap: true,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.secondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Gap(24),
                if (pending.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final synced = await ref
                            .read(fuelIssueProvider.notifier)
                            .syncPending();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              synced > 0
                                  ? '$synced data tersinkron'
                                  : 'Belum bisa sinkron, cek koneksi',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.sync_rounded),
                      label: Text('Sinkronkan (${pending.length})'),
                    ),
                  ),
                  Gap(12),
                ],
                if (failed.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gagal Sinkron (${failed.length})',
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        for (final item in failed)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              '${item.label} - ${nf.format(item.liters)} L',
                            ),
                            subtitle: Text(
                              '${DateFormat('dd MMM HH:mm').format(item.createdAt)} - ${item.error ?? 'Ditolak server'}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => ref
                                  .read(fuelIssueProvider.notifier)
                                  .removeFailed(item.uuid),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Gap(12),
                ],
                if (currentBudget == null) ...[
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: AppColors.primary.withValues(alpha: .9),
                    ),
                    child: Text(
                      'List Budget Fuel Bulan ini Belum dibuat, Anda tidak dapat Melakukan Distribusi',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  Gap(12),
                ],
                Form(
                  key: _formKey,
                  child: Column(
                    spacing: 16,
                    children: [
                      Row(
                        spacing: 12,
                        children: [
                          TypeButton(
                            text: "Unit",
                            isSelected: _selectedTypes == 'asset'
                                ? true
                                : false,
                            onTap: () {
                              setState(() => _selectedTypes = 'asset');
                              _formData['recipient_type'] = 'asset';
                            },
                          ),
                          TypeButton(
                            text: "Sub Cont",
                            isSelected: _selectedTypes == 'subcont'
                                ? true
                                : false,
                            onTap: () {
                              setState(() => _selectedTypes = 'subcont');
                              _formData['recipient_type'] = 'subcont';
                            },
                          ),
                          TypeButton(
                            text: "Lainnya",
                            isSelected: _selectedTypes == 'others'
                                ? true
                                : false,
                            onTap: () {
                              setState(() => _selectedTypes = 'others');
                              _formData['recipient_type'] = 'others';
                            },
                          ),
                        ],
                      ),

                      if (_selectedTypes == 'asset') ...[
                        GestureDetector(
                          onTap: () {
                            showModalBottomSheet<Map<String, dynamic>>(
                              context: context,
                              isScrollControlled: true,
                              builder: (BuildContext modalContext) {
                                String localSearchQuery = "";
                                return StatefulBuilder(
                                  builder: (context, setModalState) {
                                    return Consumer(
                                      builder: (context, ref, child) {
                                        final listBudget = ref.watch(
                                          GetUnitListBudgetProvider(
                                            session_id: session.id.toString(),
                                          ),
                                        );
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            bottom: MediaQuery.of(
                                              context,
                                            ).viewInsets.bottom,
                                          ),
                                          child: Container(
                                            width: double.infinity,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 16,
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              spacing: 16,
                                              children: <Widget>[
                                                Container(
                                                  width: 100,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    color: AppColors
                                                        .secondaryLight,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                  ),
                                                ),
                                                InputText(
                                                  labelText: 'Cari Asset ',
                                                  keyboardType:
                                                      TextInputType.text,
                                                  controller: _searchController,
                                                  autofocus: true,
                                                  onChanged: (value) {
                                                    setModalState(() {
                                                      localSearchQuery =
                                                          value ?? "";
                                                    });
                                                  },
                                                ),
                                                Container(
                                                  height: 200,
                                                  child: localSearchQuery == ""
                                                      ? Center(
                                                          child: Text(
                                                            'Ketik untuk mencari Unit',
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        )
                                                      : listBudget.when(
                                                          data: (allDatas) {
                                                            final query =
                                                                localSearchQuery
                                                                    .toLowerCase();
                                                            final datas =
                                                                allDatas.where((
                                                                  e,
                                                                ) {
                                                                  return e
                                                                      .codeUnit
                                                                      .toLowerCase()
                                                                      .contains(
                                                                        query,
                                                                      );
                                                                }).toList();
                                                            if (datas.isEmpty) {
                                                              return Center(
                                                                child: Text(
                                                                  'Tidak ada hasil',
                                                                  style: TextStyle(
                                                                    color: Colors
                                                                        .grey,
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                            return ListView.builder(
                                                              itemCount:
                                                                  datas.length,
                                                              itemBuilder: (context, index) {
                                                                final data =
                                                                    datas[index];
                                                                return ListTile(
                                                                  title: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [
                                                                      Text(
                                                                        '${data.codeUnit} (${data.brand?.name})',
                                                                        style: TextStyle(
                                                                          fontSize:
                                                                              16,
                                                                        ),
                                                                      ),
                                                                      if (data.is_budget ==
                                                                          true)
                                                                        Container(
                                                                          decoration: BoxDecoration(
                                                                            color:
                                                                                AppColors.primary,
                                                                            borderRadius: BorderRadius.circular(
                                                                              6,
                                                                            ),
                                                                          ),
                                                                          padding: EdgeInsets.symmetric(
                                                                            vertical:
                                                                                4,
                                                                            horizontal:
                                                                                8,
                                                                          ),
                                                                          child: Text(
                                                                            'Budget',
                                                                            style: TextStyle(
                                                                              color: AppColors.white,
                                                                              fontSize: 12,
                                                                              fontWeight: FontWeight.w700,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                    ],
                                                                  ),
                                                                  subtitle: Text(
                                                                    '${data.assetType.name} - ${data.model?.name}',
                                                                  ),
                                                                  onTap: () {
                                                                    Navigator.pop(context, {
                                                                      'id': data
                                                                          .id,
                                                                      'name': data
                                                                          .codeUnit,
                                                                      'is_budget':
                                                                          data.is_budget,
                                                                    });
                                                                  },
                                                                );
                                                              },
                                                            );
                                                          },
                                                          loading: () => Center(
                                                            child: Text(
                                                              'Mencari...',
                                                            ),
                                                          ),
                                                          error:
                                                              (
                                                                error,
                                                                stack,
                                                              ) => Center(
                                                                child: Text(
                                                                  'Tidak ada hasil',
                                                                  style: TextStyle(
                                                                    color: Colors
                                                                        .grey,
                                                                  ),
                                                                ),
                                                              ),
                                                        ),
                                                ),
                                                Gap(24),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ).then((value) {
                              if (value != null) {
                                debugPrint('$value');
                                setState(() {
                                  _formData['asset_id'] = value['id'];
                                  _assetController.text = value['name'];
                                  is_budget = value['is_budget'] ?? false;
                                });
                              }
                              _searchController.clear();
                            });
                          },
                          child: InputText(
                            labelText: 'Asset yang diisi',
                            readOnly: true,
                            disable: true,
                            controller: _assetController,
                            keyboardType: TextInputType.text,
                            validator: FormBuilderValidators.required(
                              errorText: 'Pilih Asset',
                            ),
                          ),
                        ),
                        if (is_budget == false)
                          InputText(
                            key: const ValueKey('out_of_budget_note'),
                            labelText: 'Catatan Pengisian diluar Budget',
                            keyboardType: TextInputType.multiline,
                            minLines: 3,
                            maxLines: 3,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                errorText: 'harus diisi',
                              ),
                            ]),
                            onSaved: (value) {
                              _formData['out_of_budget_note'] = value;
                            },
                          ),
                      ],

                      if (_selectedTypes == 'subcont') ...[
                        DropdownWidget<SubContModel>(
                          labelText: 'Pilih Subcont',
                          value: _selectedSubcont,
                          items: subcontCompanies ?? const <SubContModel>[],
                          itemLabel: (d) {
                            return '${d.name} (${d.code})';
                          },
                          validator: FormBuilderValidators.required(
                            errorText: 'Pilih salah satu',
                          ),
                          onChanged: (value) {
                            setState(() {
                              _selectedSubcont = value;
                              selectedSubcont = value?.id ?? 0;
                              _selectedSubcontUnit = null;
                            });
                            _formData.remove('subcont_unit_id');
                          },
                        ),

                        DropdownWidget<SubContUnitModel>(
                          labelText: 'Pilih Subcont Unit',
                          value: _selectedSubcontUnit,
                          items: subcontUnit,
                          itemLabel: (d) {
                            return '${d.hull_number} (${d.model})';
                          },
                          validator: FormBuilderValidators.required(
                            errorText: 'Pilih salah satu',
                          ),
                          onChanged: (value) {
                            setState(() {
                              _selectedSubcontUnit = value;
                            });
                            _formData['subcont_unit_id'] = value?.id;
                          },
                        ),
                      ],

                      if (_selectedTypes == 'others') ...[
                        InputText(
                          key: const ValueKey('recipient_note'),
                          labelText: 'Catatan Pengisian Lainnya',
                          keyboardType: TextInputType.multiline,
                          minLines: 3,
                          maxLines: 3,
                          validator: FormBuilderValidators.compose([
                            FormBuilderValidators.required(
                              errorText: 'harus diisi',
                            ),
                          ]),
                          onSaved: (value) {
                            _formData['recipient_note'] = value;
                          },
                        ),
                      ],

                      InputText(
                        key: const ValueKey('liters'),
                        labelText: 'Total Liter',
                        keyboardType: TextInputType.number,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                            errorText: 'harus diisi',
                          ),
                        ]),
                        onSaved: (value) {
                          _formData['liters'] = value;
                        },
                      ),

                      InputText(
                        key: const ValueKey('hour_meter'),
                        labelText: 'Hour Meter / KM',
                        keyboardType: TextInputType.number,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                            errorText: 'harus diisi',
                          ),
                        ]),
                        onSaved: (value) {
                          _formData['hour_meter'] = value;
                        },
                      ),

                      GestureDetector(
                        onTap: () {
                          Picker.DatePicker.showDateTimePicker(
                            context,
                            showTitleActions: true,
                            maxTime: DateTime.now(),
                            onConfirm: (date) {
                              _startSession = date;
                              _dateTimeController.text = DateFormat(
                                'dd MMM yy HH:mm',
                              ).format(date);
                            },
                            currentTime: _startSession != null
                                ? _startSession
                                : DateTime.now(),
                            locale: Picker.LocaleType.id,
                          );
                        },

                        child: InputText(
                          labelText: 'Waktu Pengisian',
                          readOnly: true,
                          disable: true,
                          controller: _dateTimeController,
                          keyboardType: TextInputType.text,
                          validator: FormBuilderValidators.required(
                            errorText: 'Harus diisi',
                          ),
                          onSaved: (v) {
                            if (_startSession != null) {
                              _formData['transacted_at'] = _startSession!
                                  .toIso8601String();
                            }
                          },
                        ),
                      ),

                      InputText(
                        key: const ValueKey('notes'),
                        labelText: 'Catatan (optional)',
                        keyboardType: TextInputType.multiline,
                        minLines: 3,
                        maxLines: 3,
                        // validator: FormBuilderValidators.compose([
                        //   FormBuilderValidators.required(
                        //     errorText: 'harus diisi',
                        //   ),
                        // ]),
                        onSaved: (value) {
                          _formData['notes'] = value;
                        },
                      ),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            _submit();
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 24,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            spacing: 8,
                            children: [
                              Icon(
                                Icons.add_circle_outline_rounded,
                                size: 20,
                                color: AppColors.white,
                              ),
                              const Text(
                                'Simpan Data',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Add more widgets to display session details
        ],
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
        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: .25)
              : Colors.white,
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
