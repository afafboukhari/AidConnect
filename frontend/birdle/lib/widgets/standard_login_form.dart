import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/validators.dart';
import 'auth_primary_button.dart';
import 'auth_text_field.dart';

/// Reusable login form shared by Help Seeker, Volunteer, and Association flows.
class StandardLoginForm extends StatelessWidget {
  const StandardLoginForm({
    super.key,
    required this.formKey,
    required this.identifierController,
    required this.passwordController,
    required this.isLoading,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController identifierController;
  final TextEditingController passwordController;
  final bool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            controller: identifierController,
            label: AppStrings.phoneOrEmail,
            hintText: AppStrings.phoneOrEmailHint,
            prefixIcon: Icons.person_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [
              AutofillHints.username,
              AutofillHints.email,
              AutofillHints.telephoneNumber,
            ],
            forceLtrInput: true,
            autocorrect: false,
            validator: AppValidators.validateIdentifier,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: passwordController,
            label: AppStrings.password,
            hintText: AppStrings.loginPasswordHint,
            prefixIcon: Icons.lock_outline_rounded,
            isPassword: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            validator: (value) =>
                AppValidators.validatePassword(value, isLogin: true),
            onFieldSubmitted: (_) {
              if (!isLoading) onSubmit();
            },
          ),
          const SizedBox(height: 24),
          AuthPrimaryButton(
            label: AppStrings.login,
            icon: Icons.login_rounded,
            isLoading: isLoading,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}
