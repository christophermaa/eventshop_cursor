/// Defines the role of a member within an organization.
/// Corresponds to the PostgreSQL ENUM type `organization_role`.
enum OrganizationRole {
  owner,
  admin,
  editor,
  viewer,
  finance;

  /// Creates an [OrganizationRole] from a string value.
  ///
  /// Returns `null` if the string does not match any known role.
  static OrganizationRole? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'owner':
        return OrganizationRole.owner;
      case 'admin':
        return OrganizationRole.admin;
      case 'editor':
        return OrganizationRole.editor;
      case 'viewer':
        return OrganizationRole.viewer;
      case 'finance':
        return OrganizationRole.finance;
      default:
        return null;
    }
  }

  /// Converts the enum to its string representation for database storage.
  String toJson() => name;
}
