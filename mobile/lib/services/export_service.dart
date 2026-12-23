import 'package:file_picker/file_picker.dart';
import '../core/api_client.dart';
import '../models/seance.dart';

enum FormatExport {
  pdf('application/pdf'),
  csv('text/csv');

  final String typeMime;

  const FormatExport(this.typeMime);
}

class ExportService {
  final ApiClient _apiClient;

  ExportService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  /// Télécharge la liste des présences, puis demande où l'enregistrer.
  /// Retourne false si l'utilisateur annule.
  Future<bool> exporter(Seance seance, FormatExport format) async {
    final contenu = await _apiClient
        .getBytes('/export/seances/${seance.id}?format=${format.name}');

    return await FilePicker.saveFile(
          fileName: nomFichier(seance, format),
          bytes: contenu,
          mimeType: format.typeMime,
        ) !=
        null;
  }

  /// presences-INF101-2026-12-22.pdf
  static String nomFichier(Seance seance, FormatExport format) {
    final code = seance.coursCode.replaceAll(RegExp('[^A-Za-z0-9]+'), '-');
    final jour = seance.debut.toIso8601String().substring(0, 10);
    return 'presences-$code-$jour.${format.name}';
  }
}
