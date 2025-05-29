/// Defines the visibility status for entities like events.
/// Corresponds to the PostgreSQL ENUM type `visibility_enum`.
enum VisibilityEnum {
  public,
  friendsOnly,
  private;

  static VisibilityEnum? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'public': return VisibilityEnum.public;
      case 'friends_only': return VisibilityEnum.friendsOnly;
      case 'private': return VisibilityEnum.private;
      default: return null;
    }
  }

  String toJson() => name;
}
