import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/core/utils/responsive_layout.dart';
import 'package:my_app/features/pre-registration/presentation/widgets/experience_form_widget.dart';
import 'package:my_app/features/pre-registration/presentation/repository/experience_repository.dart';

class Step4AddExperience extends StatefulWidget {
  const Step4AddExperience({super.key});

  @override
  State<Step4AddExperience> createState() => _Step4AddExperienceState();
}

class _Step4AddExperienceState extends State<Step4AddExperience> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final _repo = ExperienceRepository();

  // Controllers
  final TextEditingController companyController = TextEditingController();
  final TextEditingController positionController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  final List<String> allowedWorkPlaces = ["Remote", "On-site", "Hybrid"];
  String? selectedWorkPlace;

  bool _isPresent = false;
  bool _isLoading = false;

  // Proof files (min 1, max 3)
  final List<XFile> _proofFiles = [];
  final List<Uint8List> _proofBytes = [];

  // Experiences list
  List<dynamic> _experienceList = [];

  @override
  void initState() {
    super.initState();
    _fetchExperience();
  }

  Future<void> _fetchExperience() async {
    try {
      final list = await _repo.getExperience();
      setState(() => _experienceList = list);
    } catch (e) {
      debugPrint("❌ Error fetching experience: $e");
    }
  }

  Future<void> _deleteExperience(String id) async {
    try {
      await _repo.deleteExperience(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Experience deleted ✅")),
      );
      _fetchExperience();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error deleting: $e")),
      );
    }
  }

  /// 📅 Date Picker
  Future<void> _pickDate(TextEditingController controller, {bool isEnd = false}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      if (isEnd && startDateController.text.isNotEmpty) {
        final start = DateTime.tryParse(startDateController.text);
        if (start != null && picked.isBefore(start)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("End Date cannot be earlier than Start Date")),
          );
          return;
        }
      }
      controller.text = picked.toIso8601String().split("T").first;
    }
  }

  /// 📤 Pick Proofs
  Future<void> _pickProof(ImageSource source) async {
    if (_proofFiles.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can only upload up to 3 files.")),
      );
      return;
    }
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _proofFiles.add(picked);
          _proofBytes.add(bytes);
        });
      }
    } catch (e) {
      debugPrint("❌ Proof pick error: $e");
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

  void _removeProof(int index) {
    setState(() {
      _proofFiles.removeAt(index);
      _proofBytes.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_proofFiles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please upload at least 1 proof file")),
        );
        return;
      }

      try {
        setState(() => _isLoading = true);

        await _repo.addExperience(
          companyName: companyController.text.trim(),
          position: positionController.text.trim(),
          description: descController.text.trim(),
          workPlace: selectedWorkPlace!,
          startDate: startDateController.text.trim(),
          endDate: _isPresent ? "Present" : endDateController.text.trim(),
          proofFiles: kIsWeb ? [] : _proofFiles.map((f) => File(f.path)).toList(),
          proofBytes: kIsWeb ? _proofBytes : [],
          proofFileNames: kIsWeb ? _proofFiles.map((f) => f.name).toList() : [],
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Experience saved successfully ✅")),
        );

        setState(() {
          companyController.clear();
          positionController.clear();
          descController.clear();
          startDateController.clear();
          endDateController.clear();
          selectedWorkPlace = null;
          _isPresent = false;
          _proofFiles.clear();
          _proofBytes.clear();
        });

        _fetchExperience();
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
    // TODO: use url_launcher
  }

  /// ✏️ Edit Experience
  void _showEditDialog(dynamic exp) {
    final TextEditingController editCompanyController =
        TextEditingController(text: exp["companyName"]);
    final TextEditingController editPositionController =
        TextEditingController(text: exp["position"]);
    final TextEditingController editDescController =
        TextEditingController(text: exp["description"]);
    final TextEditingController editStartController =
        TextEditingController(text: exp["startDate"]);
    final TextEditingController editEndController =
        TextEditingController(text: exp["endDate"].toString());

    String? editWorkPlace = exp["workPlace"];
    bool editIsPresent = exp["endDate"] == "Present";

    List<XFile> newProofFiles = [];
    List<Uint8List> newProofBytes = [];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text("Edit Experience"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: editCompanyController,
                  decoration: const InputDecoration(labelText: "Company Name"),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: editPositionController,
                  decoration: const InputDecoration(labelText: "Position"),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: editDescController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: editWorkPlace,
                  items: allowedWorkPlaces
                      .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                      .toList(),
                  onChanged: (val) => setStateDialog(() => editWorkPlace = val),
                  decoration: const InputDecoration(labelText: "Work Place"),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: editStartController,
                  decoration: const InputDecoration(labelText: "Start Date"),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: editEndController,
                        enabled: !editIsPresent,
                        decoration:
                            const InputDecoration(labelText: "End Date"),
                      ),
                    ),
                    Checkbox(
                      value: editIsPresent,
                      onChanged: (val) {
                        setStateDialog(() {
                          editIsPresent = val ?? false;
                          if (editIsPresent) editEndController.clear();
                        });
                      },
                    ),
                    const Text("Present"),
                  ],
                ),
                const SizedBox(height: 12),
                if (exp["proofs"] != null)
                  Wrap(
                    spacing: 8,
                    children: List.generate(exp["proofs"].length, (i) {
                      final proof = exp["proofs"][i];
                      return proof["url"].toString().endsWith(".pdf")
                          ? InkWell(
                              onTap: () => _openProofLink(proof["url"]),
                              child: const Text(
                                "📄 Current Proof",
                                style: TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            )
                          : Image.network(proof["url"],
                              height: 60, width: 60, fit: BoxFit.cover);
                    }),
                  ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (newProofFiles.length >= 3) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text("You can only upload up to 3 files.")),
                      );
                      return;
                    }
                    final picked =
                        await _picker.pickImage(source: ImageSource.gallery);
                    if (picked != null) {
                      final bytes = await picked.readAsBytes();
                      setStateDialog(() {
                        newProofFiles.add(picked);
                        newProofBytes.add(bytes);
                      });
                    }
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text("Replace Proofs"),
                ),
                if (newProofFiles.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: List.generate(newProofFiles.length, (i) {
                      return Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey.shade200,
                        child: !newProofFiles[i].name.endsWith(".pdf")
                            ? Image.memory(newProofBytes[i], fit: BoxFit.cover)
                            : const Center(
                                child: Icon(Icons.picture_as_pdf,
                                    color: Colors.red),
                              ),
                      );
                    }),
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
                  await _repo.updateExperience(
                    id: exp["id"],
                    companyName: editCompanyController.text.trim(),
                    position: editPositionController.text.trim(),
                    description: editDescController.text.trim(),
                    workPlace: editWorkPlace!,
                    startDate: editStartController.text.trim(),
                    endDate: editIsPresent
                        ? "Present"
                        : editEndController.text.trim(),
                    proofFiles: kIsWeb
                        ? []
                        : newProofFiles.map((f) => File(f.path)).toList(),
                    proofBytes: kIsWeb ? newProofBytes : [],
                    proofFileNames: kIsWeb
                        ? newProofFiles.map((f) => f.name).toList()
                        : [],
                  );

                  if (!mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Experience updated ✅")),
                  );
                  _fetchExperience();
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Step 4: Add Experience",
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                ExperienceFormWidget(
                  companyController: companyController,
                  positionController: positionController,
                  descController: descController,
                  startDateController: startDateController,
                  endDateController: endDateController,
                  selectedWorkPlace: selectedWorkPlace,
                  allowedWorkPlaces: allowedWorkPlaces,
                  isPresent: _isPresent,
                  isLoading: _isLoading,
                  proofFiles: _proofFiles,
                  proofBytes: _proofBytes,
                  onWorkPlaceChanged: (val) =>
                      setState(() => selectedWorkPlace = val),
                  onPresentChanged: (val) => setState(() {
                    _isPresent = val ?? false;
                    if (_isPresent) endDateController.clear();
                  }),
                  onPickStartDate: () => _pickDate(startDateController),
                  onPickEndDate: () => _pickDate(endDateController, isEnd: true),
                  onShowPickerOptions: _showPickerOptions,
                  onRemoveProof: _removeProof,
                  onSubmit: _submitForm,
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          if (_experienceList.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Your Experiences",
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ..._experienceList.map((exp) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text("${exp["position"]} @ ${exp["companyName"]}"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${exp["startDate"]} → ${exp["endDate"]}"),
                            if (exp["workPlace"] != null)
                              Text("Work Place: ${exp["workPlace"]}"),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showEditDialog(exp),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteExperience(exp["id"]),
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
}
