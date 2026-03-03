import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/services/providers.dart';

class SubmitClaimScreen extends ConsumerStatefulWidget {
  const SubmitClaimScreen({super.key});

  @override
  ConsumerState<SubmitClaimScreen> createState() => _SubmitClaimScreenState();
}

class _SubmitClaimScreenState extends ConsumerState<SubmitClaimScreen> {
  final _form = GlobalKey<FormState>();
  String _type = 'breeding';
  final _subtype = TextEditingController();
  final _title = TextEditingController();
  final _species = TextEditingController();
  final _notes = TextEditingController();
  final _requested = TextEditingController(text: '0');
  final _proofLink = TextEditingController();
  final _photoUrls = TextEditingController();
  DateTime _date = DateTime.now();
  bool _loading = false;

  @override
  void dispose() {
    _subtype.dispose();
    _title.dispose();
    _species.dispose();
    _notes.dispose();
    _requested.dispose();
    _proofLink.dispose();
    _photoUrls.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: _date,
    );
    if (result != null) setState(() => _date = result);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _loading = true);
    try {
      await ref.read(firestoreServiceProvider).submitClaim({
        'uid': uid,
        'type': _type,
        'subtype': _subtype.text.trim(),
        'requestedPoints': int.parse(_requested.text.trim()),
        'details': {
          'title': _title.text.trim(),
          'speciesOrPlant': _species.text.trim(),
          'notes': _notes.text.trim(),
          'date': DateFormat('yyyy-MM-dd').format(_date),
        },
        'proof': {
          'photoUrls': _photoUrls.text.trim().isEmpty
              ? <String>[]
              : _photoUrls.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
          'link': _proofLink.text.trim(),
        },
        'status': 'pending',
        'review': {
          'reviewedBy': null,
          'reviewedAt': null,
          'reason': null,
          'finalPoints': 0,
        },
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Claim submitted.')));
        _form.currentState!.reset();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Claim')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            children: [
              DropdownButtonFormField(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'breeding', child: Text('Breeding')),
                  DropdownMenuItem(value: 'plant', child: Text('Plant')),
                ],
                onChanged: _loading ? null : (v) => setState(() => _type = v!),
              ),
              TextFormField(controller: _subtype, decoration: const InputDecoration(labelText: 'Subtype')),
              TextFormField(controller: _title, decoration: const InputDecoration(labelText: 'Title'), validator: (v) => v!.isEmpty ? 'Required' : null),
              TextFormField(controller: _species, decoration: const InputDecoration(labelText: 'Species / Plant')),
              TextFormField(controller: _notes, decoration: const InputDecoration(labelText: 'Notes')),
              TextFormField(
                controller: _requested,
                decoration: const InputDecoration(labelText: 'Requested points'),
                keyboardType: TextInputType.number,
                validator: (v) => int.tryParse(v ?? '') == null ? 'Must be integer' : null,
              ),
              TextFormField(controller: _proofLink, decoration: const InputDecoration(labelText: 'Proof link')),
              TextFormField(controller: _photoUrls, decoration: const InputDecoration(labelText: 'Photo URLs (comma-separated)')),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Date: ${DateFormat('yyyy-MM-dd').format(_date)}'),
                  TextButton(onPressed: _loading ? null : _pickDate, child: const Text('Pick date')),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _loading ? null : _submit, child: Text(_loading ? 'Submitting...' : 'Submit')),
            ],
          ),
        ),
      ),
    );
  }
}
