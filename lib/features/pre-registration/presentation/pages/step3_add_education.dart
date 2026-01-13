import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/core/utils/responsive_layout.dart';
import 'package:my_app/features/pre-registration/presentation/repository/education_repository.dart';

class Step3AddEducation extends StatefulWidget {
  const Step3AddEducation({super.key});

  @override
  State<Step3AddEducation> createState() => _Step3AddEducationState();
}

class _Step3AddEducationState extends State<Step3AddEducation> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final _repo = EducationRepository();

  final List<String> allowedLevels = [
    "None",
    "Elementary",
    "High School",
    "Vocational",
    "College",
    "Bachelors",
    "Masters",
    "Doctorate",
  ];

  String? selectedLevel;
  final TextEditingController schoolNameController = TextEditingController();
  final TextEditingController yearStartController = TextEditingController();
  final TextEditingController yearEndController = TextEditingController();

  XFile? _proofXFile;
  Uint8List? _proofBytes;

  bool _isLoading = false;
  bool _isPresent = false;

  List<dynamic> _educationList = [];

  @override
  void initState() {
    super.initState();
    _fetchEducation();
  }

  Future<void> _fetchEducation() async {
    try {
      final list = await _repo.getEducation();
      setState(() => _educationList = list);
    } catch (e) {
      debugPrint("❌ Error fetching education: $e");
    }
  }

  Future<void> _deleteEducation(String id) async {
    try {
      await _repo.deleteEducation(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Education deleted ✅")),
      );
      _fetchEducation();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error deleting: $e")),
      );
    }
  }

  Future<void> _pickYear(TextEditingController controller,
      {bool isEnd = false}) async {
    final now = DateTime.now();
    int selectedYear = int.tryParse(controller.text) ?? now.year;

    final pickedYear = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Select Year"),
          content: SizedBox(
            width: 300,
            height: 300,
            child: YearPicker(
              firstDate: DateTime(1950),
              lastDate: DateTime(now.year + 5),
              selectedDate: DateTime(selectedYear),
              onChanged: (dateTime) {
                Navigator.pop(context, dateTime.year);
              },
            ),
          ),
        );
      },
    );

    if (pickedYear != null) {
      if (isEnd && yearStartController.text.isNotEmpty) {
        final start = int.tryParse(yearStartController.text);
        if (start != null && pickedYear < start) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Year End cannot be earlier than Year Start"),
            ),
          );
          controller.clear();
          return;
        }
      }
      controller.text = pickedYear.toString();
    }
  }

  Future<void> _pickProof(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _proofXFile = picked;
          _proofBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint("❌ Image pick error: $e");
    }
  }

  void _showPickerOptions() {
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
                _pickProof(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickProof(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider? _getImageProvider({
    Uint8List? bytes,
    XFile? file,
  }) {
    if (bytes != null) return MemoryImage(bytes);
    if (file != null && !kIsWeb) return FileImage(File(file.path));
    return null;
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_proofXFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please upload proof of graduation")),
        );
        return;
      }

      try {
        setState(() => _isLoading = true);

        await _repo.addEducation(
          level: selectedLevel!,
          schoolName: schoolNameController.text.trim(),
          yearStart: int.parse(yearStartController.text.trim()),
          yearEnd: _isPresent
              ? "Present"
              : int.parse(yearEndController.text.trim()),
          proofFile: kIsWeb ? null : File(_proofXFile!.path),
          proofBytes: kIsWeb ? _proofBytes : null,
          proofFileName: kIsWeb ? _proofXFile!.name : null,
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Education saved successfully ✅")),
        );

        setState(() {
          selectedLevel = null;
          schoolNameController.clear();
          yearStartController.clear();
          yearEndController.clear();
          _isPresent = false;
          _proofXFile = null;
          _proofBytes = null;
        });

        _fetchEducation();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Error: $e")),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _openProofLink(String url) {
    debugPrint("Open proof: $url");
    // TODO: integrate url_launcher for mobile/web
  }

  void _showEditDialog(dynamic edu) {
    final TextEditingController editSchoolController =
        TextEditingController(text: edu["schoolName"]);
    final TextEditingController editStartController =
        TextEditingController(text: edu["yearStart"].toString());
    final TextEditingController editEndController =
        TextEditingController(text: edu["yearEnd"].toString());
    String? editLevel = edu["level"];

    XFile? newFile;
    Uint8List? newBytes;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Edit Education"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: editLevel,
                  items: allowedLevels
                      .map((level) =>
                          DropdownMenuItem(value: level, child: Text(level)))
                      .toList(),
                  onChanged: (val) => editLevel = val,
                  decoration: const InputDecoration(labelText: "Level"),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: editSchoolController,
                  decoration: const InputDecoration(labelText: "School Name"),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: editStartController,
                  decoration: const InputDecoration(labelText: "Year Start"),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: editEndController,
                  decoration: const InputDecoration(labelText: "Year End"),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),

                // ✅ Show current proof
                if (edu["proofUrl"] != null &&
                    edu["proofUrl"].toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: edu["proofUrl"].toString().endsWith(".pdf")
                        ? InkWell(
                            onTap: () => _openProofLink(edu["proofUrl"]),
                            child: const Text(
                              "📄 View Current Proof (PDF)",
                              style: TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          )
                        : Image.network(
                            edu["proofUrl"],
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                  ),

                ElevatedButton.icon(
                  onPressed: () async {
                    final picked =
                        await _picker.pickImage(source: ImageSource.gallery);
                    if (picked != null) {
                      final bytes = await picked.readAsBytes();
                      setState(() {
                        newFile = picked;
                        newBytes = bytes;
                      });
                    }
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text("Replace Proof"),
                ),
                if (newBytes != null || newFile != null)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text("New proof file selected ✅"),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _repo.updateEducation(
                    id: edu["id"],
                    level: editLevel!,
                    schoolName: editSchoolController.text.trim(),
                    yearStart: int.parse(editStartController.text.trim()),
                    yearEnd: editEndController.text.trim(),
                    proofFile: kIsWeb
                        ? null
                        : (newFile != null ? File(newFile!.path) : null),
                    proofBytes: kIsWeb ? newBytes : null,
                    proofFileName: kIsWeb ? newFile?.name : null,
                  );

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Education updated ✅")),
                  );
                  _fetchEducation();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("❌ Error updating: $e")),
                  );
                }
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _buildForm(),
      desktop: Center(child: SizedBox(width: 700, child: _buildForm())),
    );
  }

  Widget _buildForm() {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Column(
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Step 3: Add Education",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                DropdownButtonFormField<String>(
                  value: selectedLevel,
                  items: allowedLevels
                      .map((level) =>
                          DropdownMenuItem(value: level, child: Text(level)))
                      .toList(),
                  onChanged: (value) => setState(() => selectedLevel = value),
                  decoration: const InputDecoration(
                    labelText: "Education Level",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val == null ? "Please select education level" : null,
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: schoolNameController,
                  label: "School Name",
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: yearStartController,
                  readOnly: true,
                  onTap: () => _pickYear(yearStartController),
                  decoration: const InputDecoration(
                    labelText: "Year Start",
                    suffixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val == null || val.isEmpty
                      ? "Please select year start"
                      : null,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: yearEndController,
                        readOnly: true,
                        enabled: !_isPresent,
                        onTap: _isPresent
                            ? null
                            : () => _pickYear(yearEndController, isEnd: true),
                        decoration: const InputDecoration(
                          labelText: "Year End",
                          suffixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) {
                          if (_isPresent) return null;
                          if (val == null || val.isEmpty) {
                            return "Please select year end";
                          }
                          if (yearStartController.text.isNotEmpty) {
                            final start =
                                int.tryParse(yearStartController.text);
                            final end = int.tryParse(val);
                            if (start != null && end != null && end < start) {
                              return "Year End cannot be earlier than Year Start";
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Checkbox(
                      value: _isPresent,
                      onChanged: (val) {
                        setState(() {
                          _isPresent = val ?? false;
                          if (_isPresent) {
                            yearEndController.clear();
                          }
                        });
                      },
                    ),
                    const Text("Present"),
                  ],
                ),
                const SizedBox(height: 24),

                Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text("Proof of Graduation"),
                        trailing: IconButton(
                          icon: const Icon(Icons.upload_file),
                          onPressed: _showPickerOptions,
                        ),
                      ),
                      if (_proofBytes != null || _proofXFile != null)
                        Container(
                          height: 160,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey.shade200,
                            image: _getImageProvider(
                                      bytes: _proofBytes,
                                      file: _proofXFile,
                                    ) !=
                                    null
                                ? DecorationImage(
                                    image: _getImageProvider(
                                      bytes: _proofBytes,
                                      file: _proofXFile,
                                    )!,
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _proofBytes == null && _proofXFile == null
                              ? const Icon(Icons.image, size: 60)
                              : null,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text("Save Education"),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),

          if (_educationList.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Your Education",
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ..._educationList.map((edu) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text("${edu["level"]} - ${edu["schoolName"]}"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${edu["yearStart"]} → ${edu["yearEnd"]}"),
                            if (edu["proofUrl"] != null &&
                                edu["proofUrl"].toString().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: edu["proofUrl"].toString().endsWith(".pdf")
                                    ? InkWell(
                                        onTap: () =>
                                            _openProofLink(edu["proofUrl"]),
                                        child: const Text(
                                          "📄 View Proof (PDF)",
                                          style: TextStyle(
                                            color: Colors.blue,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      )
                                    : Image.network(
                                        edu["proofUrl"],
                                        height: 80,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showEditDialog(edu),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteEducation(edu["id"]),
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) =>
          value == null || value.isEmpty ? "Please enter $label" : null,
    );
  }
}
