# Live Ledger

## Authenticator sign-in

Sign-in verifies the authenticator's six-digit code with
`POST /api/business/auth/verify`. The mobile number must already be enrolled in
an authenticator app; enrollment is not part of this app.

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
To sign in, enter the enrolled mobile number and a current authenticator code.

Protected API requests use the shared authenticated client. It adds the saved
Bearer token and, on HTTP 401, clears the secure session and returns the app to
sign-in.

The signed-in shell follows the LiveKeeping layout with Home, Vouchers,
Collect, Ledgers, Items, and Reports tabs. Additional tools and notifications
are available from the menu. Sidebar navigation remains fixed while its
sections scroll, and company selection has a searchable list.

When signed in, the dashboard reads `mst_ledger` records from
`GET /api/business/data/mst_ledger`, scoped to the selected company's Tally GUID
(`tallyGuid`), and supports refresh and pagination. The latest response is
available as selectable JSON in a scrollable dashboard panel for testing. The
offline demo does not make this request.

The offline demo remains available without contacting the authentication API.