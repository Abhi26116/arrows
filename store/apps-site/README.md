# All-apps link — https://smart-play-studios.netlify.app

The link in the @smart_play.studios Instagram bio. One page lists every
live app. On a phone, each card opens that app in the phone's own store
(Play links carry `utm_source=bio_link`); on a computer each card shows
both store buttons.

Deploy: zip `index.html` and `icons/`, then drag the zip onto the
**smart-play-studios** project's Deploys page on Netlify.

Adding an app: copy one `<li class="app">` block, put a 192px icon in
`icons/`, and fill in its Play package name and App Store id. An app on one
store only gets a `<span class="soon play">Android soon</span>` (or
`soon ios`) in place of the missing link, as Bloom Blocks has.
