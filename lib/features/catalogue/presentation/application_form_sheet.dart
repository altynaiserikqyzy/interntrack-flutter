import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:interntrack_flutter/core/api/api_exception.dart';
import 'package:interntrack_flutter/core/domain/application_actions.dart';
import 'package:interntrack_flutter/core/domain/internship_reference.dart';

class ApplicationFormSheet extends StatefulWidget {
  const ApplicationFormSheet({super.key, required this.internship});

  final InternshipReference internship;

  @override
  State<ApplicationFormSheet> createState() => _ApplicationFormSheetState();
}

class _ApplicationFormSheetState extends State<ApplicationFormSheet> {
  final TextEditingController _coverLetterController = TextEditingController();

  @override
  void dispose() {
    _coverLetterController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final actions = context.read<ApplicationActions>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await actions.apply(
        internship: widget.internship,
        coverLetter: _coverLetterController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Application submitted successfully.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.select<ApplicationActions, bool>(
      (actions) => actions.isSubmitting,
    );
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Apply for ${widget.internship.title}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _coverLetterController,
              minLines: 3,
              maxLines: 5,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Cover letter (optional)',
                hintText: 'Tell the team why you are interested…',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: isSubmitting ? null : _submit,
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit application'),
            ),
          ],
        ),
      ),
    );
  }
}
