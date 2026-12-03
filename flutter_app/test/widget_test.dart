mkdir -p flutter_app/test

cat > flutter_app/test/widget_test.dart <<'EOF'
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meng_bokprae_roeung/app.dart';

void main() {
  testWidgets('MengDubApp loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MengDubApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
EOF