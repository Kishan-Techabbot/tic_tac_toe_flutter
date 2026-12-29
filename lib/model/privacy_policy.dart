/// The full privacy policy, readable offline.
abstract final class PrivacyPolicy {
  static const updated = 'December 28, 2026';
  static const intro =
      'This policy covers the mobile game Tic Tac Toe. In short: we do not collect any information about you ourselves. The Android version shows ads from Google AdMob, which needs some information from your device to do so.';
  static const sections = [
    (
      'What stays on your phone',
      'The game saves the player names you type, your chosen characters, your settings, and your wins, losses and draws. This is stored only inside the app on your phone so the game can remember it. We cannot see it. You do not have to use your real name.',
    ),
    (
      'What we collect',
      'We collect nothing ourselves. There is no account and no analytics, and the game never sends your names, settings or results to us or to anyone else. The game also works without the internet.',
    ),
    (
      'Ads',
      'The Android version shows ads from Google AdMob. To show ads, count them and prevent fraud, Google may collect and share your IP address (which can show your approximate location), device information, how you interact with the ads, and diagnostic information such as crashes. We ask Google to treat every player as a child: ads are not personalised, are limited to content for general audiences, and the game does not have access to your advertising ID. An ad can open a website or store page run by someone else. Google explains how it uses information at https://policies.google.com/technologies/partner-sites. The iPhone and iPad version has no ads.',
    ),
    (
      'Permissions',
      'On Android the game uses the vibration permission, only to make the phone buzz during play. You can turn vibration off in Settings. It uses internet access only to show ads. It never asks for your location, contacts, camera, microphone, photos or files.',
    ),
    (
      'Keeping and deleting your information',
      'Saved information stays until you remove it. Reset Game in Settings erases the player names, chosen characters and statistics. To erase everything, including your settings, uninstall the app. On an iPhone or iPad, a device backup that you make with Apple may contain a copy, and you control it in your Apple settings.',
    ),
    (
      'Children',
      'The game is suitable for all ages. We do not collect information from anyone, including children. Ads are requested as described under Ads, with settings meant for children. There is no chat, no purchases and no contact with other people online.',
    ),
    (
      'App stores',
      'Google Play and the App Store handle downloads and may process information under their own privacy policies.',
    ),
    (
      'Changes and contact',
      'If this policy changes, the new version will appear here with a new date. For questions, use the developer contact shown on the store page of Tic Tac Toe.',
    ),
  ];
}
