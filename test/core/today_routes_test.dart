import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gansey/core/router.dart';

void main() {
  // The today screen is a full-screen route above the tab shell. A page
  // pushed from it must live outside the shell too: a shell route would go
  // in the shell's navigator, underneath the today screen, so the user sees
  // nothing happen or a blank page (#60).
  test('pages opened from the today screen are outside the tab shell', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(routerProvider);

    for (final path in ['/today/item/1', '/today/new-outfit']) {
      final match = router.configuration.findMatch(Uri.parse(path));
      expect(match.isError, isFalse, reason: path);
      expect(match.matches.whereType<ShellRouteMatch>(), isEmpty,
          reason: '$path must not be inside the shell');
      expect((match.matches.first.route as GoRoute).path, '/today',
          reason: '$path must sit on top of the today screen');
    }
  });
}
