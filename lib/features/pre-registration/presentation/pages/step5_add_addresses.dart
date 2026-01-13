import 'package:flutter/material.dart';
import 'package:my_app/features/pre-registration/presentation/repository/address_repository.dart';
import 'package:my_app/features/pre-registration/presentation/widgets/addresses_form_widget.dart';

class Step5AddAddresses extends StatefulWidget {
  final VoidCallback onNext;

  const Step5AddAddresses({super.key, required this.onNext});

  @override
  State<Step5AddAddresses> createState() => _Step5AddAddressesState();
}

class _Step5AddAddressesState extends State<Step5AddAddresses> {
  final AddressRepository _addressRepo = AddressRepository();

  List<Map<String, dynamic>> _addresses = [];
  bool isLoading = true;

  // Controllers
  final TextEditingController _blkLotController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _cityIdController = TextEditingController();
  final TextEditingController _barangayIdController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();
  final TextEditingController _displayAddressController = TextEditingController();

  String _selectedType = "present";
  String? _editingAddressId;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    setState(() => isLoading = true);
    try {
      final data = await _addressRepo.getAddresses();
      setState(() => _addresses = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch addresses: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _saveAddress() async {
    try {
      if (_editingAddressId == null) {
        await _addressRepo.addAddress(
          addressType: _selectedType,
          blkLotNumber: _blkLotController.text.trim(),
          streetName: _streetController.text.trim(),
          cityId: _cityIdController.text.trim(),
          barangayId: _barangayIdController.text.trim(),
          zipCode: _zipCodeController.text.trim(),
          displayAddress: _displayAddressController.text.trim(),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Address added successfully")),
        );
      } else {
        await _addressRepo.updateAddress(_editingAddressId!, {
          "addressType": _selectedType,
          "blkLotNumber": _blkLotController.text.trim(),
          "streetName": _streetController.text.trim(),
          "cityId": _cityIdController.text.trim(),
          "barangayId": _barangayIdController.text.trim(),
          "zipCode": _zipCodeController.text.trim(),
          "displayAddress": _displayAddressController.text.trim(),
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Address updated successfully")),
        );
      }
      _resetForm();
      await _loadAddresses();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Save failed: $e")),
      );
    }
  }

  void _resetForm() {
    setState(() {
      _editingAddressId = null;
      _blkLotController.clear();
      _streetController.clear();
      _cityIdController.clear();
      _barangayIdController.clear();
      _zipCodeController.clear();
      _displayAddressController.clear();
      _selectedType = "present";
    });
  }

  void _startEdit(Map<String, dynamic> addr) {
    setState(() {
      _editingAddressId = addr["id"];
      _blkLotController.text = addr["blkLotNumber"] ?? "";
      _streetController.text = addr["streetName"] ?? "";
      _cityIdController.text = addr["cityId"] ?? "";
      _barangayIdController.text = addr["barangayId"] ?? "";
      _zipCodeController.text = addr["zipCode"] ?? "";
      _displayAddressController.text = addr["displayAddress"] ?? "";
      _selectedType = addr["addressType"] ?? "present";
    });
  }

  Future<void> _deleteAddress(String addressId) async {
    try {
      await _addressRepo.deleteAddress(addressId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Address deleted successfully")),
      );
      await _loadAddresses();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Delete failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMaxed = _addresses.length >= 2;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Headline
          Text(
            "Step 5: Add Addresses",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          // 🔹 Direct form
          AddressesFormWidget(
            blkLotController: _blkLotController,
            streetController: _streetController,
            cityIdController: _cityIdController,
            barangayIdController: _barangayIdController,
            zipCodeController: _zipCodeController,
            displayAddressController: _displayAddressController,
            selectedType: _selectedType,
            onTypeChanged: (val) => setState(() => _selectedType = val),
            onUpload: isMaxed ? null : _saveAddress,
            buttonText:
                _editingAddressId == null ? "Add Address" : "Update Address",
            isDisabled: isMaxed,
          ),
          if (_editingAddressId != null)
            TextButton(
              onPressed: _resetForm,
              child: const Text("Cancel"),
            ),
          if (isMaxed)
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text(
                "You can only add up to 2 addresses (Present & Permanent).",
                style: TextStyle(color: Colors.red),
              ),
            ),

          const SizedBox(height: 24),

          // 🔹 List
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else
            ..._addresses.map((addr) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text(addr["displayAddress"] ?? ""),
                  subtitle: Text(
                      "${addr["addressType"]?.toUpperCase()} • ${addr["zipCode"] ?? ""}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _startEdit(addr),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteAddress(addr["id"]),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
