# Download link — https://arrows-game-app.netlify.app

One link for both stores. Android phones go to Google Play, iPhone and iPad
go to the App Store, and anything else sees a page with both buttons.

Deploy: zip `index.html` and `icon.png`, then drag the zip onto the
**arrows-game-app** project's Deploys page on Netlify.

The privacy policy, support page and `app-ads.txt` stay on
arrows-privacy.netlify.app (source in `../site/`), because both stores and
AdMob point at that address. Its `_redirects` sends the old `/get/` link here.
