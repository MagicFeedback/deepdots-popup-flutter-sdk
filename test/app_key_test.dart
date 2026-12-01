import 'package:deepdots_popups/deepdots_popups.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// DD-592: una sola clave de app para analytics, popups y contactos.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.deepdots/popups');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Map initArgs() =>
      calls.firstWhere((c) => c.method == 'init').arguments as Map;

  test('key alone fills publicKey and analytics', () async {
    await DeepdotsPopups.init(key: 'app-1');
    expect(initArgs()['publicKey'], 'app-1');
    expect(initArgs()['analyticsPublicKey'], 'app-1');
    expect(initArgs()['analyticsIntegration'], 'app-1');
  });

  test('old keys win over key', () async {
    await DeepdotsPopups.init(
        key: 'app-1',
        publicKey: 'pk-old',
        analyticsPublicKey: 'prod-old',
        analyticsIntegration: 'int-old');
    expect(initArgs()['publicKey'], 'pk-old');
    expect(initArgs()['analyticsPublicKey'], 'prod-old');
    expect(initArgs()['analyticsIntegration'], 'int-old');
  });

  test('the 3 old keys alone work as before', () async {
    await DeepdotsPopups.init(
        publicKey: 'pk-old',
        analyticsPublicKey: 'prod-old',
        analyticsIntegration: 'int-old');
    expect(initArgs()['publicKey'], 'pk-old');
    expect(initArgs()['analyticsIntegration'], 'int-old');
  });

  test('key with only the old popup key still fills analytics', () async {
    await DeepdotsPopups.init(key: 'app-1', publicKey: 'pk-old');
    expect(initArgs()['publicKey'], 'pk-old');
    expect(initArgs()['analyticsPublicKey'], 'app-1');
  });

  test('without any key init throws', () async {
    expect(() => DeepdotsPopups.init(), throwsArgumentError);
  });
}
