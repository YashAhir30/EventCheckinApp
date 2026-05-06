import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../providers/event_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Screen for checking in participants via QR code or manual entry.
class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen>
    with SingleTickerProviderStateMixin {
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _showScanner = false;
  bool _isProcessing = false;
  MobileScannerController? _scannerController;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _scannerController?.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _toggleScanner() {
    setState(() {
      _showScanner = !_showScanner;
      if (_showScanner) {
        _scannerController = MobileScannerController(
          detectionSpeed: DetectionSpeed.normal,
          facing: CameraFacing.back,
        );
      } else {
        _scannerController?.dispose();
        _scannerController = null;
      }
    });
  }

  Future<void> _handleQrDetection(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    setState(() => _isProcessing = true);

    // Parse QR data – expected format: "ID:Name" or just "ID"
    final rawValue = barcode.rawValue!;
    String participantId;
    String name;

    if (rawValue.contains(':')) {
      final parts = rawValue.split(':');
      participantId = parts[0].trim();
      name = parts.length > 1 ? parts[1].trim() : 'QR Participant';
    } else {
      participantId = rawValue.trim();
      name = 'QR Participant';
    }

    final result = await context.read<EventProvider>().checkInParticipant(
          participantId: participantId,
          name: name,
        );

    if (mounted) {
      _showResultDialog(result);
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _handleManualCheckIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    final result = await context.read<EventProvider>().checkInParticipant(
          participantId: _idController.text,
          name: _nameController.text,
        );

    if (mounted) {
      _showResultDialog(result);
      if (result.startsWith('SUCCESS')) {
        _idController.clear();
        _nameController.clear();
      }
      setState(() => _isProcessing = false);
    }
  }

  void _showResultDialog(String message) {
    final isSuccess = message.startsWith('SUCCESS');
    final displayMessage =
        isSuccess ? message.replaceFirst('SUCCESS: ', '') : message;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (isSuccess ? AppTheme.successColor : AppTheme.errorColor)
                    .withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                color: isSuccess ? AppTheme.successColor : AppTheme.errorColor,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isSuccess ? 'Check-in Successful!' : 'Check-in Failed',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isSuccess ? AppTheme.successColor : AppTheme.errorColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              displayMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isSuccess ? AppTheme.successColor : AppTheme.primaryColor,
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Column(
              children: [
                // App Bar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_rounded,
                            color: AppTheme.textPrimary),
                      ),
                      const Expanded(
                        child: Text(
                          'Check In',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Column(
                      children: [
                        // Toggle QR / Manual
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: _ModeButton(
                                  label: 'QR Scan',
                                  icon: Icons.qr_code_scanner_rounded,
                                  isSelected: _showScanner,
                                  onTap: () {
                                    if (!_showScanner) _toggleScanner();
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ModeButton(
                                  label: 'Manual Entry',
                                  icon: Icons.keyboard_rounded,
                                  isSelected: !_showScanner,
                                  onTap: () {
                                    if (_showScanner) _toggleScanner();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        if (_showScanner) ...[
                          // QR Scanner
                          GlassCard(
                            padding: const EdgeInsets.all(4),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: SizedBox(
                                height: 320,
                                child: _scannerController != null
                                    ? MobileScanner(
                                        controller: _scannerController!,
                                        onDetect: _handleQrDetection,
                                      )
                                    : const Center(
                                        child: CircularProgressIndicator()),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.info_outline_rounded,
                                    size: 16,
                                    color:
                                        AppTheme.textSecondary.withOpacity(0.6)),
                                const SizedBox(width: 8),
                                Text(
                                  'Point camera at QR code to scan',
                                  style: TextStyle(
                                    color:
                                        AppTheme.textSecondary.withOpacity(0.6),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Manual Entry Form
                          GlassCard(
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Manual Check-in',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Enter participant details below',
                                    style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  TextFormField(
                                    controller: _idController,
                                    style: const TextStyle(
                                        color: AppTheme.textPrimary),
                                    decoration: const InputDecoration(
                                      labelText: 'Participant ID',
                                      prefixIcon: Icon(Icons.badge_rounded,
                                          color: AppTheme.primaryColor),
                                    ),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'Required'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _nameController,
                                    style: const TextStyle(
                                        color: AppTheme.textPrimary),
                                    decoration: const InputDecoration(
                                      labelText: 'Participant Name',
                                      prefixIcon: Icon(Icons.person_rounded,
                                          color: AppTheme.primaryColor),
                                    ),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'Required'
                                            : null,
                                  ),
                                  const SizedBox(height: 28),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _isProcessing
                                          ? null
                                          : _handleManualCheckIn,
                                      icon: _isProcessing
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.how_to_reg_rounded),
                                      label: Text(_isProcessing
                                          ? 'Processing...'
                                          : 'Check In'),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 18),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A styled toggle button for switching between QR and Manual mode.
class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withOpacity(0.15)
              : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor
                : Colors.white.withOpacity(0.08),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
