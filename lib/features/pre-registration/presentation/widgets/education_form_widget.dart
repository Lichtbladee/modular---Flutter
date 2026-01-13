import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EducationFormWidget extends StatefulWidget {
  final List<String> allowedLevels;
  final String? selectedLevel;
  final ValueChanged<String?> onLevelChanged;

  final TextEditingController schoolNameController;
  final TextEditingController yearStartController;
  final TextEditingController yearEndController;

  final Function(File file) onUpload; // 👈 callback with selected file

  const EducationFormWidget({
    super.key,
    required this.allowedLevels,
    required this.selectedLevel,
    required this.onLevelChanged,
    required this.schoolNameController,
    required this.yearStartController,
    required this.yearEndController,
    required this.onUpload,
  });

  @override
  State<EducationFormWidget> createState() => _EducationFormWidgetState();
}

class _EducationFormWidgetState extends State<EducationFormWidget> {
  File? _selectedFile;
  final picker = ImagePicker();

  Future<void> _pickYear(
      BuildContext context, TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 5),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked != null) {
      controller.text = picked.year.toString();
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile =
        await picker.pickImage(source: source, imageQuality: 80);

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      setState(() {
        _selectedFile = file;
      });
      widget.onUpload(file); // send file back to parent
    }
  }

  void _showPickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Take Photo"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Education Level Dropdown
        DropdownButtonFormField<String>(
          value: widget.selectedLevel,
          items: widget.allowedLevels
              .map((level) => DropdownMenuItem(
                    value: level,
                    child: Text(level),
                  ))
              .toList(),
          onChanged: widget.onLevelChanged,
          decoration: InputDecoration(
            labelText: "Education Level",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        const SizedBox(height: 20),

        // School Name
        TextFormField(
          controller: widget.schoolNameController,
          decoration: InputDecoration(
            labelText: "School Name",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: (value) =>
              value == null || value.isEmpty ? "Enter school name" : null,
        ),
        const SizedBox(height: 20),

        // Year Start
        TextFormField(
          controller: widget.yearStartController,
          readOnly: true,
          onTap: () => _pickYear(context, widget.yearStartController),
          decoration: InputDecoration(
            labelText: "Year Start",
            suffixIcon: const Icon(Icons.calendar_today),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: (value) =>
              value == null || value.isEmpty ? "Select start year" : null,
        ),
        const SizedBox(height: 20),

        // Year End
        TextFormField(
          controller: widget.yearEndController,
          readOnly: true,
          onTap: () => _pickYear(context, widget.yearEndController),
          decoration: InputDecoration(
            labelText: "Year End",
            suffixIcon: const Icon(Icons.calendar_today),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: (value) =>
              value == null || value.isEmpty ? "Select end year" : null,
        ),
        const SizedBox(height: 24),

        // Upload Proof of Graduation
        OutlinedButton.icon(
          onPressed: () => _showPickerOptions(context),
          icon: Icon(Icons.upload_file,
              color: theme.colorScheme.primary, size: 20),
          label: Text(
            _selectedFile == null
                ? "Upload Proof of Graduation"
                : "Change File",
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: OutlinedButton.styleFrom(
            padding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            side: BorderSide(color: theme.colorScheme.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // Preview Image
        if (_selectedFile != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              _selectedFile!,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ],
    );
  }
}
