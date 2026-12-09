/// What an update check found: nothing newer, a newer version being
/// installed, the "install unknown apps" permission missing, updates
/// forbidden on this device, or an error.
enum UpdateResultEnum { none, installing, needsPermission, blocked, error }
