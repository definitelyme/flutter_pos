import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_esc_pos_printer/unified_esc_pos_printer.dart';

import 'package:flutter_pos/core/constants/export.dart';
import 'package:flutter_pos/core/data/export.dart';
import 'package:flutter_pos/core/presentation/export.dart';
import 'package:flutter_pos/features/account/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';

final printerSettingsNotifierProvider = NotifierProvider.autoDispose<PrinterSettingsNotifier, PrinterSettingsState>(
  PrinterSettingsNotifier.new,
);

class PrinterSettingsNotifier extends AutoDisposeNotifier<PrinterSettingsState> {
  PrinterService get _printerService => getIt();
  SharedPreferences get _sharedPreferences => getIt();

  @override
  PrinterSettingsState build() {
    return PrinterSettingsState(
      paperSize: _printerService.paperSize,
      selectedTypes: {
        PrinterConnectionType.usb,
        PrinterConnectionType.bluetooth,
        PrinterConnectionType.ble,
        PrinterConnectionType.network,
      },
    );
  }

  void setPaperSize(PaperSize size) {
    if (state.paperSize == size) return;

    _printerService.setPaperSize(size);
    state = state.copyWith(paperSize: size);
  }

  int get selectedPrinterIndex {
    final selected = _printerService.selectedPrinter;
    if (selected == null) return -1;

    final selectedId = _printerService.getDeviceId(selected);
    return state.printers.indexWhere((p) => _printerService.getDeviceId(p) == selectedId);
  }

  bool get isConnecting => state.connectingDeviceId != null;

  void toggleConnectionType(PrinterConnectionType type) {
    final types = Set<PrinterConnectionType>.from(state.selectedTypes);
    if (types.contains(type)) {
      if (types.length > 1) types.remove(type);
    } else {
      types.add(type);
    }
    state = state.copyWith(selectedTypes: types);
  }

  Future<void> getAndSelectPrinter() async {
    if (state.isScanning || state.isDisconnecting) return;

    state = state.copyWith(isScanning: true);
    final selectedDeviceId = _sharedPreferences.getString(Constants.selectedDeviceIdKey);

    final result = await _printerService.scanPrinters(
      types: state.selectedTypes,
      selectedDeviceId: selectedDeviceId,
      onDeviceStream: _onDeviceStream,
    );

    state = state.copyWith(isScanning: false);
    if (result.isFailure) {
      unawaited(AppSnackBar.showError(result.error.toString()));
    }
  }

  void _onDeviceStream(List<PrinterDevice> printers) {
    if (_hasSamePrinters(printers)) return;
    state = state.copyWith(printers: List.unmodifiable(printers));
  }

  Future<void> onSelectPrinter(PrinterDevice printer) async {
    final deviceId = _printerService.getDeviceId(printer);
    if (state.connectingDeviceId == deviceId || state.isDisconnecting) return;

    state = state.copyWith(connectingDeviceId: deviceId);

    final result = await _printerService.selectPrinter(printer);
    state = state.copyWith(connectingDeviceId: null);

    if (result.isFailure) {
      unawaited(AppSnackBar.showError(result.error.toString()));
      return;
    }

    unawaited(_sharedPreferences.setString(Constants.selectedDeviceIdKey, deviceId));
    unawaited(_sharedPreferences.setString(Constants.selectedConnectionTypeKey, printer.connectionType.name));
  }

  Future<void> disconnectPrinter() async {
    if (state.isDisconnecting || state.connectingDeviceId != null) return;

    state = state.copyWith(isDisconnecting: true);
    final result = await _printerService.disconnectPrinter();
    state = state.copyWith(isDisconnecting: false);

    if (result.isFailure) {
      unawaited(AppSnackBar.showError(result.error.toString()));
      return;
    }

    await _sharedPreferences.remove(Constants.selectedDeviceIdKey);
    await _sharedPreferences.remove(Constants.selectedConnectionTypeKey);
    unawaited(AppSnackBar.show('Printer disconnected'));
  }

  bool isConnectingPrinter(PrinterDevice device) {
    return state.connectingDeviceId == _printerService.getDeviceId(device);
  }

  String getDeviceSubtitle(PrinterDevice device) {
    return switch (device) {
      NetworkPrinterDevice d => '${d.host}:${d.port}',
      BlePrinterDevice d => d.deviceId,
      BluetoothPrinterDevice d => d.address,
      UsbPrinterDevice d => d.identifier,
      _ => device.connectionType.name,
    };
  }

  bool _hasSamePrinters(List<PrinterDevice> printers) {
    final current = state.printers;
    if (current.length != printers.length) return false;

    for (var i = 0; i < printers.length; i++) {
      if (_printerService.getDeviceId(current[i]) != _printerService.getDeviceId(printers[i])) {
        return false;
      }
    }

    return true;
  }
}
