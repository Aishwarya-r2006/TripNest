import 'package:flutter/material.dart';
import '../data/models/trip.dart';

/// Report export service.
/// To enable PDF/CSV export, add these packages to pubspec.yaml:
///   csv, path_provider, pdf, printing
class ReportService {
  static Future<void> exportTripCsv(Trip trip) async {
    // TODO: Implement CSV export when csv and path_provider packages are added
    debugPrint('CSV export not yet implemented. Add csv and path_provider to pubspec.yaml.');
  }

  static Future<void> exportTripPdf(Trip trip) async {
    // TODO: Implement PDF export when pdf and printing packages are added
    debugPrint('PDF export not yet implemented. Add pdf and printing to pubspec.yaml.');
  }
}
