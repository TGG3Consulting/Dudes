import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/back_navigation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/locale/l10n_extension.dart';
import '../../../../theme/app_metrics.dart';
import '../../../../widgets/dudes_app_bar.dart';
import '../../../locations/domain/location_provider.dart';

class LocationFormScreen extends ConsumerStatefulWidget {
  const LocationFormScreen({super.key, this.locationId});

  final String? locationId;

  @override
  ConsumerState<LocationFormScreen> createState() => _LocationFormScreenState();
}

class _LocationFormScreenState extends ConsumerState<LocationFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _branch = TextEditingController();
  final _storage = TextEditingController();
  final _photo = TextEditingController();
  final _hours = {
    for (final key in ['mon_fri', 'sat', 'sun']) key: TextEditingController(),
  };
  bool _active = true;
  bool _saving = false;
  LocationModel? _original;

  @override
  void initState() {
    super.initState();
    final id = widget.locationId;
    if (id == null) return;
    ref.listenManual(adminLocationProvider(id), (_, next) {
      final location = next.valueOrNull;
      if (location == null || _original != null) return;
      _original = location;
      _name.text = location.name;
      _address.text = location.address;
      _city.text = location.city;
      _phone.text = location.phone ?? '';
      _branch.text = location.altegioBranchId?.toString() ?? '';
      _storage.text = location.altegioStorageId?.toString() ?? '';
      _photo.text = location.photoUrl ?? '';
      _active = location.isActive;
      for (final entry in _hours.entries) {
        entry.value.text = location.workingHours?[entry.key]?.toString() ?? '';
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _address,
      _city,
      _phone,
      _branch,
      _storage,
      _photo,
      ..._hours.values,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _finish() {
    ref.invalidate(adminLocationsProvider);
    ref.invalidate(locationsProvider);
    final id = widget.locationId;
    if (id != null) ref.invalidate(adminLocationProvider(id));
    if (mounted) context.popOrGo('/admin/locations');
  }

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    final hours = <String, dynamic>{...?_original?.workingHours};
    for (final entry in _hours.entries) {
      final value = entry.value.text.trim().replaceAll('–', '-');
      if (value.isEmpty) {
        hours.remove(entry.key);
      } else {
        hours[entry.key] = value;
      }
    }
    final values = {
      'name': _name.text.trim(),
      'address': _address.text.trim(),
      'city': _city.text.trim(),
      'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      'altegio_branch_id': int.tryParse(_branch.text.trim()),
      'altegio_storage_id': int.tryParse(_storage.text.trim()),
      'photo_url': _photo.text.trim().isEmpty ? null : _photo.text.trim(),
      'working_hours': hours,
      'is_active': _active,
    };
    await _mutate(() async {
      final locations = Supabase.instance.client.from('locations');
      final id = widget.locationId;
      if (id == null) {
        await locations.insert(values).select('id').single();
      } else {
        await locations.update(values).eq('id', id).select('id').single();
      }
    });
  }

  Future<void> _delete() async {
    final id = widget.locationId;
    if (id == null || _saving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(context.l10n.deleteLocationDialogTitle),
        content: Text(context.l10n.locationDeleteConfirmContent(_name.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(context.l10n.cancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(context.l10n.deleteButton),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _mutate(() async {
      await Supabase.instance.client
          .from('locations')
          .delete()
          .eq('id', id)
          .select('id')
          .single();
    });
  }

  Future<void> _mutate(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
      if (mounted) _finish();
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.code == '23503'
                  ? context.l10n.locationHasBookings
                  : context.l10n.requestFailed,
            ),
          ),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.requestFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.locationId;
    final location = id == null ? null : ref.watch(adminLocationProvider(id));
    return Scaffold(
      appBar: DudesAppBar(
        leading: const DudesBackButton(fallbackLocation: '/admin/locations'),
        titleText: context.l10n.locationFormTitle,
      ),
      body: location?.isLoading == true && _original == null
          ? const Center(child: CircularProgressIndicator())
          : id != null && _original == null
              ? Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(adminLocationProvider(id)),
                    child: Text(context.l10n.locationPickerRetryButton),
                  ),
                )
              : _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    final l10n = context.l10n;
    String? requiredField(String? value) =>
        value == null || value.trim().isEmpty ? l10n.fieldRequired : null;
    Widget field(
      String label,
      TextEditingController controller, {
      String? Function(String?)? validate,
      TextInputType? keyboard,
    }) =>
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.space3),
          child: TextFormField(
            controller: controller,
            enabled: !_saving,
            keyboardType: keyboard,
            decoration: InputDecoration(labelText: label),
            validator: validate,
          ),
        );

    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(AppSpace.space5),
        children: [
          field(l10n.locationFieldName, _name, validate: requiredField),
          field(l10n.locationFieldAddress, _address, validate: requiredField),
          field(l10n.locationCityLabel, _city, validate: requiredField),
          field(l10n.locationFieldPhone, _phone, keyboard: TextInputType.phone),
          field(
            'Altegio ID',
            _branch,
            keyboard: TextInputType.number,
            validate: (text) {
              if (!_active && (text?.trim().isEmpty ?? true)) return null;
              return (int.tryParse(text?.trim() ?? '') ?? 0) > 0
                  ? null
                  : l10n.altegioIdNotSet;
            },
          ),
          field(
            l10n.saleStorageLabel,
            _storage,
            keyboard: TextInputType.number,
            validate: (text) {
              if (text?.trim().isEmpty ?? true) return null;
              return (int.tryParse(text!.trim()) ?? 0) > 0
                  ? null
                  : l10n.fieldRequired;
            },
          ),
          field(
            l10n.locationPhotoLabel,
            _photo,
            keyboard: TextInputType.url,
            validate: (text) {
              if (text == null || text.trim().isEmpty) return null;
              final url = Uri.tryParse(text.trim());
              return url?.scheme == 'https' && url!.host.isNotEmpty
                  ? null
                  : l10n.invalidHttpsUrl;
            },
          ),
          Text(l10n.workingHoursLabel),
          const SizedBox(height: AppSpace.space2),
          for (final (key, label) in [
            ('mon_fri', l10n.locationWeekdays),
            ('sat', l10n.locationSaturday),
            ('sun', l10n.locationSunday),
          ])
            field(
              label,
              _hours[key]!,
              validate: (text) {
                if (text == null || text.trim().isEmpty) return null;
                final valid = RegExp(
                  r'^(?:[01]\d|2[0-3]):[0-5]\d\s*[-–]\s*(?:[01]\d|2[0-3]):[0-5]\d$',
                );
                return valid.hasMatch(text.trim())
                    ? null
                    : l10n.invalidWorkingHours;
              },
            ),
          SwitchListTile(
            title: Text(l10n.locationActiveToggle),
            value: _active,
            onChanged:
                _saving ? null : (value) => setState(() => _active = value),
          ),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.saveLocationButton),
          ),
          if (widget.locationId != null)
            TextButton(
              onPressed: _saving ? null : _delete,
              child: Text(l10n.deleteLocationButton),
            ),
        ],
      ),
    );
  }
}
