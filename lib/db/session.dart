String? currentUserEmail;
bool isGuestMode = false;

void startGuestSession() {
  isGuestMode = true;
  currentUserEmail = "guest";
}

void startUserSession(String email) {
  isGuestMode = false;
  currentUserEmail = email;
}

void endSession() {
  isGuestMode = false;
  currentUserEmail = null;
}
