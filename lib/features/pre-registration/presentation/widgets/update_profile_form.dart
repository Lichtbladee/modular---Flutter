import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/core/utils/users_info.dart';
import 'package:my_app/core/utils/responsive_layout.dart';
import 'package:my_app/features/pre-registration/presentation/repository/update_profile_repository.dart';

class UpdateProfileForm extends StatefulWidget {
  const UpdateProfileForm({super.key});

  @override
  State<UpdateProfileForm> createState() => _UpdateProfileFormState();
}

class _UpdateProfileFormState extends State<UpdateProfileForm>
    with AutomaticKeepAliveClientMixin {
  final ImagePicker _picker = ImagePicker();
  final _repo = UpdateProfileRepository();

  // Controllers
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController middleNameController = TextEditingController();
  final TextEditingController suffixController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController birthDateController = TextEditingController();
  final TextEditingController headlineController = TextEditingController();
  String? selectedGender;

  // Picked images
  XFile? _profileXFile;
  Uint8List? _profileBytes;

  XFile? _coverXFile;
  Uint8List? _coverBytes;

  // Loading state
  bool _isLoading = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _syncWithUserSession(); // ✅ one-time sync with current session
  }

  /// ✅ Fill controllers from UserSession
  void _syncWithUserSession() {
    final user = UserSession().currentUser;
    if (user != null) {
      firstNameController.text = user.firstName;
      middleNameController.text = user.middleName ?? "";
      suffixController.text = user.suffix ?? "";
      lastNameController.text = user.lastName;
      emailController.text = user.email;
      mobileNumberController.text = user.mobileNumber ?? "";
      birthDateController.text = user.birthDate ?? "";
      headlineController.text = user.headline ?? "";
      selectedGender = user.gender?.isNotEmpty == true ? user.gender : null;
      setState(() {});
    }
  }

  Future<void> _pickImage(bool isProfile) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        if (isProfile) {
          _profileXFile = picked;
          _profileBytes = bytes;
        } else {
          _coverXFile = picked;
          _coverBytes = bytes;
        }
      });
    }
  }

  ImageProvider? _getImageProvider({
    Uint8List? bytes,
    XFile? file,
    String? fallbackUrl,
  }) {
    if (bytes != null) return MemoryImage(bytes);
    if (file != null && !kIsWeb) return FileImage(File(file.path));
    if (fallbackUrl != null && fallbackUrl.isNotEmpty) {
      return NetworkImage(fallbackUrl);
    }
    return null;
  }

  Future<void> _handleUpdate() async {
    setState(() => _isLoading = true);

    try {
      await _repo.updateFullProfile(
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        email: emailController.text,
        middleName: middleNameController.text,
        suffix: suffixController.text,
        mobileNumber: mobileNumberController.text,
        birthDate: birthDateController.text,
        gender: selectedGender,
        profileFile: _profileXFile,
        coverFile: _coverXFile,
        headline: headlineController.text,
      );

      // ✅ Refresh from DB
      await _repo.fetchCurrentUser();
      _syncWithUserSession();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully ✅")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ResponsiveLayout(
      mobile: _buildForm(),
      desktop: _buildForm(),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeaderCard(),
        const SizedBox(height: 24),
        _buildTextField(firstNameController, "First Name *"),
        const SizedBox(height: 16),
        _buildTextField(lastNameController, "Last Name *"),
        const SizedBox(height: 16),
        _buildTextField(emailController, "Email *"),
        const SizedBox(height: 16),
        _buildTextField(headlineController, "Headline"),
        const SizedBox(height: 16),
        _buildTextField(mobileNumberController, "Mobile Number"),
        const SizedBox(height: 16),
        _buildTextField(birthDateController, "Birth Date (YYYY-MM-DD)"),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: selectedGender,
          items: const [
            DropdownMenuItem(value: "Male", child: Text("Male")),
            DropdownMenuItem(value: "Female", child: Text("Female")),
            DropdownMenuItem(value: "Other", child: Text("Other")),
          ],
          onChanged: (value) => setState(() => selectedGender = value),
          decoration: const InputDecoration(
            labelText: "Gender",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleUpdate,
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text("Update Profile"),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0077B5), Color(0xFF004182)],
                  ),
                  image: _getImageProvider(
                            bytes: _coverBytes,
                            file: _coverXFile,
                            fallbackUrl: UserSession().currentUser?.coverPhoto,
                          ) !=
                          null
                      ? DecorationImage(
                          image: _getImageProvider(
                            bytes: _coverBytes,
                            file: _coverXFile,
                            fallbackUrl: UserSession().currentUser?.coverPhoto,
                          )!,
                          fit: BoxFit.cover,
                        )
                      : null,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.camera_alt, color: Colors.white),
                  onPressed: () => _pickImage(false),
                ),
              ),
            ],
          ),
          Transform.translate(
            offset: const Offset(0, -50),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: _getImageProvider(
                        bytes: _profileBytes,
                        file: _profileXFile,
                        fallbackUrl: UserSession().currentUser?.profilePhoto,
                      ),
                      backgroundColor: Colors.grey[300],
                      child: (_profileBytes == null &&
                              (UserSession().currentUser?.profilePhoto?.isEmpty ??
                                  true))
                          ? const Icon(Icons.person, size: 60)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.blue,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.camera_alt,
                              color: Colors.white, size: 20),
                          onPressed: () => _pickImage(true),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: UserSession(),
                  builder: (context, _) {
                    final fullName = UserSession().currentUser?.fullName ?? "";
                    return Text(
                      fullName.isNotEmpty ? fullName : "Your Name",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: UserSession(),
                  builder: (context, _) {
                    final headline = UserSession().currentUser?.headline ?? "";
                    return Text(
                      headline.isNotEmpty
                          ? headline
                          : 'Add a headline to your profile',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
