// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../data/environment_constants.dart';
import '../utils/fluffy_chat_tester.dart';

Future<void> finalLogout(WidgetTester widgetTester) =>
    widgetTester.startFluffyChatTest().then((tester) => tester.logout());

extension AuthFlows on FluffyChatTester {
  Future<void> initCryptoIdentity({String username = user1Name}) async {
    final passphrase = userPassphrases[username];
    if (passphrase != null) {
      await waitFor('Restore Crypto Identity');
      await enterText(TextField, passphrase);
      await tapOn('Unlock');
    } else {
      await waitFor('Set Up Crypto Identity');
      await enterText(TextField, passphrase1, index: 0);
      await enterText(TextField, passphrase1, index: 1);
      await tapOn('Continue');
      await tapOn('Continue');
      userPassphrases[username] = passphrase1;
    }
  }

  Future<void> login({
    String username = user1Name,
    String password = user1Pw,
  }) async {
    await tapOn(const Key('intro_sign_in_button'));
    await enterText(const Key('login_homeserver_field'), 'http://$homeserver');
    await enterText(const Key('login_username_field'), username);
    await enterText(const Key('login_password_field'), password);
    await tapOn(const Key('login_button'));
  }

  Future<void> logout() async {
    await ensureLoggedIn();
    await tapOn(Key('accounts_and_settings_buttons'));
    await tapOn('Settings');
    await scrollUntilVisible('Logout');
    await tapOn('Logout');
    await tapOn(Key('ok_cancel_alert_dialog_ok_button'));
    await waitFor(const Key('intro_sign_in_button'));
  }

  Future<void> skipNoNotificationsDialog() async {
    // Without Firebase the warning only shows after the FCM token request
    // fails, a few seconds after the login.
    if (await isVisible(
      'Push notifications not available',
      timeout: const Duration(seconds: 10),
    )) {
      await tapOn('Do not show again');
    }
  }

  static final Map<String, String> userPassphrases = {};

  Future<bool> ensureLoggedIn() async {
    final loggedOut = await isVisible(
      const Key('intro_sign_in_button'),
      timeout: const Duration(seconds: 10),
    );
    if (loggedOut == false) return false;

    await login();
    await initCryptoIdentity();

    await skipNoNotificationsDialog();
    return true;
  }
}
