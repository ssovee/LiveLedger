# Live Ledger

## Authenticator sign-in

Sign-in creates a TOTP enrollment with `POST /api/business/auth/totp/setup`,
then verifies the authenticator's six-digit code with
`POST /api/business/auth/verify`. The enrollment secret and URI are credentials;
keep them private. This flow does not verify ownership of the mobile number.

The API base URL defaults to `http://127.0.0.1:8080` on desktop/web and
`http://10.0.2.2:8080` on the Android emulator (`10.0.2.2` routes to the host
computer). Override it at build/run time when using a physical device:

```sh
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
```

For a physical device, replace the example address with the computer's LAN IP,
make sure the API listens on `0.0.0.0`, and allow the port through the firewall.
Use HTTPS for release builds; cleartext HTTP is enabled only in the Android
debug manifest.

After successful verification, the bearer session is stored in platform secure
storage and restored automatically until its server-provided expiry.
Returning users can sign in with a current authenticator code without creating
a new setup; after expiry, enter the mobile number and use that sign-in option.
If setup reports that the authenticator is already enrolled, the app opens the
code-entry screen automatically.

Protected API requests use the shared authenticated client. It adds the saved
Bearer token and, on HTTP 401, clears the secure session and returns the app to
sign-in.

The offline demo remains available without contacting the authentication API.