/// A coarse, local-only choice. It never relaxes our universal child treatment.
enum AudienceAgeBand {
  under13('under_13', 'Under 13'),
  age13To15('13_to_15', '13–15'),
  age16To17('16_to_17', '16–17'),
  adult('18_or_older', '18 or older');

  const AudienceAgeBand(this.storageValue, this.label);
  final String storageValue;
  final String label;

  static AudienceAgeBand? fromStorage(Object? value) {
    for (final band in values) {
      if (band.storageValue == value) return band;
    }
    return null;
  }
}
