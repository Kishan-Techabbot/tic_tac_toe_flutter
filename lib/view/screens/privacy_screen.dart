import 'package:flutter/material.dart';

import '../../model/privacy_policy.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final r = context.r, p = context.skin.palette;
    return PageFrame(
      title: 'Privacy policy',
      child: CenteredScroll(
        top: true,
        padding: contentPadding(context),
        builder: (context, _) => Panel(
          padding: EdgeInsets.fromLTRB(r(1.2), r(1.2), r(1.2), r(1.4)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped(r(.5), [
              const Txt(PrivacyPolicy.intro, line: 1.4),
              Txt.small('Last updated: ${PrivacyPolicy.updated}', color: p.dim),
              for (final (title, text) in PrivacyPolicy.sections) ...[
                Padding(
                  padding: EdgeInsets.only(top: r(.7)),
                  child: Semantics(
                    header: true,
                    child: Txt(
                      title,
                      size: 1.15,
                      weight: FontWeight.w800,
                      color: p.accent,
                    ),
                  ),
                ),
                Txt(text, line: 1.4),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
