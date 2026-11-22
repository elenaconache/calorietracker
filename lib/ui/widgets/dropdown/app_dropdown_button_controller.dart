import 'package:material_ui/material_ui.dart';
import 'package:injectable/injectable.dart';

@injectable
class AppDropdownButtonController {
  final ValueNotifier<bool> isOpen = ValueNotifier(false);
}
