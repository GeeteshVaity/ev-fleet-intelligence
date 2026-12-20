import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class VehicleSetupScreen extends StatefulWidget {
  const VehicleSetupScreen({
    super.key,
    required this.onContinue,
    required this.onLogout,
    this.initialName = '',
    this.initialPhone = '',
    this.isLoading = false,
  });

  final Future<void> Function({
    required String fullName,
    required String phone,
    required String vehicleType,
    required String brand,
    required String model,
    required String registrationNumber,
    double? batteryCapacityKwh,
    required String connectorType,
  }) onContinue;

  final VoidCallback onLogout;
  final String initialName;
  final String initialPhone;
  final bool isLoading;

  @override
  State<VehicleSetupScreen> createState() => _VehicleSetupScreenState();
}

class _VehicleSetupScreenState extends State<VehicleSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _registrationController = TextEditingController();
  final _batteryController = TextEditingController();

  String _vehicleType = 'CAR';
  String _connectorType = 'Type 2';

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
    _nameController = TextEditingController(text: widget.initialName);
    _phoneController = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _registrationController.dispose();
    _batteryController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate()) return;

    final batteryText = _batteryController.text.trim();

    await widget.onContinue(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      vehicleType: _vehicleType,
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      registrationNumber: _registrationController.text.trim(),
      batteryCapacityKwh:
          batteryText.isEmpty ? null : double.tryParse(batteryText),
      connectorType: _connectorType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: widget.onLogout,
            child: const Text('Log Out'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.ev_station_rounded,
                            color: AppColors.black,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EV Fleet Intelligence',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Vehicle Owner Setup',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'Set Up Your Profile',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add your details and your first vehicle to start '
                      'booking charging slots.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Driver Details',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Full Name',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                hintText: 'Enter your full name',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your full name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            Text('Phone', style: theme.textTheme.labelLarge),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                hintText: '+91 98765 43210',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Your Vehicle',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Vehicle Type',
                              style: theme.textTheme.labelLarge,
                            ),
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
                                prefixIcon:
                                    Icon(Icons.directions_car_outlined),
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
                              keyboardType:
                                  const TextInputType.numberWithOptions(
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
                                if (value != null) {
                                  setState(() {
                                    _connectorType = value;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: widget.isLoading ? null : _handleContinue,
                      child: widget.isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Complete Setup'),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
