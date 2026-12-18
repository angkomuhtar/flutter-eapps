import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_eapps/core/constants/app_colors.dart';
import 'package:flutter_eapps/core/models/fuel_dist_model.dart';
import 'package:flutter_eapps/widget/alert-widget.dart';
import 'package:flutter_eapps/widget/text-input.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_eapps/widget/dropdown-widget.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:flutter_eapps/modules/fuel_dist/fuel_dist_provider.dart';
import 'package:flutter_eapps/widget/image-pick-dialog.dart';
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as Picker;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_eapps/widget/loading-widget.dart';

class AddFuelSessionWidget extends ConsumerStatefulWidget {
  const AddFuelSessionWidget({super.key});

  @override
  ConsumerState<AddFuelSessionWidget> createState() =>
      _AddFuelSessionWidgetState();
}

class Options {
  final String value;
  final String label;
  const Options({required this.value, required this.label});
}

const _shiftOptions = [
  Options(value: 'pagi', label: 'Shift Pagi'),
  Options(value: 'malam', label: 'Shift Malam'),
];

class _AddFuelSessionWidgetState extends ConsumerState<AddFuelSessionWidget> {
  final _formKey = GlobalKey<FormState>();
  final _formData = <String, dynamic>{};
  final _searchController = TextEditingController();
  final _picController = TextEditingController();
  final _dateTimeController = TextEditingController();
  final _totalizerSistem = TextEditingController();
  final _totalizerAwal = TextEditingController();

  Options? _selectedShift;
  DateTime? _startSession;
  File? _selectedImage;
  FuelTruckModel? _selectedTruck;

  int getDurationInMinutes(DateTime start, DateTime end) {
    return end.difference(start).inMinutes;
  }

  String formatDurationHumanReadable(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '$hours jam $minutes menit';
    }
    return '$minutes menit';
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
        _selectedImage = File(image!.path);
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _startSession = DateTime.now();
    _dateTimeController.text = DateFormat(
      'dd-MMM-yy HH:mm',
    ).format(_startSession!);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    LoadingWidget.show(context, message: 'Menyimpan laporan bahaya...');

    final (success, errorMessage) = await ref
        .read(createSessionProvider.notifier)
        .store(_formData);

    if (!mounted) return;

    LoadingWidget.hide(context);

    if (success) {
      _formKey.currentState!.reset();
      setState(() {
        _selectedShift = null;
        _selectedImage = null;
        _selectedTruck = null;
        _startSession = null;
        _dateTimeController.clear();
        _formData.clear();
      });

      await AlertWidget.show(
        context: context,
        title: 'Berhasil',
        description: 'Berhasil Membuat SesiBaru',
        type: 'success',
      ).then((_) {
        ref.invalidate(getCurrentFuelSessionProvider);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage ?? 'Gagal menyimpan laporan bahaya'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final listTruck = ref.watch(getFuelTruckProvider).valueOrNull;
    final activeSession = ref.watch(getCurrentFuelSessionProvider).value;

    debugPrint('$activeSession');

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
                  color: AppColors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: const [
                    Icon(
                      Icons.info_outline,
                      size: 24,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Sesi Belum Dimulai',
                      softWrap: true,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                Gap(8),
                Text(
                  'Anda belum memiliki sesi distribusi BBM yang aktif. Mulai sesi terlebih dahulu untuk membuka form pengisian BBM ke unit.',
                  softWrap: true,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.secondaryLight,
                  ),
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
                  color: AppColors.black.withOpacity(0.1),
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
                        'Mulai Sesi Distribusi',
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
                Form(
                  key: _formKey,
                  child: Column(
                    spacing: 16,
                    children: [
                      DropdownWidget<FuelTruckModel>(
                        labelText: 'Pilih Fuel Truck',
                        value: _selectedTruck,
                        items: listTruck ?? const <FuelTruckModel>[],
                        itemLabel: (d) {
                          return '${d.name} (${d.code})';
                        },
                        validator: FormBuilderValidators.required(
                          errorText: 'Pilih salah satu',
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedTruck = value;
                            _totalizerSistem.text =
                                value?.flowmeter?.current_reading.toString() ??
                                '0';
                          });
                          _formData['fuel_tank_id'] = value?.id;
                        },
                      ),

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
                                      final searchPicAsync = ref.watch(
                                        getFuelDriverListProvider(
                                          searchName: localSearchQuery,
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
                                                  color:
                                                      AppColors.secondaryLight,
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                              ),
                                              InputText(
                                                labelText: 'Cari Driver',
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
                                                child: searchPicAsync.when(
                                                  data: (pics) {
                                                    if (pics.isEmpty) {
                                                      return Center(
                                                        child: Text(
                                                          'Tidak ada hasil',
                                                          style: TextStyle(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                    return ListView.builder(
                                                      itemCount: pics.length,
                                                      itemBuilder:
                                                          (context, index) {
                                                            final pic =
                                                                pics[index];
                                                            return ListTile(
                                                              title: Text(
                                                                pic.name,
                                                              ),
                                                              subtitle: Text(
                                                                '${pic.jabatan} - ${pic.divisi}',
                                                              ),
                                                              onTap: () {
                                                                Navigator.pop(
                                                                  context,
                                                                  {
                                                                    'id':
                                                                        pic.id,
                                                                    'name': pic
                                                                        .name,
                                                                  },
                                                                );
                                                              },
                                                            );
                                                          },
                                                    );
                                                  },
                                                  loading: () => Center(
                                                    child: Text('Mencari...'),
                                                  ),
                                                  error: (error, stack) =>
                                                      Center(
                                                        child: Text(
                                                          'Tidak ada hasil',
                                                          style: TextStyle(
                                                            color: Colors.grey,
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
                              setState(() {
                                _formData['driver_hrm_id'] = value['id'];
                                _picController.text = value['name'];
                              });
                            }
                            _searchController.clear();
                          });
                        },
                        child: InputText(
                          labelText: 'Driver Fuel Truck',
                          readOnly: true,
                          disable: true,
                          controller: _picController,
                          keyboardType: TextInputType.text,
                          validator: FormBuilderValidators.required(
                            errorText: 'Driver harus dipilih',
                          ),
                        ),
                      ),

                      DropdownWidget<Options>(
                        labelText: 'Shift Kerja',
                        value: _selectedShift,
                        items: _shiftOptions,
                        itemLabel: (d) => d.label,
                        validator: FormBuilderValidators.required(
                          errorText: 'Pilih salah satu',
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedShift = value;
                          });
                          _formData['shift'] = value?.value;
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
                                'dd-MMM-yy HH:mm',
                              ).format(date);
                            },
                            currentTime: _startSession != null
                                ? _startSession
                                : DateTime.now(),
                            locale: Picker.LocaleType.id,
                          );
                        },

                        child: InputText(
                          labelText: 'Waktu Mulai Sesi',
                          readOnly: true,
                          disable: true,
                          controller: _dateTimeController,
                          keyboardType: TextInputType.text,
                          validator: FormBuilderValidators.required(
                            errorText: 'Harus diisi',
                          ),
                          onSaved: (v) {
                            if (_startSession != null) {
                              _formData['opened_at'] = DateFormat(
                                'yyyy-MM-dd HH:mm:ss',
                              ).format(_startSession!);
                            }
                          },
                        ),
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: InputText(
                              labelText: 'Totalizer Sistem',
                              readOnly: true,
                              disable: true,
                              controller: _totalizerSistem,
                              keyboardType: TextInputType.text,
                            ),
                          ),
                          Gap(16),
                          Expanded(
                            child: InputText(
                              labelText: 'Totalizer Awal',
                              controller: _totalizerAwal,
                              keyboardType: TextInputType.text,
                              validator: FormBuilderValidators.required(
                                errorText: 'Tidak Boleh Kosong',
                              ),
                              onSaved: (value) {
                                _formData['opening_meter'] = value;
                              },
                            ),
                          ),
                        ],
                      ),

                      InputText(
                        key: const ValueKey('opening_gap_note'),
                        labelText: 'Keterangan Perbedaan Totalizer',
                        keyboardType: TextInputType.multiline,
                        minLines: 3,
                        maxLines: 3,
                        validator: FormBuilderValidators.compose([
                          FormBuilderValidators.required(
                            errorText: 'harus diisi',
                          ),
                        ]),
                        onSaved: (value) {
                          _formData['opening_gap_note'] = value;
                        },
                      ),

                      FormField<File>(
                        validator: (value) {
                          if (_selectedImage == null) {
                            return 'Foto harus diisi';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          _formData['photo'] = _selectedImage;
                        },
                        builder: (state) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: double.infinity,
                                constraints: BoxConstraints(minHeight: 200),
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
                                  child: _selectedImage != null
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(
                                                8.0,
                                              ),
                                              child: AspectRatio(
                                                aspectRatio: 3 / 2,
                                                child: Image.file(
                                                  _selectedImage!,
                                                  height: 150,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                            Gap(12),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                ElevatedButton(
                                                  style: ButtonStyle(
                                                    padding: WidgetStatePropertyAll(
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 8,
                                                      ),
                                                    ),
                                                  ),
                                                  onPressed: () {
                                                    ImagePickDialog(
                                                      onCamera: () =>
                                                          chooseImage('camera'),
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
                                                      chooseImage('camera'),
                                                  onGallery: () =>
                                                      chooseImage('gallery'),
                                                ).show(context);
                                              },
                                              icon: Icon(
                                                Icons.camera_alt_rounded,
                                                color: AppColors.secondaryLight,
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

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Handle start session logic here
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
                                Icons.play_circle_fill_rounded,
                                size: 24,
                                color: AppColors.white,
                              ),
                              const Text(
                                'Mulai Sesi',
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
