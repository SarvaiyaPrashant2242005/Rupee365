/// Filter options for the challenge number grid.
enum NumberFilter {
  all('All'),
  available('Available'),
  selected('Selected');

  const NumberFilter(this.label);

  final String label;
}
