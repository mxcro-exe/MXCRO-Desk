// lib/core/utils/audio_file_picker.dart
// Zero-plugin custom alarm tone file picker:
//   - Windows: Win32 FFI comdlg32.dll GetOpenFileNameW (< 0.05 MB transient)
//   - Android: MethodChannel('com.mxcro.desk/oem') -> ACTION_OPEN_DOCUMENT

import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _kOemChannel = MethodChannel('com.mxcro.desk/oem');

base class _OpenFileNameW extends Struct {
  @Uint32()
  external int lStructSize;
  @IntPtr()
  external int hwndOwner;
  @IntPtr()
  external int hInstance;
  external Pointer<Utf16> lpstrFilter;
  external Pointer<Utf16> lpstrCustomFilter;
  @Uint32()
  external int nMaxCustFilter;
  @Uint32()
  external int nFilterIndex;
  external Pointer<Utf16> lpstrFile;
  @Uint32()
  external int nMaxFile;
  external Pointer<Utf16> lpstrFileTitle;
  @Uint32()
  external int nMaxFileTitle;
  external Pointer<Utf16> lpstrInitialDir;
  external Pointer<Utf16> lpstrTitle;
  @Uint32()
  external int flags;
  @Uint16()
  external int nFileOffset;
  @Uint16()
  external int nFileExtension;
  external Pointer<Utf16> lpstrDefExt;
  @IntPtr()
  external int lCustData;
  @IntPtr()
  external int lpfnHook;
  external Pointer<Utf16> lpTemplateName;
  @IntPtr()
  external int pvReserved;
  @Uint32()
  external int dwReserved;
  @Uint32()
  external int flagsEx;
}

typedef _GetOpenFileNameWNative = Int32 Function(Pointer<_OpenFileNameW> ofn);
typedef _GetOpenFileNameWDart = int Function(Pointer<_OpenFileNameW> ofn);

abstract final class AudioFilePicker {
  static Future<String?> pickAudioFile() async {
    if (Platform.isWindows) {
      return _pickWindowsAudio();
    }
    if (Platform.isAndroid) {
      try {
        return await _kOemChannel.invokeMethod<String>('pickAudioFile');
      } catch (e) {
        debugPrint('Android pickAudioFile failed: $e');
        return null;
      }
    }
    return null;
  }

  static String? _pickWindowsAudio() {
    try {
      final comdlg = DynamicLibrary.open('comdlg32.dll');
      final getOpenFileName = comdlg.lookupFunction<_GetOpenFileNameWNative,
          _GetOpenFileNameWDart>('GetOpenFileNameW');

      const maxChars = 1024;
      final fileBuf = calloc<Uint16>(maxChars);
      final titlePtr = 'Select Custom Alarm Audio'.toNativeUtf16();
      // Filter string requires embedded NUL separators + double NUL terminator
      final filterUnits =
          'Audio Files (*.wav;*.mp3)\u0000*.wav;*.mp3\u0000All Files (*.*)\u0000*.*\u0000\u0000'
              .codeUnits;
      final filterBuf = calloc<Uint16>(filterUnits.length);
      for (var i = 0; i < filterUnits.length; i++) {
        filterBuf[i] = filterUnits[i];
      }

      final ofn = calloc<_OpenFileNameW>();
      try {
        ofn.ref
          ..lStructSize = sizeOf<_OpenFileNameW>()
          ..lpstrFilter = filterBuf.cast<Utf16>()
          ..nFilterIndex = 1
          ..lpstrFile = fileBuf.cast<Utf16>()
          ..nMaxFile = maxChars
          ..lpstrTitle = titlePtr
          ..flags = 0x00080000 | 0x00001000 | 0x00000800; // EXPLORER | FILEMUSTEXIST | PATHMUSTEXIST

        final ok = getOpenFileName(ofn);
        if (ok == 0) return null;
        return fileBuf.cast<Utf16>().toDartString();
      } finally {
        calloc.free(fileBuf);
        calloc.free(titlePtr);
        calloc.free(filterBuf);
        calloc.free(ofn);
      }
    } catch (e) {
      debugPrint('Windows GetOpenFileNameW failed: $e');
      return null;
    }
  }
}
