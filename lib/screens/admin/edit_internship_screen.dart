import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/internship_type.dart';

class EditInternshipScreen extends StatefulWidget {
  final InternshipType internship;

  const EditInternshipScreen({super.key, required this.internship});

  @override
  State<EditInternshipScreen> createState() => _EditInternshipScreenState();
}

class _EditInternshipScreenState extends State<EditInternshipScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _titleController;
  late TextEditingController _imageController;
  late TextEditingController _shortDescController;
  late TextEditingController _fullDescController;
  late TextEditingController _priceController;
  late TextEditingController _durationController;
  late TextEditingController _rulesController;
  late String _selectedStatus;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.internship.name);
    _titleController = TextEditingController(text: widget.internship.title);
    _imageController = TextEditingController(text: widget.internship.imageUrl);
    _shortDescController = TextEditingController(text: widget.internship.shortDescription);
    _fullDescController = TextEditingController(text: widget.internship.fullDescription);
    _priceController = TextEditingController(text: widget.internship.price.toString());
    _durationController = TextEditingController(text: widget.internship.duration);
    _rulesController = TextEditingController(text: widget.internship.rules);
    _selectedStatus = widget.internship.status;
  }

  Future<void> _updateInternship() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    await DatabaseHelper.instance.updateInternship(
      id: widget.internship.id!,
      name: _nameController.text.trim(),
      title: _titleController.text.trim(),
      imageUrl: _imageController.text.trim(),
      shortDescription: _shortDescController.text.trim(),
      fullDescription: _fullDescController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      duration: _durationController.text.trim(),
      rules: _rulesController.text.trim(),
      status: _selectedStatus,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Internship updated!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Internship')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.label)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title', prefixIcon: Icon(Icons.title)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(labelText: 'Image URL', prefixIcon: Icon(Icons.image)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _shortDescController,
                decoration: const InputDecoration(labelText: 'Short Description'),
                maxLines: 3,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fullDescController,
                decoration: const InputDecoration(labelText: 'Full Description'),
                maxLines: 5,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || double.tryParse(v) == null ? 'Invalid' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(labelText: 'Duration'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rulesController,
                decoration: const InputDecoration(labelText: 'Rules'),
                maxLines: 3,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'active', child: Text('Active')),
                  DropdownMenuItem(value: 'hidden', child: Text('Hidden')),
                ],
                onChanged: (v) => setState(() => _selectedStatus = v!),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _updateInternship,
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Update Internship', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _imageController.dispose();
    _shortDescController.dispose();
    _fullDescController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _rulesController.dispose();
    super.dispose();
  }
}