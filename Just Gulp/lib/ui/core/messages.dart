import 'package:material_ui/material_ui.dart';

/// Replaces any message on screen, so the newest one never waits in line.
void showMessage(
  ScaffoldMessengerState messenger,
  String text, {
  SnackBarAction? action,
}) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(text),
      action: action,
      duration: const Duration(seconds: 6),
      persist: false,
    ),
  );

const noticesFailed = 'Água registrada, mas os avisos não foram atualizados.';
const settingNoticesFailed = 'Salvo, mas os avisos não foram atualizados.';
const saveFailed = 'Não foi possível salvar. Tente de novo.';
const deleteFailed = 'Não foi possível apagar. Tente de novo.';
