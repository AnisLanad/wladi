import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/selectable_chip.dart';
import '../../../auth/domain/user.dart';
import '../../data/profile_repository_impl.dart';
import '../../domain/profile_entities.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_avatar.dart';

/// Image choisie pour la photo de profil.
class PickedAvatar {
  const PickedAvatar({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;
}

/// Source de la photo (surchargée dans les tests).
abstract interface class AvatarPicker {
  Future<PickedAvatar?> pick({required bool camera});
}

class DeviceAvatarPicker implements AvatarPicker {
  const DeviceAvatarPicker();

  @override
  Future<PickedAvatar?> pick({required bool camera}) async {
    // Photo carrée compressée : l'API limite les images à 2 Mo.
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (file == null) return null;
    return PickedAvatar(name: file.name, bytes: await file.readAsBytes());
  }
}

final avatarPickerProvider = Provider<AvatarPicker>(
  (ref) => const DeviceAvatarPicker(),
);

enum _AvatarAction { camera, gallery, remove }

/// « Modifier le profil » : photo, prénom, nom, téléphone, date de
/// naissance, genre. L'email (identifiant de connexion) n'est pas modifiable.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.user,
    required this.onUserChanged,
    this.onSaved,
  });

  final User user;

  /// Nouvel utilisateur renvoyé par l'API (photo ou formulaire).
  final ValueChanged<User> onUserChanged;

  /// Après l'enregistrement du formulaire (retour à l'écran précédent).
  final VoidCallback? onSaved;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(text: widget.user.firstName);
  late final _lastName = TextEditingController(text: widget.user.lastName);
  late final _phone = TextEditingController(text: widget.user.phone ?? '');
  late final _email = TextEditingController(text: widget.user.email);
  late final _birthDateText = TextEditingController(
    text: _formatDate(_birthDate),
  );
  late DateTime? _birthDate = widget.user.birthDate;
  late Gender? _gender = widget.user.gender;
  late String? _avatarUrl = widget.user.avatarUrl;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    _birthDateText.dispose();
    super.dispose();
  }

  static String _formatDate(DateTime? date) =>
      date == null ? '' : Formatters.date(date);

  void _setBirthDate(DateTime? date) => setState(() {
    _birthDate = date;
    _birthDateText.text = _formatDate(date);
  });

  ProfileFormController _controller(ProfileForm form) =>
      ref.read(profileFormControllerProvider(form).notifier);

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 120),
      lastDate: DateTime(now.year - 13, now.month, now.day),
      helpText: 'Date de naissance',
    );
    if (picked != null) _setBirthDate(picked);
  }

  Future<void> _changeAvatar() async {
    final action = await showModalBottomSheet<_AvatarAction>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.of(context).pop(_AvatarAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choisir dans la galerie'),
              onTap: () => Navigator.of(context).pop(_AvatarAction.gallery),
            ),
            if (_avatarUrl != null)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: AppColors.iconError,
                ),
                title: Text(
                  'Retirer la photo',
                  style: AppTypography.body1.copyWith(
                    color: AppColors.textError,
                  ),
                ),
                onTap: () => Navigator.of(context).pop(_AvatarAction.remove),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    final repository = ref.read(profileRepositoryProvider);
    User? user;
    if (action == _AvatarAction.remove) {
      user = await _controller(
        ProfileForm.avatar,
      ).submit(repository.removeAvatar);
    } else {
      final picked = await ref
          .read(avatarPickerProvider)
          .pick(camera: action == _AvatarAction.camera);
      if (picked == null || !mounted) return;
      user = await _controller(ProfileForm.avatar).submit(
        () =>
            repository.uploadAvatar(bytes: picked.bytes, filename: picked.name),
      );
    }
    if (!mounted) return;
    if (user != null) {
      setState(() => _avatarUrl = user!.avatarUrl);
      widget.onUserChanged(user);
      showAppSnackBar(context, 'Photo de profil mise à jour.');
    } else {
      final failure = ref
          .read(profileFormControllerProvider(ProfileForm.avatar))
          .failure;
      showAppSnackBar(
        context,
        (failure is ValidationFailure ? failure.errorFor('avatar') : null) ??
            failure?.message ??
            'Impossible de modifier la photo.',
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final user = await _controller(ProfileForm.edit).submit(
      () => ref
          .read(profileRepositoryProvider)
          .updateProfile(
            ProfileUpdate(
              firstName: _firstName.text,
              lastName: _lastName.text,
              phone: _phone.text,
              birthDate: _birthDate,
              gender: _gender,
            ),
          ),
    );
    if (user == null || !mounted) return;
    widget.onUserChanged(user);
    showAppSnackBar(context, 'Profil mis à jour.');
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileFormControllerProvider(ProfileForm.edit));
    final avatarState = ref.watch(
      profileFormControllerProvider(ProfileForm.avatar),
    );
    final failure = state.failure;
    final message = profileFormMessage(failure);
    final busy = state.isLoading;
    final name = '${_firstName.text} ${_lastName.text}'.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier le profil')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Stack(
                  children: [
                    ProfileAvatar(
                      name: name.isEmpty ? widget.user.email : name,
                      url: _avatarUrl,
                      size: 96,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Material(
                        color: AppColors.bgInverse,
                        shape: const CircleBorder(),
                        child: IconButton(
                          key: const Key('avatar-change'),
                          tooltip: 'Changer la photo',
                          iconSize: 18,
                          color: AppColors.iconInverse,
                          onPressed: avatarState.isLoading
                              ? null
                              : _changeAvatar,
                          icon: avatarState.isLoading
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.iconInverse,
                                  ),
                                )
                              : const Icon(Icons.photo_camera_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (message != null) ...[
                AppAlert(type: AppAlertType.error, message: message),
                const SizedBox(height: 16),
              ],
              AppTextField(
                controller: _firstName,
                label: 'Prénom',
                isRequired: true,
                enabled: !busy,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.givenName],
                errorText: profileFieldError(failure, 'first_name'),
                validator: Validators.required,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _lastName,
                label: 'Nom',
                isRequired: true,
                enabled: !busy,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.familyName],
                errorText: profileFieldError(failure, 'last_name'),
                validator: Validators.required,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Email',
                controller: _email,
                enabled: false,
                helperText:
                    'L’email sert à vous connecter : il ne peut pas '
                    'être modifié.',
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'Téléphone',
                hint: '0555 12 34 56',
                enabled: !busy,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.telephoneNumber],
                errorText: profileFieldError(failure, 'phone'),
                validator: Validators.optionalPhone,
              ),
              const SizedBox(height: 16),
              AppTextField(
                key: const Key('birth-date-field'),
                label: 'Date de naissance',
                hint: 'Non renseignée',
                readOnly: true,
                enabled: !busy,
                controller: _birthDateText,
                suffix: _birthDate == null
                    ? const Icon(Icons.calendar_today_outlined, size: 20)
                    : IconButton(
                        tooltip: 'Effacer',
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: busy ? null : () => _setBirthDate(null),
                      ),
                errorText: profileFieldError(failure, 'birth_date'),
                onTap: busy ? null : _pickBirthDate,
              ),
              const SizedBox(height: 16),
              Text(
                'Genre',
                style: AppTypography.body2Medium.copyWith(
                  color: AppColors.inputLabel,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final gender in Gender.values)
                    SelectableChip(
                      label: gender.label,
                      selected: _gender == gender,
                      enabled: !busy,
                      // Un second appui désélectionne (champ facultatif).
                      onTap: () => setState(
                        () => _gender = _gender == gender ? null : gender,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              AppButton(
                label: 'Enregistrer',
                isLoading: busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
