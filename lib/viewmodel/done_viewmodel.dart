import 'package:flutter/foundation.dart';

import '../models/stats.dart';

class DoneViewModel extends ChangeNotifier {
  DoneViewModel(this.stats, {this.userName = 'Awais'});

  final Stats stats;
  final String userName;

  String get title => 'Shabash, $userName!';
  String get subtitle =>
      'Aap ne apna kaam waqt par mukammal kiya. Aise hi lage rahein!';
}
