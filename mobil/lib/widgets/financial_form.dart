import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/muhit_api.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

Future<Map<String, dynamic>?> showFinancialForm(
  BuildContext context, {
  Map<String, dynamic>? initial,
}) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => FinancialForm(initial: initial),
  );
}

class FinancialForm extends StatefulWidget {
  final Map<String, dynamic>? initial;

  const FinancialForm({super.key, this.initial});

  @override
  State<FinancialForm> createState() => _FinancialFormState();
}

class _FinancialFormState extends State<FinancialForm> {
  final _formKey = GlobalKey<FormState>();

  final _fixedCosts = TextEditingController();
  final _unitMargin = TextEditingController();
  final _dailyOrders = TextEditingController();
  final _days = TextEditingController(text: '30');

  String? _error;

  @override
  void initState() {
    super.initState();

    final initial = widget.initial;

    if (initial != null) {
      _fixedCosts.text = initial['fixedCosts']?.toString() ?? '';
      _unitMargin.text = initial['unitMargin']?.toString() ?? '';
      _dailyOrders.text = initial['dailyOrders']?.toString() ?? '';
      _days.text = initial['days']?.toString() ?? '30';
    }
  }

  @override
  void dispose() {
    _fixedCosts.dispose();
    _unitMargin.dispose();
    _dailyOrders.dispose();
    _days.dispose();
    super.dispose();
  }

  double? _parseNumber(String value) {
    var text = value.trim().replaceAll(' ', '');

    if (text.isEmpty) return null;

    if (RegExp(r'^\d{1,3}(\.\d{3})+(,\d{1,2})?$').hasMatch(text)) {
      text = text.replaceAll('.', '');
    }

    text = text.replaceAll(',', '.');

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return null;
    }

    final number = double.tryParse(text);

    if (number == null || !number.isFinite) {
      return null;
    }

    return number;
  }

  void _fillExample() {
    setState(() {
      _fixedCosts.text = '60000';
      _unitMargin.text = '50';
      _dailyOrders.text = '40';
      _days.text = '30';
      _error = null;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    try {
      final economics = MuhitApi.createEconomics(
        fixedCosts: _parseNumber(_fixedCosts.text)!,
        unitMargin: _parseNumber(_unitMargin.text)!,
        dailyOrders: _parseNumber(_dailyOrders.text)!,
        days: int.parse(_days.text.trim()),
      );

      Navigator.of(context).pop(economics);
    } catch (e) {
      setState(() {
        _error = 'Girdiğiniz değerleri kontrol edin.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      LucideIcons.calculator,
                      color: AppColors.primary,
                      size: 23,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Finansal simülasyon',
                      style: AppTextStyles.sectionTitle,
                    ),
                  ),

                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                'İşletmenin giderlerini ve tahmini satışlarını '
                'girerek başa baş noktanı keşfet.',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _fillExample,
                  icon: const Icon(LucideIcons.sparkles, size: 17),
                  label: const Text('Örnek değerleri doldur'),
                ),
              ),

              const SizedBox(height: 20),

              _buildField(
                controller: _fixedCosts,
                title: 'Aylık sabit giderler',
                hint: '60.000',
                suffix: 'TL',
                description:
                    'Kira, personel, faturalar ve diğer sabit giderler.',
                icon: Icons.account_balance_wallet_outlined,
              ),

              const SizedBox(height: 18),

              _buildField(
                controller: _unitMargin,
                title: 'Sipariş başına katkı payı',
                hint: '50',
                suffix: 'TL',
                description: 'Satış fiyatından değişken maliyetleri çıkar.',
                icon: Icons.trending_up_rounded,
                positive: true,
              ),

              const SizedBox(height: 18),

              _buildField(
                controller: _dailyOrders,
                title: 'Tahmini günlük sipariş',
                hint: '40',
                suffix: 'adet',
                description: 'Bir günde beklediğin ortalama sipariş sayısı.',
                icon: Icons.shopping_bag_outlined,
              ),

              const SizedBox(height: 18),

              _buildField(
                controller: _days,
                title: 'Aylık çalışma günü',
                hint: '30',
                suffix: 'gün',
                description: 'İşletmenin ay boyunca açık olacağı gün sayısı.',
                icon: Icons.calendar_month_outlined,
                isDays: true,
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      LucideIcons.info,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Hesaplamalar girdiğin tahmini değerlere '
                        'dayanır. Finansal sonuçlar kâr garantisi sunmaz.',
                        style: AppTextStyles.helper.copyWith(
                          height: 1.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: AppTextStyles.helper.copyWith(color: AppColors.error),
                ),
              ],

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(LucideIcons.calculator, size: 20),
                  label: const Text(
                    'Simülasyonu çalıştır',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String title,
    required String hint,
    required String suffix,
    required String description,
    required IconData icon,
    bool positive = false,
    bool isDays = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.label),

        const SizedBox(height: 8),

        TextFormField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: !isDays),
          textInputAction: isDays ? TextInputAction.done : TextInputAction.next,
          onFieldSubmitted: isDays ? (_) => _submit() : null,
          decoration: InputDecoration(
            hintText: hint,
            suffixText: suffix,
            prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Bu alan zorunludur.';
            }

            if (isDays) {
              final days = int.tryParse(value.trim());

              if (days == null || days < 1 || days > 31) {
                return '1 ile 31 arasında bir gün girin.';
              }

              return null;
            }

            final number = _parseNumber(value);

            if (number == null || number < 0) {
              return 'Geçerli bir sayı girin.';
            }

            if (positive && number <= 0) {
              return 'Sıfırdan büyük bir değer girin.';
            }

            return null;
          },
        ),

        const SizedBox(height: 6),

        Text(
          description,
          style: AppTextStyles.helper.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
