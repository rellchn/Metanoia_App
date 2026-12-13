import 'package:flutter/foundation.dart';

import '../models/nasabah.dart';
import 'token_storage.dart';

class Session {
  Session._();

  static final ValueNotifier<Nasabah?> nasabah = ValueNotifier<Nasabah?>(null);

  static Nasabah? get current => nasabah.value;

  static void setNasabah(Nasabah? value) {
    nasabah.value = value;
  }

  static Future<void> clear({TokenStorage? tokenStorage}) async {
    nasabah.value = null;
    await (tokenStorage ?? TokenStorage.instance).clearToken();
  }
}
