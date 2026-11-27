/// Centralizes user-facing text for the app.
class AppStrings {
  /// The app name shown in the title bar.
  static const String appTitle = 'GatherTogether';

  /// Status shown after Supabase configuration initializes successfully.
  static const String supabaseConfiguredStatus =
      'Supabase configuration is loaded.';

  /// Status shown until credentials are configured.
  static const String supabaseNotConfigured = 'Supabase is not configured yet.';

  /// Error shown when Supabase initialization fails.
  static const String supabaseInitializationFailed =
      'Supabase could not initialize. Check the URL and publishable key.';

  /// Heading for the starting-point selection screen.
  static const String startPointTitle = 'Set your starting point';

  /// Instructions for choosing a starting location.
  static const String startPointInstructions =
      'Search for a place, tap the map, or use your current location.';

  /// Hint shown in the address search field.
  static const String addressSearchHint = 'Search for an address or place';

  /// Privacy notice for queries sent to the public geocoding service.
  static const String searchPrivacyNotice =
      'Searches are sent to OpenStreetMap. Do not enter private or sensitive addresses.';

  /// Tooltip for the address search action.
  static const String searchTooltip = 'Search';

  /// Error shown when the search field is empty.
  static const String enterSearchTerm = 'Enter an address or place to search.';

  /// Message shown when Nominatim returns no matches.
  static const String noSearchResults = 'No matching places were found.';

  /// Message shown when an address request times out.
  static const String searchTimedOut = 'Address search timed out. Try again.';

  /// Message shown when Nominatim rate limits a request.
  static const String searchRateLimited =
      'Address search is busy. Please wait a moment and try again.';

  /// Message shown when an address request fails.
  static const String searchFailed =
      'Address search failed. Check your connection and try again.';

  /// Message shown when a geocoding response is malformed.
  static const String invalidSearchResponse =
      'Address search returned an invalid response.';

  /// Label for the device's current location.
  static const String currentLocation = 'Current device location';

  /// Message shown when location services are disabled.
  static const String locationServicesDisabled =
      'Location services are turned off. Enable them or choose a point on the map.';

  /// Message shown when location permission is denied.
  static const String locationPermissionDenied =
      'Location permission was denied. Choose a point on the map or search instead.';

  /// Message shown when location permission is permanently denied.
  static const String locationPermissionDeniedForever =
      'Location permission is disabled for this app. Change it in system settings.';

  /// Message shown when the location request takes too long.
  static const String locationTimedOut =
      'Could not get your location in time. Try again or choose a point on the map.';

  /// Message shown when retrieving the location fails unexpectedly.
  static const String locationFailed =
      'Could not get your location. Choose a point on the map or search instead.';

  /// Label for a point selected directly on the map.
  static const String mapSelectedLocation = 'Map location';

  /// Instruction shown before a starting point is selected.
  static const String noStartingPointSelected =
      'Tap the map to choose a starting point.';

  /// Label shown above selected coordinates.
  static const String startingPointLabel = 'Starting point';

  /// Button label for requesting the device location.
  static const String useCurrentLocation = 'Use my location';

  /// Button label for confirming the selected starting point.
  static const String confirmStartPoint = 'Use this starting point';

  /// Required OpenStreetMap attribution.
  static const String openStreetMapAttribution = '© OpenStreetMap contributors';

  /// Section heading for the user's groups.
  static const String groupsTitle = 'Your groups';

  /// Introductory text on the group home screen.
  static const String groupsInstructions =
      'Create a group or join one using an invitation link.';

  /// Action for creating a group.
  static const String createGroup = 'Create group';

  /// Action for joining a group.
  static const String joinGroup = 'Join group';

  /// Label for a new group name.
  static const String groupName = 'Group name';

  /// Label for a participant display name.
  static const String displayName = 'Your name';

  /// Label for the group invitation form.
  static const String invitationLinkOrCode = 'Invitation link or code';

  /// Label for the departure or arrival mode field.
  static const String meetingMode = 'Travel time mode';

  /// Action that dismisses a form without saving.
  static const String cancel = 'Cancel';

  /// Action that proceeds to the next screen.
  static const String continueLabel = 'Continue';

  /// Prompt shown when there are no groups yet.
  static const String noGroups = 'You have not joined any groups yet.';

  /// Action for adding a group meeting.
  static const String createMeeting = 'Create meeting';

  /// Title of a group's meeting list.
  static const String meetingsTitle = 'Meetings';

  /// Prompt shown when a group has no meetings.
  static const String noMeetings = 'This group has no meetings yet.';

  /// Label for a meeting name field.
  static const String meetingName = 'Meeting name';

  /// Label for a meeting time field.
  static const String meetingTime = 'Meeting time';

  /// Mode for planning trips departing at the selected time.
  static const String departureMode = 'Depart at';

  /// Mode for planning trips arriving by the selected time.
  static const String arrivalMode = 'Arrive by';

  /// Action for opening meeting invitations.
  static const String inviteParticipants = 'Invite participants';

  /// Heading for a QR invitation dialog.
  static const String inviteTitle = 'Invite to GatherTogether';

  /// Instruction displayed above an invitation QR code.
  static const String inviteInstructions =
      'Scan this QR code or copy the link to join.';

  /// Action for copying an invitation link.
  static const String copyInviteLink = 'Copy invite link';

  /// Confirmation shown after copying an invitation link.
  static const String inviteLinkCopied = 'Invitation link copied.';

  /// Heading for live participants in a meeting.
  static const String participantsTitle = 'Participants';

  /// Prompt shown when no one has joined a meeting.
  static const String noParticipants =
      'No participants have shared a starting point yet.';

  /// Action for joining a meeting or updating a starting point.
  static const String joinThisMeeting = 'Join this meeting';

  /// Message shown when a group or meeting request fails.
  static const String backendActionFailed =
      'The request failed. Check your connection and Supabase setup, then try again.';

  /// Message shown when there is no configured Supabase project.
  static const String backendNotConfigured =
      'Configure Supabase to create groups and meetings.';

  /// Error shown when a submitted form is incomplete.
  static const String requiredFields = 'Complete all required fields.';

  /// Error shown when an invitation link is invalid.
  static const String invalidInvitation = 'This invitation link is invalid.';

  /// Error shown when the linked meeting no longer exists.
  static const String meetingNotFound =
      'This meeting could not be found in the invited group.';

  /// Error shown when loading group or meeting data fails.
  static const String loadDataFailed =
      'Could not load data. Check your connection and try again.';
}
