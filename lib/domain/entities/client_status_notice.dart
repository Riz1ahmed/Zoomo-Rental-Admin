/// Notifications associated with an actual administrator account change.
enum ClientStatusNotice {
  approved(
    'Account Approved',
    'Your account has been approved. Your rental dashboard is now available.',
  ),
  blocked(
    'Account Blocked',
    'Your account has been blocked. Please contact the rental team for assistance.',
  ),
  unblocked(
    'Account Unblocked',
    'Your account has been unblocked. You can access your account again.',
  ),
  inactive(
    'Account Inactive',
    'Your rental account has been made inactive. Please contact the rental team if you need assistance.',
  ),
  reactivated(
    'Account Reactivated',
    'Your rental account has been reactivated. Please check your account for the current status.',
  );

  final String title;
  final String message;
  const ClientStatusNotice(this.title, this.message);
}
