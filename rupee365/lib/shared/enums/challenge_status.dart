/// Lifecycle status of a savings challenge.
enum ChallengeStatus {
  notStarted('not_started', 'Not Started'),
  active('active', 'Active'),
  completed('completed', 'Completed');

  const ChallengeStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ChallengeStatus fromDbValue(String value) {
    return switch (value) {
      'active' => ChallengeStatus.active,
      'completed' => ChallengeStatus.completed,
      _ => ChallengeStatus.notStarted,
    };
  }
}
