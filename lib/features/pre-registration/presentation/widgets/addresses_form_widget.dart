import 'package:flutter/material.dart';

class AddressesFormWidget extends StatelessWidget {
  final TextEditingController blkLotController;
  final TextEditingController streetController;
  final TextEditingController cityIdController;
  final TextEditingController barangayIdController;
  final TextEditingController zipCodeController;
  final TextEditingController displayAddressController;

  final String selectedType;
  final ValueChanged<String> onTypeChanged;
  final VoidCallback? onUpload;
  final String buttonText;
  final bool isDisabled;

  const AddressesFormWidget({
    super.key,
    required this.blkLotController,
    required this.streetController,
    required this.cityIdController,
    required this.barangayIdController,
    required this.zipCodeController,
    required this.displayAddressController,
    required this.selectedType,
    required this.onTypeChanged,
    required this.onUpload,
    this.buttonText = "Save Address",
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          value: selectedType,
          items: const [
            DropdownMenuItem(value: "present", child: Text("Present Address")),
            DropdownMenuItem(value: "permanent", child: Text("Permanent Address")),
          ],
          onChanged: (val) {
            if (val != null) onTypeChanged(val);
          },
          decoration: const InputDecoration(
            labelText: "Address Type",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: blkLotController,
          decoration: const InputDecoration(
            labelText: "Blk / Lot Number",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: streetController,
          decoration: const InputDecoration(
            labelText: "Street Name",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: cityIdController,
          decoration: const InputDecoration(
            labelText: "City ID",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: barangayIdController,
          decoration: const InputDecoration(
            labelText: "Barangay ID",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: zipCodeController,
          decoration: const InputDecoration(
            labelText: "Zip Code",
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: displayAddressController,
          decoration: const InputDecoration(
            labelText: "Display Address",
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: isDisabled ? null : onUpload,
          child: Text(buttonText),
        ),
      ],
    );
  }
}
