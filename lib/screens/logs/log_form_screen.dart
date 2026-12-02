import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../models/energy_log.dart';
import '../../services/energy_service.dart';
import '../../services/error_message.dart';
import '../../widgets/kwh_text.dart';
import '../../widgets/snackbar.dart';
import '../auth/auth_layout.dart' show ButtonLabel;

/// Form tambah (Create) dan ubah (Update) catatan.
/// Jika [initial] diisi, form berada dalam mode ubah.
class LogFormScreen extends StatefulWidget {
  final EnergyLog? initial;
  const LogFormScreen({super.key, this.initial});

  @override
  State<LogFormScreen> createState() => _LogFormScreenState();
}

class _LogFormScreenState extends State<LogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _power;
  late final TextEditingController _duration;
  late final TextEditingController _note;
  final _dateText = TextEditingController();
  String? _category;
  late DateTime _date;
  bool _saving = false;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final l = widget.initial;
    _name = TextEditingController(text: l?.deviceName);
    _power = TextEditingController(
      text: l == null ? '' : Fmt.number(l.powerWatt).replaceAll('.', ''),
    );
    _duration = TextEditingController(
      text: l == null ? '' : Fmt.number(l.durationHours),
    );
    _note = TextEditingController(text: l?.note);
    _category = l?.category;
    final now = DateTime.now();
    _date = l?.recordedAt ?? DateTime(now.year, now.month, now.day);
    _dateText.text = Fmt.dateLong(_date);
    // Preview kWh diperbarui setiap angka berubah.
    _power.addListener(_refreshPreview);
    _duration.addListener(_refreshPreview);
  }

  void _refreshPreview() => setState(() {});

  @override
  void dispose() {
    for (final c in [_name, _power, _duration, _note, _dateText]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Tanggal pencatatan',
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dateText.text = Fmt.dateLong(picked);
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final data = EnergyLog.toWriteJson(
      deviceName: _name.text,
      category: _category!,
      powerWatt: Validators.parseNumber(_power.text)!,
      durationHours: Validators.parseNumber(_duration.text)!,
      recordedAt: _date,
      note: _note.text,
    );
    try {
      final service = EnergyService();
      if (_isEdit) {
        await service.updateLog(widget.initial!.id, data);
      } else {
        await service.addLog(data);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorMessage(e), error: true);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final power = Validators.parseNumber(_power.text);
    final hours = Validators.parseNumber(_duration.text);
    final numberKeyboard = const TextInputType.numberWithOptions(decimal: true);
    final numberFilter = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
    ];

    return Scaffold(
      appBar: AppBar(
        // Ada tombol kembali, jadi judul tidak perlu jarak tambahan.
        titleSpacing: 0,
        title: Text(_isEdit ? 'Ubah catatan' : 'Catatan baru'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              Gap.page,
              Gap.sm,
              Gap.page,
              Gap.xl,
            ),
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                inputFormatters: [LengthLimitingTextInputFormatter(60)],
                decoration: const InputDecoration(
                  labelText: 'Nama perangkat',
                  hintText: 'Contoh: AC kamar',
                ),
                validator: (v) => Validators.required(v, 'Nama perangkat'),
              ),
              const SizedBox(height: Gap.md),
              DropdownButtonFormField<String>(
                initialValue: _category,
                style: Theme.of(context).textTheme.bodyLarge,
                borderRadius: BorderRadius.circular(12),
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final c in energyCategories)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _category = v),
                validator: (v) => v == null ? 'Pilih kategori' : null,
              ),
              const SizedBox(height: Gap.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _power,
                      keyboardType: numberKeyboard,
                      inputFormatters: numberFilter,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Daya',
                        suffixText: 'W',
                      ),
                      validator: Validators.power,
                    ),
                  ),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: TextFormField(
                      controller: _duration,
                      keyboardType: numberKeyboard,
                      inputFormatters: numberFilter,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Durasi',
                        suffixText: 'jam',
                      ),
                      validator: Validators.duration,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.md),
              TextFormField(
                controller: _dateText,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Tanggal pencatatan',
                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 20),
                ),
              ),
              const SizedBox(height: Gap.md),
              TextFormField(
                controller: _note,
                maxLines: 3,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  hintText: 'Contoh: suhu 24°C, mode eco',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: Gap.xl),
              _KwhPreview(power: power, hours: hours),
              const SizedBox(height: Gap.xl),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: ButtonLabel(
                  _isEdit ? 'Simpan perubahan' : 'Simpan',
                  loading: _saving,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Perkiraan konsumsi yang dihitung langsung saat pengguna mengetik.
class _KwhPreview extends StatelessWidget {
  final double? power;
  final double? hours;
  const _KwhPreview({required this.power, required this.hours});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ready = power != null && hours != null && power! > 0 && hours! > 0;
    return Container(
      padding: const EdgeInsets.all(Gap.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Konsumsi energi', style: text.bodyMedium),
                const SizedBox(height: Gap.xs),
                Text(
                  ready
                      ? '${Fmt.number(power!)} W × ${Fmt.number(hours!)} jam ÷ 1000'
                      : 'Daya × durasi ÷ 1000',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          KwhText(ready ? EnergyLog.calculateKwh(power!, hours!) : 0, size: 22),
        ],
      ),
    );
  }
}
