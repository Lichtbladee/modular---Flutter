import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ExperienceFormWidget extends StatelessWidget {
  final TextEditingController companyController;
  final TextEditingController positionController;
  final TextEditingController descController;
  final TextEditingController startDateController;
  final TextEditingController endDateController;
  final String? selectedWorkPlace;
  final List<String> allowedWorkPlaces;

  final bool isPresent;
  final bool isLoading;

  // Proofs
  final List<XFile> proofFiles;
  final List<Uint8List> proofBytes;

  final ValueChanged<String?> onWorkPlaceChanged;
  final ValueChanged<bool?> onPresentChanged;
  final VoidCallback onPickStartDate;
  final VoidCallback onPickEndDate;
  final VoidCallback onShowPickerOptions;
  final void Function(int) onRemoveProof;
  final VoidCallback onSubmit;

  const ExperienceFormWidget({
    super.key,
    required this.companyController,
    required this.positionController,
    required this.descController,
    required this.startDateController,
    required this.endDateController,
    required this.selectedWorkPlace,
    required this.allowedWorkPlaces,
    required this.isPresent,
    required this.isLoading,
    required this.proofFiles,
    required this.proofBytes,
    required this.onWorkPlaceChanged,
    required this.onPresentChanged,
    required this.onPickStartDate,
    required this.onPickEndDate,
    required this.onShowPickerOptions,
    required this.onRemoveProof,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(companyController, "Company Name"),
        const SizedBox(height: 16),

        _buildTextField(positionController, "Position"),
        const SizedBox(height: 16),

        TextFormField(
          controller: descController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: "Description",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),

        DropdownButtonFormField<String>(
          value: selectedWorkPlace,
          items: allowedWorkPlaces
              .map((w) => DropdownMenuItem(value: w, child: Text(w)))
              .toList(),
          onChanged: onWorkPlaceChanged,
          decoration: const InputDecoration(
            labelText: "Work Place",
            border: OutlineInputBorder(),
          ),
          validator: (val) => val == null ? "Please select work place" : null,
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: startDateController,
          readOnly: true,
          onTap: onPickStartDate,
          decoration: const InputDecoration(
            labelText: "Start Date",
            suffixIcon: Icon(Icons.calendar_today),
            border: OutlineInputBorder(),
          ),
          validator: (val) =>
              val == null || val.isEmpty ? "Please select start date" : null,
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: endDateController,
                readOnly: true,
                enabled: !isPresent,
                onTap: isPresent ? null : onPickEndDate,
                decoration: const InputDecoration(
                  labelText: "End Date",
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (isPresent) return null;
                  if (val == null || val.isEmpty) {
                    return "Please select end date";
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Checkbox(
              value: isPresent,
              onChanged: onPresentChanged,
            ),
            const Text("Present"),
          ],
        ),
        const SizedBox(height: 24),

        // Proof upload
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text("Proofs (min 1, max 3)"),
                trailing: IconButton(
                  icon: const Icon(Icons.upload_file),
                  onPressed: onShowPickerOptions,
                ),
              ),
              if (proofFiles.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(proofFiles.length, (i) {
                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey.shade200,
                            image: _getImageProvider(
                                      bytes: proofBytes[i],
                                      file: proofFiles[i],
                                    ) !=
                                    null
                                ? DecorationImage(
                                    image: _getImageProvider(
                                      bytes: proofBytes[i],
                                      file: proofFiles[i],
                                    )!,
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: !proofFiles[i].name.endsWith(".pdf")
                              ? null
                              : const Center(
                                  child: Icon(Icons.picture_as_pdf,
                                      size: 40, color: Colors.red)),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => onRemoveProof(i),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        )
                      ],
                    );
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 30),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text("Save Experience"),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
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

  ImageProvider? _getImageProvider({
    Uint8List? bytes,
    XFile? file,
  }) {
    if (bytes != null) return MemoryImage(bytes);
    if (file != null && !kIsWeb) return FileImage(File(file.path));
    return null;
  }
}
