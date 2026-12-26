/// Visual state for a tile in the challenge number grid.
enum NumberItemState {
  /// Available to be picked.
  available,

  /// Temporarily toggled inside the current unsaved selection session.
  pending,

  /// Permanently saved in the database for this challenge.
  saved,

  /// Disabled because the challenge is completed or otherwise locked.
  disabled,
}
