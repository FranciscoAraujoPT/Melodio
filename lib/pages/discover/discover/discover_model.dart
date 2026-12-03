import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'discover_widget.dart' show DiscoverWidget;
import 'package:flutter/material.dart';

class DiscoverModel extends FlutterFlowModel<DiscoverWidget> {
  ///  Local state fields for this page.

  FeedFiltersStruct? filters;
  void updateFiltersStruct(Function(FeedFiltersStruct) updateFn) {
    updateFn(filters ??= FeedFiltersStruct());
  }

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Bottom Sheet - filters_discovery] action in IconButton widget.
  FeedFiltersStruct? newFilters;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
