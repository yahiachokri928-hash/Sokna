import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:validators/validators.dart';

import '../../../../core/strings/failures.dart';
import '../../../../core/strings/messages.dart';
import '../../../../core/utils/image_encoding_helper.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../domain/entities/user_entity.dart';
import '../blocs/register/register_bloc.dart';
import 'auth_btn.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = AUTH_ROLE_TENANT;
  String? _avatarDataUri;
  bool _showAvatarRequiredError = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final isFormValid = _formKey.currentState!.validate();
    final avatarDataUri = _avatarDataUri;
    setState(() {
      _showAvatarRequiredError = avatarDataUri == null;
    });

    if (!isFormValid || avatarDataUri == null) return;

    context.read<RegisterBloc>().add(
      RegisterUserEvent(
        UserEntity(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          phone: _phoneController.text.trim().isNotEmpty
              ? _phoneController.text.trim()
              : null,
          role: _selectedRole,
          profilURL: avatarDataUri,
        ),
      ),
    );
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 320,
        maxHeight: 320,
        imageQuality: 70,
      );
      if (picked == null || !mounted) return;

      final avatarDataUri = await ImageEncodingHelper.xFileToDataUri(picked);
      if (!mounted) return;

      if (avatarDataUri == null) {
        SnackBarMessage.showErrorSnackBar(
          context: context,
          message: AUTH_AVATAR_INVALID_MESSAGE,
        );
        return;
      }

      setState(() {
        _avatarDataUri = avatarDataUri;
        _showAvatarRequiredError = false;
      });
    } catch (_) {
      if (mounted) {
        SnackBarMessage.showErrorSnackBar(
          context: context,
          message: AUTH_AVATAR_PICK_FAILURE_MESSAGE,
        );
      }
    }
  }

  void _showAvatarPickerSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 16.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  PROFILE_AVATAR_SHEET_TITLE,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12.0),
                ListTile(
                  leading: const Icon(Icons.camera_alt_rounded),
                  title: const Text(PROFILE_AVATAR_TAKE_PHOTO),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickAvatar(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded),
                  title: const Text(PROFILE_AVATAR_CHOOSE_GALLERY),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickAvatar(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AUTH_AVATAR_LABEL,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12.0),
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44.0,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  backgroundImage: ImageEncodingHelper.getAvatarImageProvider(
                    _avatarDataUri,
                  ),
                  child: _avatarDataUri == null
                      ? Icon(
                          Icons.person_rounded,
                          size: 44.0,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                ),
                const SizedBox(height: 8.0),
                TextButton.icon(
                  onPressed: _showAvatarPickerSheet,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    _avatarDataUri == null
                        ? AUTH_AVATAR_ADD
                        : AUTH_AVATAR_CHANGE,
                  ),
                ),
                if (_showAvatarRequiredError)
                  Text(
                    AUTH_AVATAR_REQUIRED_MESSAGE,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16.0),

          // Full Name
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: AUTH_FIELD_NAME,
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return VALIDATION_REQUIRED;
              }
              return null;
            },
          ),
          const SizedBox(height: 16.0),

          // Email
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: AUTH_FIELD_EMAIL,
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return VALIDATION_REQUIRED;
              }
              if (!isEmail(value.trim())) {
                return AUTH_INVALID_EMAIL_MESSAGE;
              }
              return null;
            },
          ),
          const SizedBox(height: 16.0),

          // Phone (optional)
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: AUTH_FIELD_PHONE,
              hintText: AUTH_FIELD_PHONE_HINT,
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 16.0),

          // Role dropdown
          DropdownButtonFormField<String>(
            initialValue: _selectedRole,
            decoration: const InputDecoration(
              labelText: AUTH_FIELD_ROLE,
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            items: const [
              DropdownMenuItem(
                value: AUTH_ROLE_TENANT,
                child: Text(AUTH_ROLE_TENANT),
              ),
              DropdownMenuItem(
                value: AUTH_ROLE_OWNER,
                child: Text(AUTH_ROLE_OWNER),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedRole = value;
                });
              }
            },
          ),
          const SizedBox(height: 16.0),

          // Password
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: AUTH_FIELD_PASSWORD,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return VALIDATION_REQUIRED;
              }
              if (!isLength(value.trim(), 6)) {
                return AUTH_WEAK_PASSWORD_MESSAGE;
              }
              return null;
            },
          ),
          const SizedBox(height: 24.0),

          // Submit Button
          BlocBuilder<RegisterBloc, RegisterState>(
            builder: (context, state) {
              final isLoading = state is RegisterPendingState;
              return AuthButton(
                text: AUTH_REGISTER_BUTTON,
                isLoading: isLoading,
                onPressed: _submit,
              );
            },
          ),
          const SizedBox(height: 16.0),

          // Navigation to Login
          Center(
            child: TextButton(
              onPressed: () {
                context.pop();
              },
              child: Text(
                AUTH_HAVE_ACCOUNT,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
