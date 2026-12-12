import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../photo_store.dart';

class TaskPhoto extends StatefulWidget {
  const TaskPhoto({super.key, required this.name});

  final String name;

  @override
  State<TaskPhoto> createState() => _TaskPhotoState();
}

class _TaskPhotoState extends State<TaskPhoto> {
  late Future<File?> _file = context.read<PhotoStore>().find(widget.name);

  @override
  void didUpdateWidget(TaskPhoto old) {
    super.didUpdateWidget(old);
    if (old.name != widget.name) {
      _file = context.read<PhotoStore>().find(widget.name);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: FutureBuilder(
      future: _file,
      builder: (context, snapshot) => switch (snapshot.data) {
        final file? => Image.file(
          file,
          height: 200,
          fit: BoxFit.cover,
          semanticLabel: 'Photo of the package',
          errorBuilder: (_, _, _) => const Text('The photo cannot be shown.'),
        ),
        null => const Text('Package photo: saved on another device.'),
      },
    ),
  );
}
