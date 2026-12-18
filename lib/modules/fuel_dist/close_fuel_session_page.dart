import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/constants/app_colors.dart';
import 'package:flutter_eapps/core/models/fuel_dist_model.dart';
import 'package:flutter_eapps/modules/fuel_dist/fuel_dist_provider.dart';
import 'package:flutter_eapps/widget/alert-widget.dart';
import 'package:flutter_eapps/widget/appbar-widget.dart';
import 'package:flutter_eapps/widget/card-widget.dart';
import 'package:flutter_eapps/widget/image-pick-dialog.dart';
import 'package:flutter_eapps/widget/loading-widget.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:flutter_eapps/widget/text-input.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as Picker;

class CloseFuelSessionPage extends ConsumerStatefulWidget {
  final FuelSessionModel session;

  const CloseFuelSessionPage({super.key, required this.session});

  @override
  ConsumerState<CloseFuelSessionPage> createState() =>
      _CloseFuelSessionPageState();
}

class _CloseFuelSessionPageState extends ConsumerState<CloseFuelSessionPage> {
  final _formKey = GlobalKey<FormState>();
  final _formData = <String, dynamic>{};
  final _closingMeterController = TextEditingController();
  final _closingGapNoteController = TextEditingController();
  final _dateTimeController = TextEditingController();
  DateTime? _endSession;
  File? selectedImage;

  @override
  void dispose() {
    _closingMeterController.dispose();
    _closingGapNoteController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _endSession = DateTime.now();
    _dateTimeController.text = DateFormat(
      'dd MMM yy HH:mm',
    ).format(_endSession!);
  }

  Future<void> chooseImage(String type) async {
    final picker = ImagePicker();
    XFile? image;
    if (type == 'camera') {
      image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 50, // compress 50%
        maxWidth: 1024,
        maxHeight: 1024,
      );
    } else {
      image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50, // compress 50%
        maxWidth: 1024,
        maxHeight: 1024,
      );
    }

    if (image != null) {
      setState(() {
        selectedImage = File(image!.path);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    LoadingWidget.show(context, message: 'Menutup sesi...');
    _formData['id'] = widget.session.id;

    final (success, error) = await ref
        .read(closeFuelSessionProvider.notifier)
        .submit(_formData);
    if (!mounted) return;
    LoadingWidget.hide(context);
    if (!success) {
      debugPrint('$error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Gagal menutup sesi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    await AlertWidget.show(
      context: context,
      title: 'Berhasil',
      description: 'Sesi berhasil ditutup',
      type: 'success',
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final nf = NumberFormat.decimalPattern('id');

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            const CustAppBar(title: 'Akhiri Sesi Distribusi'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  spacing: 16,
                  children: [
                    CardWidget(
                      header: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${session.fuelTruck.code} - ${session.fuelTruck.name}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Driver: ${session.driver.name}'),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy HH:mm',
                                ).format(session.openedAt),
                              ),
                            ],
                          ),
                        ],
                      ),
                      content: Row(
                        spacing: 12,
                        children: [
                          CardInfo(
                            title: 'Meter Awal',
                            value: nf.format(session.openingMeter),
                          ),
                          CardInfo(
                            title: 'Tercatat',
                            value: nf.format(session.issueSummary.totalLiters),
                          ),
                          CardInfo(
                            title: 'est Meter',
                            value: nf.format(
                              session.openingMeter +
                                  session.issueSummary.totalLiters,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CardWidget(
                      header: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Form Akhiri Sesi',
                            softWrap: true,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      content: Form(
                        key: _formKey,
                        child: Column(
                          spacing: 16,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Picker.DatePicker.showDateTimePicker(
                                  context,
                                  showTitleActions: true,
                                  maxTime: DateTime.now(),
                                  onConfirm: (date) {
                                    _endSession = date;
                                    _dateTimeController.text = DateFormat(
                                      'dd MMM yy HH:mm',
                                    ).format(date);
                                  },
                                  currentTime: _endSession != null
                                      ? _endSession
                                      : DateTime.now(),
                                  locale: Picker.LocaleType.id,
                                );
                              },

                              child: InputText(
                                labelText: 'Waktu Akhiri Sesi',
                                readOnly: true,
                                disable: true,
                                controller: _dateTimeController,
                                keyboardType: TextInputType.text,
                                validator: FormBuilderValidators.required(
                                  errorText: 'Harus diisi',
                                ),
                                onSaved: (v) {
                                  if (_endSession != null) {
                                    _formData['closed_at'] = _endSession!
                                        .toIso8601String();
                                  }
                                },
                              ),
                            ),
                            InputText(
                              controller: _closingMeterController,
                              labelText: 'Meter Akhir Sesi',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (value) {
                                final meter = double.tryParse(value ?? '');
                                return meter == null ||
                                        meter < 0 ||
                                        meter > 999999999999
                                    ? 'Meter Harus lebih besar dari 0'
                                    : null;
                              },
                              onSaved: (value) {
                                _formData['closing_meter'] = value;
                              },
                            ),
                            InputText(
                              controller: _closingGapNoteController,
                              labelText: 'Catatan Gap (opsional)',
                              maxLines: 3,
                              maxLength: 1000,
                              validator: (value) {
                                final meter = num.tryParse(
                                  _closingMeterController.text,
                                );
                                final est =
                                    (session.openingMeter +
                                    session.issueSummary.totalLiters);

                                if (meter == null) return null;
                                final gap = (meter - est).abs();
                                if (gap > 3)
                                  return 'Harus Diisi jika Selisih lebih dari 3L';
                                return null;
                              },
                              onSaved: (value) {
                                _formData['closing_gap_note'] = value;
                              },
                            ),
                            FormField<File>(
                              validator: (value) {
                                if (selectedImage == null) {
                                  return 'Foto harus diisi';
                                }
                                return null;
                              },
                              onSaved: (value) {
                                _formData['photo'] = selectedImage;
                              },
                              builder: (state) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      constraints: BoxConstraints(
                                        minHeight: 200,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: state.hasError
                                              ? Colors.red
                                              : AppColors.secondaryLight,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: selectedImage != null
                                            ? Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          8.0,
                                                        ),
                                                    child: AspectRatio(
                                                      aspectRatio: 3 / 2,
                                                      child: Image.file(
                                                        selectedImage!,
                                                        height: 150,
                                                        fit: BoxFit.contain,
                                                      ),
                                                    ),
                                                  ),
                                                  Gap(12),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      ElevatedButton(
                                                        style: ButtonStyle(
                                                          padding:
                                                              WidgetStatePropertyAll(
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      16,
                                                                  vertical: 8,
                                                                ),
                                                              ),
                                                        ),
                                                        onPressed: () {
                                                          ImagePickDialog(
                                                            onCamera: () =>
                                                                chooseImage(
                                                                  'camera',
                                                                ),
                                                            onGallery: () =>
                                                                chooseImage(
                                                                  'gallery',
                                                                ),
                                                          ).show(context);
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .camera_alt_rounded,
                                                              color: AppColors
                                                                  .secondaryLight,
                                                            ),
                                                            Gap(8),
                                                            Text(
                                                              'Ubah Foto',
                                                              style: TextStyle(
                                                                color: AppColors
                                                                    .secondaryLight,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              )
                                            : Column(
                                                children: [
                                                  IconButton(
                                                    onPressed: () {
                                                      ImagePickDialog(
                                                        onCamera: () =>
                                                            chooseImage(
                                                              'camera',
                                                            ),
                                                        onGallery: () =>
                                                            chooseImage(
                                                              'gallery',
                                                            ),
                                                      ).show(context);
                                                    },
                                                    icon: Icon(
                                                      Icons.camera_alt_rounded,
                                                      color: AppColors
                                                          .secondaryLight,
                                                      size: 40,
                                                    ),
                                                  ),
                                                  Text('Foto Temuan'),
                                                ],
                                              ),
                                      ),
                                    ),
                                    if (state.hasError)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 12,
                                          top: 8,
                                        ),
                                        child: Text(
                                          state.errorText!,
                                          style: TextStyle(
                                            color: Colors.red.shade700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      footer: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submit,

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
                                Icons.lock_clock_outlined,
                                size: 20,
                                color: AppColors.white,
                              ),
                              const Text(
                                'Akhiri Sesi Distribusi',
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
                    ),
                    Gap(16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardInfo extends StatelessWidget {
  final String value;
  final String title;

  const CardInfo({super.key, required this.value, required this.title});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.tertiary,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
            Text(
              '$value L',
              style: TextStyle(
                color: AppColors.black,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
