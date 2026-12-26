import '../constants/app_constants.dart';

/// Input validation helpers shared between forms and domain use cases.
abstract final class Validators {
  static String? validateChallengeName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a challenge name.';
    }
    if (trimmed.length < 2) {
      return 'Challenge name must be at least 2 characters.';
    }
    if (trimmed.length > 60) {
      return 'Challenge name must be 60 characters or fewer.';
    }
    return null;
  }

  static String? validateChallengeLength(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter the number of days/entries.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a valid whole number.';
    }
    if (parsed < AppConstants.minChallengeLength) {
      return 'Length must be at least ${AppConstants.minChallengeLength}.';
    }
    if (parsed > AppConstants.maxChallengeLength) {
      return 'Length cannot exceed ${AppConstants.maxChallengeLength}.';
    }
    return null;
  }

  static int? parseChallengeLength(String? value) {
    final error = validateChallengeLength(value);
    if (error != null) return null;
    return int.tryParse(value!.trim());
  }
}
