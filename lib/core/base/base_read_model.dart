import 'package:equatable/equatable.dart';

/// A snapshot assembled for one purpose (a reader's voices, the saved
/// choices). Equal by content through `Equatable`: a subclass lists every
/// field in `props`, so a page does not rebuild for an equal snapshot.
abstract class BaseReadModel extends Equatable {
  const BaseReadModel();
}
