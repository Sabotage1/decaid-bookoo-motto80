// Run inside a Decaid checkout at test/plugins/motto_host_contract_test.dart.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:reaprime/src/models/device/grinder_device.dart';
import 'package:reaprime/src/plugins/plugin_ble_registry.dart';
import 'package:reaprime/src/plugins/plugin_manager.dart';
import 'package:reaprime/src/plugins/plugin_package.dart';

import '../helpers/plugin_ble_fixture.dart';
import 'plugin_test_helpers.dart';

const service = '4d543830-0001-4b80-8f00-424f4f4b4f4f';
const rx = '4d543830-0002-4b80-8f00-424f4f4b4f4f';
const tx = '4d543830-0003-4b80-8f00-424f4f4b4f4f';

class MottoTransport extends PluginBleFixtureTransport {
  MottoTransport() : super('AA:BB', services: [service]);

  final requests = <Map<String, dynamic>>[];
  final _payload = <int>[];
  int _sequence = 0;
  int rpm = 700;

  void emit(Map<String, dynamic> data) {
    final bytes = utf8.encode(jsonEncode(data));
    final sequence = _sequence++;
    for (var offset = 0; offset < bytes.length; offset += 12) {
      subscribers[tx]!.call(
        Uint8List.fromList([
          165,
          1,
          sequence & 255,
          sequence >> 8,
          bytes.length & 255,
          bytes.length >> 8,
          offset & 255,
          offset >> 8,
          ...bytes.skip(offset).take(12),
        ]),
      );
    }
  }

  void period({String state = 'IDLE', int gap = 500}) {
    emit({
      'broadcast': {
        'baseInfo': {'releaseVer': 103111020},
        'periodInfo': {
          'devState': state,
          'grindRpm': rpm,
          'bladeGap': gap,
          'feedingRpm': 40,
        },
      },
    });
  }

  @override
  Future<void> write(
    String serviceUuid,
    String characteristicUuid,
    Uint8List data, {
    bool withResponse = true,
    Duration? timeout,
  }) async {
    expect(serviceUuid, service);
    expect(characteristicUuid, rx);
    expect(withResponse, isTrue);
    expect(data.length, inInclusiveRange(9, 20));
    final offset = data[6] + 256 * data[7];
    final total = data[4] + 256 * data[5];
    if (offset == 0) _payload.clear();
    expect(offset, _payload.length);
    _payload.addAll(data.skip(8));
    if (_payload.length != total) return;
    final message = jsonDecode(utf8.decode(_payload)) as Map<String, dynamic>;
    requests.add(message);
    final request = message['request'] as Map<String, dynamic>;
    if (request.containsKey('appHello')) {
      period();
    } else {
      final settings = request['geneSetting']['data'] as Map<String, dynamic>;
      if (settings['grindRpm'] is int) rpm = settings['grindRpm'] as int;
      emit({
        'response': {
          'geneSetting': {'result': 'success', 'data': settings},
        },
      });
      period();
    }
  }
}

void main() {
  final source = Platform.environment['MOTTO_PLUGIN_REPO'];
  if (source == null)
    throw StateError('Set MOTTO_PLUGIN_REPO to the plugin repository');

  test(
    'real Decaid resolves ZIP and branch layouts and runs Motto BLE driver',
    () async {
      final temp = Directory.systemTemp.createTempSync('motto-host-');
      addTearDown(() => temp.deleteSync(recursive: true));
      final pluginRoot = Directory('$source/bookoo-motto80.reaplugin');
      // Check the actual source layout inside a GitHub archive's wrapper.
      final wrapper = Directory('${temp.path}/repository-main')..createSync();
      for (final file in ['manifest.json', 'plugin.js']) {
        File('$source/$file').copySync('${wrapper.path}/$file');
      }
      final package = resolvePluginPackage(temp);
      final zipLayout = resolvePluginPackage(pluginRoot);
      expect(package.manifest.id, zipLayout.manifest.id);
      expect(package.manifest.version, zipLayout.manifest.version);
      final manifest = package.manifest;
      final manager = PluginManager(kvStore: FakeKeyValueStoreService());
      addTearDown(manager.dispose);
      await manager.loadPlugin(
        id: manifest.id,
        manifest: manifest,
        settings: {},
        jsCode: File('${package.root.path}/plugin.js').readAsStringSync(),
      );
      final evidence = BleAdvertisementEvidence(name: 'BOOKOO MT80 12345678');
      final driver = manager.bleService.registry
          .decide(evidence)
          .drivers
          .single;
      final transport = MottoTransport();
      final grinder = await manager.bleService.createCandidate(
        driver: driver,
        physicalId: 'AA:BB',
        evidence: evidence,
        admit: () => true,
        createTransport: () => transport,
      ) as GrinderDevice;
      await grinder.onConnect();
      final initial = await grinder.currentSnapshot.first;
      expect(initial.observedSetting, '500');
      expect(initial.observedRpm, 700);
      expect(grinder.capabilities, {GrinderCapability.rpmControl});
      expect(grinder.surfaces, hasLength(1));
      expect(transport.requests.single['request'], {
        'appHello': {'op': 'handshake'},
      });
      Future<Map<String, dynamic>> http(
        String endpoint, {
        Map<String, dynamic>? body,
      }) async {
        final requestId = 'motto-$endpoint';
        final result = manager.registerPendingHttp(manifest.id, requestId);
        manager.dispatchEvent(manifest.id, 'httpRequest', {
          'requestId': requestId,
          'endpoint': endpoint,
          'method': body == null ? 'GET' : 'POST',
          'query': {'deviceId': grinder.deviceId},
          'body': body,
        });
        return result;
      }

      final status = await http('status');
      expect(status['status'], 200);
      expect(jsonDecode(status['body'] as String)['firmware'], 103111020);
      await grinder.setRpm(900);
      await grinder.currentSnapshot
          .firstWhere((s) => s.rpm == 900)
          .timeout(const Duration(seconds: 2));
      final update = await http(
        'configure',
        body: {
          'settings': {'feedingRpm': 35},
        },
      );
      expect(update['status'], 200);
      expect(jsonDecode(update['body'] as String), {
        'applied': {'feedingRpm': 35},
      });
      final page = await http('device-settings');
      expect(page['status'], 200);
      expect(page['body'], contains('Motto 80'));
      transport.period(state: 'ADJUSTMENTPURGE', gap: 450);
      final purge = await grinder.currentSnapshot
          .firstWhere((s) => s.observedSetting == '450')
          .timeout(const Duration(seconds: 2));
      expect(purge.state, GrinderState.grinding);
      await expectLater(grinder.setRpm(1000), throwsA(anything));
      await grinder.disconnect();
      expect(manager.bleService.registry.activeBindingCount, 0);
    },
  );
}
