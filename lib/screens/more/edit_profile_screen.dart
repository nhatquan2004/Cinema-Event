import 'dart:io';
import 'package:cinemaapp/models/user_model.dart';
import 'package:cinemaapp/services/api_client.dart';
import 'package:cinemaapp/services/user_service.dart';
import 'package:cinemaapp/utils/colors.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  static const routeName = '/edit-profile';
  final User user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _dobController;
  late TextEditingController _citizenIdController;
  late TextEditingController _nationalityController;

  File? _profileImage;
  bool _isLoading = false;

  late final UserService _userService;

  @override
  void initState() {
    super.initState();
    _userService = UserService(apiClient: ApiClient());
    _nameController = TextEditingController(text: widget.user.displayName ?? '');
    _phoneController = TextEditingController(text: widget.user.phoneNumber ?? '');
    _dobController = TextEditingController(text: widget.user.dateOfBirth ?? '');
    _citizenIdController = TextEditingController(text: widget.user.citizenId ?? '');
    _nationalityController = TextEditingController(text: widget.user.nationality ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _citizenIdController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedUser = await _userService.updateUserProfile(
        displayName: _nameController.text,
        phoneNumber: _phoneController.text,
        dateOfBirth: _dobController.text,
        citizenId: _citizenIdController.text,
        nationality: _nationalityController.text,
        profileImage: _profileImage,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cập nhật thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop(true); // Pop with true to signal success
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dobController.text) ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: AppColors.textPrimary,
            ),
            dialogBackgroundColor: AppColors.background,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }
  
  void _showCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: false,
      countryListTheme: CountryListThemeData(
        backgroundColor: AppColors.background,
        textStyle: const TextStyle(color: AppColors.textPrimary),
        bottomSheetHeight: 500,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
        inputDecoration: InputDecoration(
          labelText: 'Search',
          hintText: 'Start typing to search',
          prefixIcon: const Icon(Icons.search, color: AppColors.primary),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: AppColors.primary.withOpacity(0.2),
            ),
          ),
        ),
      ),
      onSelect: (Country country) {
        setState(() {
          _nationalityController.text = country.name;
        });
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chỉnh Sửa Thông Tin'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 20.0),
              child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3))),
            )
          else
            IconButton(
              icon: const Icon(Icons.save_outlined),
              onPressed: _saveProfile,
              tooltip: 'Lưu',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildAvatarPicker(),
              const SizedBox(height: 32),
              _buildTextField(
                controller: _nameController,
                label: 'Họ và tên',
                icon: Icons.person_outline,
                validator: (value) => value!.isEmpty ? 'Vui lòng nhập họ tên' : null,
              ),
              const SizedBox(height: 20),
              _buildCountryPickerField(),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _phoneController,
                label: 'Số điện thoại',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) return null; // Allow empty
                  final phone = value.replaceAll(' ', '').replaceAll('-', '');
                  if (!RegExp(r'^(03|05|07|08|09)[0-9]{8}$').hasMatch(phone)) {
                    return 'Số điện thoại phải có 10 chữ số và bắt đầu bằng 03, 05, 07, 08 hoặc 09';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildDateField(),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _citizenIdController,
                label: 'Số CCCD',
                icon: Icons.credit_card_outlined,
                keyboardType: TextInputType.number,
                 validator: (value) {
                  if (value == null || value.isEmpty) return null; // Allow empty
                  if (value.length != 12) return 'Số CCCD phải có đúng 12 số';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarPicker() {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: _profileImage != null
                ? FileImage(_profileImage!)
                : (widget.user.photoURL != null && widget.user.photoURL!.isNotEmpty)
                    ? NetworkImage(widget.user.photoURL!) as ImageProvider
                    : null,
            backgroundColor: AppColors.cardBackground,
            child: (_profileImage == null && (widget.user.photoURL == null || widget.user.photoURL!.isEmpty))
                ? const Icon(Icons.person, size: 50, color: AppColors.textSecondary)
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  border: Border.all(width: 2, color: AppColors.background),
                ),
                child: const Icon(
                  Icons.edit,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool readOnly = false,
    void Function()? onTap,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return _buildTextField(
      controller: _dobController,
      label: 'Ngày sinh',
      icon: Icons.cake_outlined,
      readOnly: true,
      onTap: _selectDate,
    );
  }

  Widget _buildCountryPickerField() {
    return _buildTextField(
      controller: _nationalityController,
      label: 'Quốc tịch',
      icon: Icons.flag_outlined,
      readOnly: true,
      onTap: _showCountryPicker,
    );
  }
}
