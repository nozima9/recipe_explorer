import 'package:flutter/material.dart';

/// Standardized error handling utilities for the app

/// Extracts a user-friendly error message from an exception
String getErrorMessage(Object error) {
  final errorString = error.toString();
  // Remove 'Exception: ' prefix if present
  if (errorString.startsWith('Exception: ')) {
    return errorString.substring('Exception: '.length);
  }
  return errorString;
}

/// Shows a standardized error dialog
Future<void> showErrorDialog({
  required BuildContext context,
  required String title,
  required String message,
  VoidCallback? onRetry,
}) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
        if (onRetry != null)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onRetry();
            },
            child: const Text('Retry'),
          ),
      ],
    ),
  );
}

/// Shows a standardized snackbar message
void showSnackBar({
  required BuildContext context,
  required String message,
  bool isError = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Theme.of(context).colorScheme.errorContainer : null,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// Standard error widget for use in list/grid views
Widget buildErrorWidget({
  required String message,
  required VoidCallback onRetry,
}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
}

/// Standard loading widget
Widget buildLoadingWidget() {
  return const Center(child: CircularProgressIndicator());
}

/// Standard empty state widget
Widget buildEmptyWidget({
  required String message,
  IconData icon = Icons.inbox_outlined,
}) {
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 64, color: Colors.grey[400]),
        const SizedBox(height: 16),
        Text(
          message,
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}