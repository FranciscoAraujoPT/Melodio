import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/components/empty_states/empty_state_no_artists/empty_state_no_artists_widget.dart';
import '/components/post/filters_discovery/filters_discovery_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'discover_widget.dart' show DiscoverWidget;
import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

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
