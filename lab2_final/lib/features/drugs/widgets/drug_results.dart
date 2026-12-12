import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/error_view.dart';
import '../../../core/ui/loading_view.dart';
import '../../../core/ui/message_view.dart';
import '../drug.dart';
import '../drugs_model.dart';
import 'stale_banner.dart';

/// The four states of the search, plus the hint before anything is typed.
class DrugResults extends StatelessWidget {
  const DrugResults({super.key, required this.onTap, this.selectedId});

  final ValueChanged<Drug> onTap;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<DrugsModel>();
    if (model.loading) return const LoadingView();
    if (model.error case final error?) {
      return ErrorView(error: error, onRetry: model.retry);
    }
    if (model.isIdle) {
      return const MessageView(
        icon: Icons.medication_outlined,
        title: 'Find a drug',
        text: 'Type a brand or generic name, for example "ibuprofen".',
      );
    }
    if (model.items.isEmpty) {
      return MessageView(
        icon: Icons.search_off,
        title: 'Nothing found',
        text: 'No drug matches "${model.query}". Check the spelling.',
      );
    }
    return Column(
      children: [
        if (model.fromCache) StaleBanner(onRetry: model.retry),
        Expanded(
          child: _DrugList(model: model, onTap: onTap, selectedId: selectedId),
        ),
      ],
    );
  }
}

class _DrugList extends StatelessWidget {
  const _DrugList({required this.model, required this.onTap, this.selectedId});

  final DrugsModel model;
  final ValueChanged<Drug> onTap;
  final String? selectedId;

  /// After a failed page the nurse decides when to try again.
  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 300 && model.moreError == null) {
      model.loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final items = model.items;
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ListView.builder(
        itemCount: items.length + (model.hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == items.length) return _MoreFooter(model: model);
          final drug = items[i];
          return ListTile(
            selected: drug.id == selectedId,
            title: Text(
              drug.brandName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              // many makers sell a drug under the same name
              [drug.genericName, ?drug.manufacturer].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => onTap(drug),
          );
        },
      ),
    );
  }
}

class _MoreFooter extends StatelessWidget {
  const _MoreFooter({required this.model});

  final DrugsModel model;

  @override
  Widget build(BuildContext context) {
    if (model.loadingMore) {
      return const Padding(padding: EdgeInsets.all(16), child: LoadingView());
    }
    final error = model.moreError;
    return TextButton(
      onPressed: model.loadMore,
      child: Text(
        error == null ? 'Load more' : '${describeError(error).title}. Retry',
      ),
    );
  }
}
