import 'package:flutter/material.dart';

class AddressFormWidget extends StatelessWidget {
  final TextEditingController addressController;
  final TextEditingController tinController;

  const AddressFormWidget({
    super.key,
    required this.addressController,
    required this.tinController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: addressController,
          decoration: const InputDecoration(
            labelText: "Address (Required)",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: tinController,
          decoration: const InputDecoration(
            labelText: "TIN ID (Optional)",
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
