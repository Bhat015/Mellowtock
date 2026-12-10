import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A local interruption before adult-facing actions, not identity verification
/// or verifiable parental consent. Answers are never stored or transmitted.
Future<bool> confirmGrownUp(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => const _GrownUpGate(),
    ) ??
    false;

class _GrownUpGate extends StatefulWidget {
  const _GrownUpGate();

  @override
  State<_GrownUpGate> createState() => _GrownUpGateState();
}

class _GrownUpGateState extends State<_GrownUpGate> {
  final _answer = TextEditingController();
  final _focus = FocusNode();
  late final int _left = 7 + math.Random().nextInt(6);
  late final int _right = 6 + math.Random().nextInt(7);
  bool _incorrect = false;

  @override
  void dispose() {
    _answer.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    if (int.tryParse(_answer.text.trim()) == _left * _right) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _incorrect = true);
    _answer.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('For grown-ups'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Please ask a grown-up to continue.'),
          const SizedBox(height: 16),
          Semantics(
            label: 'What is $_left multiplied by $_right?',
            excludeSemantics: true,
            child: Text('What is $_left × $_right?'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _answer,
            focusNode: _focus,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Answer',
              errorText: _incorrect ? 'Please try again.' : null,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Back to play'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Continue')),
    ],
  );
}
