import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:it_tools_app/features/auth/presentation/widgets/university_picker_sheet.dart';
import 'package:it_tools_app/features/profile/data/repositories/fake_profile_repository.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late String _initialName;
  late String _initialPhone;
  University? _initialUniversity;
  University? _selectedUniversity;

  bool _isSaving = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).currentUser;
    _initialName = user?.name ?? '';
    _initialPhone = user?.phone ?? '';
    _initialUniversity = user?.university;
    _selectedUniversity = user?.university;

    _nameController = TextEditingController(text: _initialName)
      ..addListener(_onFormChanged);
    _phoneController = TextEditingController(text: _initialPhone)
      ..addListener(_onFormChanged);
    _currentPasswordController.addListener(_onFormChanged);
    _newPasswordController.addListener(_onFormChanged);
    _confirmPasswordController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  bool get _profileFieldsChanged =>
      _nameController.text.trim() != _initialName.trim() ||
      _phoneController.text.trim() != _initialPhone.trim() ||
      _selectedUniversity?.id != _initialUniversity?.id;

  bool get _passwordFieldsFilled =>
      _currentPasswordController.text.isNotEmpty ||
      _newPasswordController.text.isNotEmpty ||
      _confirmPasswordController.text.isNotEmpty;

  bool get _hasAnyChange => _profileFieldsChanged || _passwordFieldsFilled;

  Future<void> _pickUniversity() async {
    var pickedOption = false;
    final chosen = await showModalBottomSheet<University?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Listener(
        onPointerUp: (_) => pickedOption = true,
        child: UniversityPickerSheet(selectedUniversity: _selectedUniversity),
      ),
    );

    if (!mounted) return;
    if (chosen != null || pickedOption) {
      setState(() => _selectedUniversity = chosen);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError
              ? const Color(0xFFD32F2F)
              : const Color(0xFF1E293B),
        ),
      );
  }

  Future<void> _save() async {
    if (_isSaving || !_hasAnyChange) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isGoogle = ref.read(isGoogleAccountProvider);
    final wantsPasswordChange = !isGoogle && _passwordFieldsFilled;

    setState(() => _isSaving = true);
    final repo = ref.read(profileRepositoryProvider);

    if (_profileFieldsChanged) {
      final profileResult = await repo.updateMe(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        university: _selectedUniversity,
      );

      if (!mounted) return;
      switch (profileResult) {
        case Error<AppUser>(:final failure):
          setState(() => _isSaving = false);
          _showSnack(failure.message, isError: true);
          return;
        case Success<AppUser>(:final data):
          ref.read(authControllerProvider.notifier).updateUser(data);
          _initialName = data.name;
          _initialPhone = data.phone;
          _initialUniversity = data.university;
      }
    }

    if (wantsPasswordChange) {
      final passResult = await repo.changePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );

      if (!mounted) return;
      if (passResult case Error<void>(:final failure)) {
        setState(() => _isSaving = false);
        _showSnack(failure.message, isError: true);
        return;
      }

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSnack('تم حفظ التغييرات بنجاح');
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).currentUser;
    final isGoogleAccount = ref.watch(isGoogleAccountProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'تعديل الملف الشخصي',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionCard(
                  title: 'البيانات الأساسية',
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: _inputDecoration('الاسم الكامل'),
                      validator: (value) {
                        if (value == null || value.trim().length < 2) {
                          return 'يرجى إدخال الاسم الكامل';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      initialValue: user?.email ?? '',
                      readOnly: true,
                      enabled: false,
                      decoration: _inputDecoration(
                        'البريد الإلكتروني (للعرض فقط)',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration('رقم الهاتف'),
                      validator: (value) {
                        if (value == null || value.trim().length < 8) {
                          return 'يرجى إدخال رقم هاتف صحيح';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: _isSaving ? null : _pickUniversity,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: _inputDecoration('الجهة التعليمية')
                            .copyWith(
                              suffixIcon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF0077B6),
                              ),
                            ),
                        child: Text(
                          _selectedUniversity?.name ?? 'لا أنتمي لأي منها',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isGoogleAccount) ...[
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'تغيير كلمة المرور',
                    children: [
                      TextFormField(
                        controller: _currentPasswordController,
                        obscureText: _obscureCurrent,
                        decoration: _inputDecoration('كلمة المرور الحالية')
                            .copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureCurrent
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscureCurrent = !_obscureCurrent,
                                ),
                              ),
                            ),
                        validator: (value) {
                          if (!_passwordFieldsFilled) return null;
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال كلمة المرور الحالية';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: _obscureNew,
                        decoration: _inputDecoration('كلمة المرور الجديدة')
                            .copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureNew
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () =>
                                    setState(() => _obscureNew = !_obscureNew),
                              ),
                            ),
                        validator: (value) {
                          if (!_passwordFieldsFilled) return null;
                          if (value == null || value.length < 6) {
                            return 'كلمة المرور الجديدة 6 أحرف على الأقل';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirm,
                        decoration: _inputDecoration('تأكيد كلمة المرور')
                            .copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                              ),
                            ),
                        validator: (value) {
                          if (!_passwordFieldsFilled) return null;
                          if (value != _newPasswordController.text) {
                            return 'كلمتا المرور غير متطابقتين';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: (_hasAnyChange && !_isSaving) ? _save : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0077B6),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'حفظ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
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

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF8F9FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0077B6), width: 1.5),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List children;
  const _SectionCard({required this.title, required this.children});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
