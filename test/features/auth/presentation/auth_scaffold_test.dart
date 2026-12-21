import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/glass_back_button.dart';
import 'package:bravynix_school_erp/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('the step heading is a heading for a screen reader, the subtitle is not', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      const Scaffold(
        body: AuthHeading(title: 'Welcome back', subtitle: 'Enter your email.'),
      ),
    );
    expect(tester.getSemantics(find.text('Welcome back')), isSemantics(label: 'Welcome back', isHeader: true));
    expect(
      tester.getSemantics(find.text('Enter your email.')),
      isSemantics(label: 'Enter your email.', isHeader: false),
    );
    handle.dispose();
  });

  testWidgets('the status bar icons are dark: the page is the light aurora', (tester) async {
    await tester.pumpApp(const AuthScaffold(child: Text('Step')));
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.descendant(
        of: find.byType(AuthScaffold),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      ),
    );
    expect(region.value.statusBarIconBrightness, Brightness.dark);
    expect(contrast(AppColors.ink, AppColors.canvas), greaterThan(7), reason: 'dark icons read on the light page');
  });

  testWidgets('with a back handler the logo is replaced by the shared back disc, which can be shut', (tester) async {
    var backs = 0;
    Future<void> pump({required bool enabled}) => tester.pumpApp(
      AuthScaffold(
        onBack: () => backs += 1,
        backTooltip: 'Use a different email',
        backEnabled: enabled,
        child: const Text('Step'),
      ),
    );
    await pump(enabled: true);
    expect(find.byType(GlassBackButton), findsOneWidget);
    await tester.tap(find.byTooltip('Use a different email'));
    expect(backs, 1);
    await pump(enabled: false);
    await tester.tap(find.byTooltip('Use a different email'), warnIfMissed: false);
    expect(backs, 1);
    expect(tester.widget<GlassBackButton>(find.byType(GlassBackButton)).onPressed, isNull);
  });

  testWidgets('without a back handler it shows the logo tile and no back button', (tester) async {
    await tester.pumpApp(const AuthScaffold(child: Text('Step')));
    expect(find.byType(GlassBackButton), findsNothing);
    expect(find.byType(AuthLogoTile), findsOneWidget);
  });
}
