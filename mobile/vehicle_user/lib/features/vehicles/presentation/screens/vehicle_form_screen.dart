import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_error.dart';
import '../../data/models/vehicle_model.dart';
import '../providers/vehicle_providers.dart';

class VehicleFormScreen extends ConsumerStatefulWidget {
  const VehicleFormScreen({super.key, this.vehicle});

  final VehicleModel? vehicle;

  @override
  ConsumerState<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends ConsumerState<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _registrationController;
  late final TextEditingController _batteryController;

  late String _vehicleType;
  String? _connectorType;
  bool _saving = false;

  static const _vehicleTypes = ['CAR', 'BIKE', 'SCOOTER', 'VAN', 'BUS', 'TRUCK'];
  static const _connectors = [
    'Type 2',
    'CCS2',
    'CHAdeMO',
    'GB/T',
    'Type 1',
    'Wall',
  ];

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _vehicleType = _vehicleTypes.contains(vehicle?.vehicleType)
        ? vehicle!.vehicleType
        : _vehicleTypes.first;
    _connectorType = _connectors.contains(vehicle?.connectorType)
        ? vehicle!.connectorType
        : null;
    _brandController = TextEditingController(text: vehicle?.brand ?? '');
    _modelController = TextEditingController(text: vehicle?.model ?? '');
    _registrationController =
        TextEditingController(text: vehicle?.registrationNumber ?? '');
    _batteryController = TextEditingController(
      text: vehicle?.batteryCapacityKwh?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _registrationController.dispose();
    _batteryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
    });

    try {
      final batteryText = _batteryController.text.trim();
      final body = vehicleBody(
        vehicleType: _vehicleType,
        brand: _brandController.text,
        model: _modelController.text.trim(),
        registrationNumber: _registrationController.text,
        batteryCapacityKwh:
            batteryText.isEmpty ? null : double.tryParse(batteryText),
        connectorType: _connectorType,
      );

      final api = ref.read(vehicleApiProvider);
      final existing = widget.vehicle;

      if (existing == null) {
        await api.createVehicle(body);
      } else {
        await api.updateVehicle(existing.id, body);
      }

      ref.invalidate(myVehiclesProvider);

      if (!mounted) return;
      context.pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.vehicle != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Vehicle' : 'Add Vehicle'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Vehicle Type', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _vehicleType,
                          items: _vehicleTypes
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _vehicleType = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        Text('Brand', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _brandController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'Tata',
                            prefixIcon: Icon(Icons.factory_outlined),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text('Model', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _modelController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'Nexon EV',
                            prefixIcon: Icon(Icons.directions_car_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter the model';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Registration Number',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _registrationController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'MH12AB1234',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Battery Capacity (kWh)',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _batteryController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            hintText: '40.5',
                            prefixIcon: Icon(Icons.battery_charging_full),
                          ),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return null;
                            final parsed = double.tryParse(text);
                            if (parsed == null || parsed <= 0) {
                              return 'Enter a valid battery capacity';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Connector Type',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _connectorType,
                          items: _connectors
                              .map(
                                (connector) => DropdownMenuItem(
                                  value: connector,
                                  child: Text(connector),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _connectorType = value;
                            });
                          },
                          decoration: const InputDecoration(
                            hintText: 'Select connector',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a connector type';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEdit ? 'Save Changes' : 'Add Vehicle'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
