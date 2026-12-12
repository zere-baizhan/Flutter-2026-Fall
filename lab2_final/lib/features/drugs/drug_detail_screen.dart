import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/error_view.dart';
import '../../core/ui/loading_view.dart';
import '../auth/auth_model.dart';
import 'drug.dart';
import 'drug_detail_model.dart';
import 'drug_repository.dart';
import 'widgets/drug_facts.dart';

/// Phone: a whole screen. Wide layouts show [DrugDetailView] as a pane.
class DrugDetailScreen extends StatelessWidget {
  const DrugDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Drug')),
    body: SafeArea(child: DrugDetailView(id: id)),
  );
}

class DrugDetailView extends StatelessWidget {
  const DrugDetailView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => DrugDetailModel(
      context.read<DrugRepository>(),
      id,
      onUnauthorized: context.read<AuthModel>().expire,
    )..load(),
    child: Consumer<DrugDetailModel>(
      builder: (context, model, _) => switch ((model.drug, model.error)) {
        (_, final error?) => ErrorView(error: error, onRetry: model.load),
        (final drug?, _) => _DrugPage(drug: drug),
        _ => const LoadingView(),
      },
    ),
  );
}

class _DrugPage extends StatelessWidget {
  const _DrugPage({required this.drug});

  final Drug drug;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(drug.brandName, style: theme.textTheme.headlineSmall),
        Text(drug.genericName, style: theme.textTheme.titleMedium),
        if (drug.manufacturer case final m?) Text(m),
        const SizedBox(height: 16),
        DrugFacts(drug: drug),
      ],
    );
  }
}
