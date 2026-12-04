import 'dart:io';

import 'package:library_app/screens/user_page.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:library_app/services/auth_service.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  File? _selectedImage; //منشان صورة البروفايل
  DateTime? _selectedDate; // منشان اختيار تاريخ الميلاد

  //هون براقب الحقول اللي بدخلها المستخدم ليبعتن للباك
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dobController =
      TextEditingController(); //date of birth
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  //page colors
  final Color _primaryColor = const Color(0xFF4F46E5);
  final Color _darkTextColor = const Color(0xFF0F172A);
  final Color _bodyTextColor = const Color(0xFF475569);
  final Color _borderColor = const Color(0xFFE2E8f0);
  final Color _bgLight = const Color(0xFFF8FAFC);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  //منفتح المعرض ومنختار صورة للبروفابل
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  //بيفتح التقويم ليختار تاريخ الميلاد
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context)
              .copyWith(colorScheme: ColorScheme.light(primary: _primaryColor)),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;

        String month = picked.month.toString().padLeft(2, '0');
        String day = picked.day.toString().padLeft(2, '0');
        _dobController.text = "${picked.year}-$month-$day";
      });
    }
  }

  //هون بربط بين شاشة التصميم وملف الربط
  Future<void> _createAccount() async {
    String name = _nameController.text.trim();
    String phone = _phoneController.text.trim();
    String dob = _dobController.text.trim();
    String password = _passwordController.text;
    String confirmPassword = _confirmPasswordController.text;

    //  فحص إنو الحقول مو فاضية
    if (name.isEmpty || phone.isEmpty || dob.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all required fields")),
      );
      return;
    }

    //  فحص تطابق كلمة المرور وتأكيدها
    if (password != confirmPassword) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }

    setState(() => _isLoading = true);

    String? errorMessage = await AuthService().register(
      name: name,
      phone: phone,
      dob: dob,
      password: password,
      avatar: _selectedImage,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (errorMessage == null) {
      // نجح إنشاء الحساب! ننتقل لصفحة اليوزر
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created successfully!")),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const UserPage()),
        (route) => false,
      );
    } else {
      // فشل! نعرض رسالة الخطأ اللي إجت من الباك إند مباشرة
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: Stack(
        children: [
          _BackgroundDecoration(color: _primaryColor),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 28),

              child: Column(
                children: [
                  const SizedBox(height: 30),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: _darkTextColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'Join to our library community ',
                          style: TextStyle(
                            fontSize: 16,
                            color: _bodyTextColor,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _AvatarPicker(
                    selectedImage: _selectedImage,
                    primaryColor: _primaryColor,
                    onTap: _pickImage,
                  ),
                  const SizedBox(height: 32),
                  _SignUpFormFields(
                    primaryColor: _primaryColor,
                    darkColor: _darkTextColor,
                    bodyColor: _bodyTextColor,
                    borderColor: _borderColor,
                    nameController: _nameController,
                    phoneController: _phoneController,
                    dobController: _dobController,
                    passwordController: _passwordController,
                    confirmPasswordController: _confirmPasswordController,
                    isPasswordVisible: _isPasswordVisible,
                    isConfirmPasswordVisible: _isConfirmPasswordVisible,
                    onTapDate: () => _selectDate(context),
                    onTogglePassword: () {
                      setState(() => _isPasswordVisible = !_isPasswordVisible);
                    },
                    onToggleConfirmPassword: () {
                      setState(
                        () => _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible,
                      );
                    },
                  ),
                  const SizedBox(height: 36),
                  _SignUpButton(
                    btnColor: _darkTextColor,
                    isLoading: _isLoading,
                    onPressed: _createAccount,
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundDecoration extends StatelessWidget {
  final Color color;
  const _BackgroundDecoration({required this.color});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -60,
          left: -80,
          child: _blob(280, color.withValues(alpha: 0.08)),
        ),
        Positioned(
          bottom: -80,
          right: -60,
          child: _blob(280, color.withValues(alpha: 0.08)),
        ),
      ],
    );
  }

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _AvatarPicker extends StatelessWidget {
  final File? selectedImage;
  final Color primaryColor;
  final VoidCallback onTap;

  const _AvatarPicker({
    required this.selectedImage,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 115,
            height: 115,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE2E8F0),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
              image: selectedImage != null
                  ? DecorationImage(
                      image: FileImage(selectedImage!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            //هون بترسم صورة شخص رمادية متل الفيسبوك
            child: selectedImage == null
                ? const Icon(
                    Icons.person_rounded,
                    size: 85,
                    color: Color(0xFF94A3B8),
                  )
                : null,
          ),
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignUpFormFields extends StatelessWidget {
  final Color primaryColor, darkColor, bodyColor, borderColor;
  final TextEditingController nameController,
      phoneController,
      dobController,
      passwordController,
      confirmPasswordController;
  final bool isPasswordVisible, isConfirmPasswordVisible;
  final VoidCallback onTapDate, onTogglePassword, onToggleConfirmPassword;

  const _SignUpFormFields({
    required this.primaryColor,
    required this.darkColor,
    required this.bodyColor,
    required this.borderColor,
    required this.nameController,
    required this.phoneController,
    required this.dobController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isPasswordVisible,
    required this.isConfirmPasswordVisible,
    required this.onTapDate,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label("Full Name"),
        _inputField(
          Icons.person_outline_rounded,
          "Enter your full name",
          controller: nameController,
        ),
        const SizedBox(height: 20),

        _label("Phone Number"),
        _inputField(
          Icons.phone_android_rounded,
          "Enter your phone number",
          controller: phoneController,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 20),

        _label("Date of Birth"),
        _inputField(
          Icons.calendar_today_rounded,
          "Select your birth date",
          controller: dobController,
          readOnly: true,
          onTap: onTapDate,
        ),
        const SizedBox(height: 20),

        _label("Password"),
        _inputField(
          Icons.lock_open_rounded,
          "Create a password",
          controller: passwordController,
          isPassword: true,
          obscureText: !isPasswordVisible,
          suffix: IconButton(
            onPressed: onTogglePassword,
            icon: Icon(
              isPasswordVisible
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              size: 20,
              color: bodyColor,
            ),
          ),
        ),
        const SizedBox(height: 20),

        _label("Confirm Password"),
        _inputField(
          Icons.lock_outline_rounded,
          "Re-enter your password",
          controller: confirmPasswordController,
          isPassword: true,
          obscureText: !isConfirmPasswordVisible,
          suffix: IconButton(
            onPressed: onToggleConfirmPassword,
            icon: Icon(
              isConfirmPasswordVisible
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              size: 20,
              color: bodyColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 4),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: bodyColor.withValues(alpha: 0.8),
        letterSpacing: 1.2,
      ),
    ),
  );

  Widget _inputField(
    IconData icon,
    String hint, {
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    bool isPassword = false,
    bool obscureText = false,
    Widget? suffix,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: darkColor.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        obscureText: isPassword && obscureText,
        style: TextStyle(color: darkColor, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: bodyColor.withValues(alpha: 0.4),
            fontSize: 15,
          ),
          prefixIcon: Icon(icon, color: primaryColor, size: 22),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}

class _SignUpButton extends StatelessWidget {
  final Color btnColor;
  final bool isLoading;
  final VoidCallback onPressed;

  const _SignUpButton({
    required this.btnColor,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: btnColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                "Create Account",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
