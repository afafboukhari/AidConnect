import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_theme.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/validators.dart';

/// Dedicated Algerian mobile phone number input (`+213`).
///
/// The label, verified badge, helper text, and error message remain
/// right-aligned in Arabic RTL, while the phone number row itself uses LTR so
/// `+213` and digits always display in natural phone order.
class AlgerianPhoneField extends StatelessWidget {
  const AlgerianPhoneField({
    super.key,
    required this.controller,
    this.label = AppStrings.phoneNumber,
    this.hintText = AppStrings.phoneHint,
    this.helperText,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.prominent = false,
    this.readOnly = false,
    this.verified = false,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final String? helperText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool prominent;
  final bool readOnly;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: prominent ? 15.5 : 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (verified) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.softGreenBorder),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      AppStrings.phoneVerifiedBadge,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextFormField(
            controller: controller,
            readOnly: readOnly,
            enableInteractiveSelection: true,
            keyboardType: TextInputType.phone,
            textInputAction: textInputAction,
            autofillHints: readOnly ? null : const [AutofillHints.telephoneNumber],
            validator: (value) => AppValidators.validateAlgerianPhone(value),
            onFieldSubmitted: onFieldSubmitted,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩\+\s\-]')),
              LengthLimitingTextInputFormatter(18),
            ],
            style: TextStyle(
              fontSize: prominent ? 18 : 15.5,
              fontWeight: FontWeight.w600,
              letterSpacing: prominent ? 1.1 : 0.6,
              color: readOnly ? AppColors.textSecondary : AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: readOnly ? AppColors.surfaceMuted : AppColors.surface,
              hintText: hintText,
              hintTextDirection: TextDirection.ltr,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: prominent ? 18 : 15,
              ),
              prefixIcon: Container(
                margin: const EdgeInsets.only(left: 10, right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(color: AppColors.softGreenBorder),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                    SizedBox(width: 5),
                    Text(
                      '+213',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 0,
              ),
              suffixIcon: readOnly && verified
                  ? const Icon(
                      Icons.lock_outline_rounded,
                      size: 19,
                      color: AppColors.primary,
                    )
                  : null,
              errorStyle: const TextStyle(
                color: AppColors.error,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
