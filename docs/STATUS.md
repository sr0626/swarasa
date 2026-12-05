# Project Status

Live snapshot — updated as work lands, not a historical log (see DECISIONS.md
for that). Phase 1 (MVP Core).

**Real infra is live in AWS (as of 2026-09-15).** `terraform apply` ran
successfully against the `swarasa-dev` account (`091823298313`) — all 61
resources created (Aurora, Lambda, Cognito, ECR, S3/CloudFront, Amplify,
IAM, networking). See the Infra section below for what's actually running
vs. what still needs data/config on top of it (no seed data, no Cognito
users yet, backend Lambda is still serving a placeholder bootstrap image).

**Reality check: there is no orchestrator running.** `orchestrator.py` was
never implemented (see root `CLAUDE.md` "Coordination status" and
`docs/PROJECT_PLAN.csv`'s Orchestrator row). The human is coordinating
everything directly for now — a deliberate choice, not a bug; a real
orchestrator is planned for later.

**Brand name: resolved.** "Swaad" (the old placeholder, flagged 2026-09-13 for
a real trademark conflict — see DECISIONS.md) has been replaced throughout
the codebase with **Swarasa**, including the repo/org rename (PR #36). The
"Fork-E" logo mark (design canvas:
https://claude.ai/artifact/JAmSrrmd7k3NuDVMUKuT4U) is wired into the
homepage header and favicon (PR #38) — this is the last version explicitly
approved before iteration paused. Per DECISIONS.md ("Features & Product"),
the direction itself is still **parked, not finalized**: the user wasn't
fully satisfied and asked to stop iterating for now, with an explicit intent
to revisit later, not a final sign-off.

## Open PRs
- Only this docs batch (wave 23). No code PRs open (2026-12-05).

## Live state (2026-11)
- Migrations on main through `0025_form_guard`, all applied to dev.
- Terraform applied by the human 2026-10-28: admin Cognito IAM statement
  (#249) and the post-confirmation Lambda update (#254).
- Fonts are self-hosted (#290).
- Form guard is **enforced** on dev (`form_guard_enforced` on since 2026-11-26,
  set by the user). Checked live: bad, reused, too-fast and hidden-field
  submissions are refused; sign-in and "Report a problem" work. Rate limits and
  the other forms were not tried live with it on. Turn off with
  `set_platform_flag` and `"value": false`.
- UAT run 2026-11-20 to 11-26 (signed-out, admin, owner, diner, manager):
  143 cases, 0 failing, 19 not run (including cases that need email codes, file
  upload or a further sign-in). Findings fixed in #297-#306, except the open
  items below and the benefits page heading ("Why join Swarasa" while its link
  says "Sign up benefits"). A few fixes are deployed but not yet seen on screen
  (noted per item in the workbook).
- Phone-width checks 2026-11-26: signed-out (iPhone and Android user agents),
  admin, owner, diner and manager screens pass. The small controls fixed in
  #306 were rechecked live for the Contact page and the diner links; the admin
  and owner ones were not.
- Photos (2026-12-05): uploading was broken in dev until #310 (browser upload
  rule on the media bucket) and #311 (API gets the CDN domain). Verified live
  as owner: upload, set cover, remove cover, delete, images served from the
  CDN. The free-tier limit of 2 was not tried (the test location is subscribed).
- Test data left in dev: Zz UAT Kitchen (location 100, subscribed until
  2026-12-31, test deals and menu items; manager2 removed), location 101
  closed (reopen request rejected), one open report, one cancelled catering
  request.
- 21 real Irving restaurants are live without a phone number, and real
  listings have no cuisine/dietary tags (home page filters mostly return
  nothing). Both need data from the user.
- Open items: staying signed in after a full page reload (security decision),
  AWS WAF CAPTCHA (decided, not built), Amplify GitHub-app migration.
- Deferred: admin MFA (lowest priority); payments (catering uses a manual
  paid flag in the meantime).

## Landed 2026-11-26 to 12-05, wave 23 (#308-#312)
- **Docs** (#308): form guard is enforced on dev.
- **Diner account header** (#309): compact header card (small avatar, greeting,
  follow count, Find restaurants button).
- **Photo uploads** (#310, #311, infra, applied by the user): the media bucket
  accepts browser uploads from the app's addresses; the API builds photo
  addresses from the CDN domain.
- **Plan files** (#312): Terraform plan files are no longer tracked and are
  git-ignored.

## Landed 2026-11-26, wave 22 (#303-#306)
- **Closed label** (#303): a closed location reads "Closed"; the owner preview
  of a hidden listing has the right tab title.
- **Sign-in and ZIP** (#304): "Keep me signed in" is ticked by default (ticked
  sessions have no idle sign-out); a ZIP that does not match the state is
  refused without waiting for the address lookup.
- **Phone layouts** (#305): no sideways scroll, no zoom on field focus, admin
  tables as cards, larger controls, a "page not found" screen with ways back.
  The identity banner is gone from the admin, owner and manager consoles.
- **Tap targets** (#306): the remaining small links are larger on phones.

## Landed 2026-11-24 to 11-26, wave 21 (#295-#301)
- **Validation checklist** (#295): `docs/VALIDATION_CHECKLIST.md`.
- **Form guard** (#296, migration `0025_form_guard`): hidden trap field,
  signed single-use form token and rate limits on public forms; enforced on dev since 2026-11-26.
- **Deal times** (#297): saved and shown in the restaurant's local time.
- **Hidden restaurants** (#298): a brand with no live location is no longer
  publicly readable; clearer no-match search message.
- **Sign-in and session** (#299): no Sign In form beside the account menu,
  "not available to your account" page, return to the requested page, session
  ends on inactivity rather than 15 minutes after sign-in.
- **UAT fixes** (#300): admin counts, claim rejection audit, manager activity
  without billing, catering closes on the event date, no deal badge on closed
  days, ZIP/state check, and smaller screen fixes.
- **Follow-ups** (#301): catering "open until" date, "Sign Out" label, bell
  titled "Notifications".

## Live state (2026-09-25, earlier)
- Migrations through `0016_location_cuisine` applied to dev via
  `alembic_upgrade` (0013 menu, 0014 location slug, 0015 hide/show,
  0016 per-location tags; 0016 applied 2026-09-24 evening after the #230
  deploy — search returned 500 until it ran, then recovered and per-location
  tag filters were verified against the live API). #227-#229, #231-#233
  added no migration.
- `deploy-backend.yml` now queues deploys (concurrency group, #232).
- Current BRD is v3.9 (`docs/BRD_v39_Restaurant_Platform.docx`; v3.7-v3.9
  kept under n-2 retention).
- `menu_item_photos_enabled` platform flag is OFF (seeded false); flip with
  the `set_platform_flag` management command when paid tiers exist.
- Repo now has "Automatically delete head branches" enabled; the 200+
  merged branches were cleaned up by the user on 2026-09-23.

## Landed 2026-11-15, wave 20 (#288-#292)
- **Benefits link** beside Sign In, new deal-alert and today's-deals benefits
  (#288), renamed "Sign up benefits" (#289).
- **Self-hosted fonts** (#290).
- **Catering picker messages** for found-but-not-accepting vs not-found (#291).
- **Readiness gate on every activation** (#292), closing the owner_deactivated
  bypass.

## Landed 2026-11-13, wave 19 (#280-#285)
- **Cleanup command** `location_ids` option (#280) and **Import issues**
  status with missing-info chips on admin Listings (#281).
- **Catering quote requests** (#282, migration `0024`): manual paid flag as
  "subscribed", requester wizard, restaurant inbox, admin list.
- **Sign-up popup** (#283) and **/benefits page** with "Why join" links;
  "Restaurants by city" moved to the top bar (#285).
- **Admin listings single card** for single-location restaurants (#284).

## Landed 2026-10-28, wave 18 (#275-#277)
- **Report a problem: multi-select categories** (#275, migration `0023`).
- **Claims review**: who/when approved + editable verification notes (#276).
- **Bulk import is invisible by default** (#277): every imported listing is
  created `coming_soon`; reports list what is missing; optional `hours`
  column; `deactivate_incomplete_listings` cleanup command.

## Landed 2026-10-28, wave 17 (#272-#273)
- **Admin layout** (#272): Summary and Search & filters side by side on web;
  menu groups ordered Listings, People, Work queue, System; Listings
  open by default.
- **Work queue badges** (#273): `GET /admin/queue-counts`; per-item and total
  badges (incl. overdue claims) on the admin menu. No migration.

## Landed 2026-10-28, wave 16 (#265-#269)
- **Admin summary counts** (#265): summary strip on Users, Registered
  users, Owners, Managers and Listings (whole-dataset totals).
- **Admin menu** reordered by importance (#266), made **grouped and
  collapsible** (#268: desktop groups, phone two-level pill row), and the
  summary and search panels made **collapsible, collapsed by default** (#267).
- **Owner analytics** (#269, migration `0022_location_daily_stat`): daily
  anonymous counters, public tracking beacon, Insights section for owners,
  managers and admins. Free-tier for now; tier gating deferred.

## Landed 2026-10-28, wave 15 (#262)
- **Admin bulk listing import** (#262): `/admin/import` with dry-run
  validation, chunked commit, duplicate detection within the file and
  against existing listings (all statuses), downloadable reports. Created
  listings are unclaimed, active, verified. No migration.

## Landed 2026-10-28, wave 14 (#257-#259)
- **City landing pages** (#257): `/indian-restaurants` index and
  `/indian-restaurants/{city}` (SSR, canonical, ItemList JSON-LD, sitemap,
  footer link). Brand-first location URLs unchanged.
- **Saved-ZIP default search + open-now filter** (#258): saved ZIP/city is
  the default search origin (centroid of our own listings); `open_now`
  filter evaluated per location timezone. Pulled forward from Phase 3.
- **Admin taxonomy management** (#259, migration `0021_food_truck_type`):
  add/rename/deactivate tags, usage counts, no delete; Food Truck type
  guaranteed.

## Landed 2026-10-28, wave 13 (#253-#254)
- **Manager invite-by-email** (#253, migration `0020_manager_invite`):
  owner/admin creates a single-use link for a location, shares it
  manually (SES deferred); invitee signs up or in and accepts at
  `/invite/<token>`. Role resolution uses a fixed precedence.
- **Post-confirmation Lambda hardening** (#254): only `owner` and
  `registered_user` are assigned from self-service sign-up; applied via
  Terraform.

## Landed 2026-10-28, wave 12 (#247-#250)
- **In-app deal alerts** (#247, migration `0019_user_notification`): bell in
  the top bar for registered users; new deals notify followers of the brand.
  Email stays deferred.
- **Admin assign owner** (#248): assign an unclaimed listing to an owner,
  add an owner_account for an existing Cognito owner. No migration.
- **Admin user directory + audit log viewer** (#249): `/admin/users` with
  confirm/disable/enable/reset-password, `/admin/audit-log`. IAM statement
  pending apply (see Live state).
- Deploy fix (#250): single-manifest image push so the ECR scan gate and
  Lambda accept it.
- Menu hide toggle was found already built (#223); backlog corrected.

## Landed 2026-09-25 to 2026-10-07, wave 11 (#236-#244)
- Jump-link pills removed from public location pages (#236).
- **Deal content now visible to every signed-in account** (#237); signed-out
  visitors keep the content-free "deal available today" signal only.
- Bulk-import CSV template + local validation + SCRIPTS.md (#238).
- Time-aware open/closed label (server-side, location timezone), footer
  brand block removed, phone formatting everywhere, lat/lng read-only,
  activity detail table (#239).
- **Admin console batch** (#240): per-location listing detail via
  `GET /admin/listings`, `UtcDatetime` on all admin timestamps (fixes UTC
  vs local mismatch), registered-users search/sort, Managers report
  (`GET /admin/managers`), owner + created-by provenance. No migration.
- **Signed-in `/privacy` page** for data export/deletion (#241); footer
  link now labelled "Your Data" (#244) next to "Terms & Privacy".
- **Contact admin** (#242, migration `0017_admin_message`): owners/managers
  message admins; admin inbox at `/admin/messages` with resolve/reopen.
  No SES notification, no in-app reply thread.
- **Registered-user city + ZIP mandatory** (#243, migration
  `0018_user_profile_location`): signup, account form, dismissible banner,
  admin Location column. Follow-up: default search to saved ZIP.

## Landed 2026-09-24/25, wave 10 (#227-#233)
- **Owner console shows setup listings** (#227): loader now passes the
  owner token and always loads locations (a `coming_soon` listing was
  invisible; `location_count` is the active count). Setup listings show
  inline, no Coming soon panel; sticky Go-live bar with a large
  "Activate listing" button; "Finish setup - N left" on the row; status/
  tier tags moved to the row's first line; per-location "View public
  page" / "Preview page" links (brand-level button only for 2+ active).
  No migration.
- ZIP + phone shown in owner and manager location rows (#228).
- Generic owner-facing error when a manager is already under another
  owner (#229): precise reason only in the server log; `code` and 409
  unchanged.
- **Per-location cuisine/dietary/type tags** (#230, migration
  `0016_location_cuisine`): `location_cuisine` table backfilled from the
  brand's tags, `PUT /locations/{id}/cuisine-tags`, editor tag panel,
  search filters evaluated per location, brand tags = union of its
  locations'. Old `restaurant_cuisine` kept but deprecated. Brand-card
  Add location / View all locations buttons next to the name.
- Mobile audit fixes (#231): editor sticky stack halved on phones, 44px
  tap targets, exclusive top-bar menus, section scrollspy fix, contrast
  token `brand-ink-subtle` darkened. Frontend-only.
- `deploy-backend.yml` concurrency group queues deploys (#232); fixes the
  ResourceConflictException race seen on Deploy Backend #72.
- Deals button state on owner/manager location rows (#233): Deals - N /
  Add a deal / Deals hidden; counts returned only to owner/admin/assigned
  manager. No migration.

## Landed 2026-09-24, wave 9 (#209-#224)
- **BRD v3.9** (#209): menu engine documented as free/public, stale
  paid-only menu wording corrected, section 13 rewritten, six new known
  gaps; v3.6 file removed under n-2 retention.
- **Per-location public pages** (#222): `restaurant_location.slug` (migration
  `0014_location_slug`), `/restaurant/{brand}/{location}`; brand URL is the
  location page for a single-location brand and a landing page with a tile
  per location for 2+; by-slug endpoints, sitemap index, per-location
  JSON-LD, "View menu" button + Deals/Menu/Hours jump links. Closes the
  "restaurant page shows only the first location" gap.
- **Hide/show** (#223, migration `0015_hide_menu_and_deals`): menu items,
  groups, the whole menu, single deals and all deals; nothing deleted;
  public reads never return hidden content (even to the owner).
- **New manual listings start in setup** (#224): `POST /locations` creates
  `coming_soon`; going live is gated (422 `listing_incomplete` until 7 days
  of hours, a valid US phone, name/address); editor checklist banner +
  "Activate listing". No migration.
- One US phone rule everywhere (#224): 10 digits, stored `+1XXXXXXXXXX`
  (fixes 11-digit numbers passing `PATCH /auth/me`); owner profile
  collapsed to a summary with "Edit phone".
- "Add location" for an existing brand, owner + admin (#224); admin can now
  `POST /locations`.
- Deal vs Special label derived from the end date (#217): no end date =
  Special; client `deal_type` ignored; no migration.
- Report a problem (#211): "Deal is wrong or outdated" category; a
  signed-in reporter's email comes from the token, not the form.
- Search/home/favourites tile: uniform then compact layout (#210, #214);
  deal badge top-left, non-link, green (#220); favourites reuse the search
  tile with address/map link at the deal's location (#219).
- `/search` is empty by default, canonical + `noindex` empty state (#215).
- Role-aware top bar + mobile menu (#212); About removed from it (#213);
  footer alignment (#218).
- Location editor: sticky section jump links + status chip menu, Listing
  status panel removed (#216); sticky Back link, uniform Edit/Deals/Menu
  buttons, Activity as its own view `/account/activity` (#221).
- Future backlog (not built): QR-code menu (paid; its visibility rule
  conflicts with the free/public menu decision, user confirmation needed
  before build); city landing pages `/indian-restaurants/{city}` for SEO.

## Landed 2026-09-24, wave 8 (#199-#206)
- **Menu engine** (#206, free tier, never `is_paid`-gated): groups + items
  (one free-text price OR 1-6 size options), reorder, audit-logged, public
  `GET /locations/{id}/menu`; Menu section in the location editor
  (owner/assigned manager/admin) + public menu page with JSON-LD
  `hasMenu`. Migration `0013_menu`. No soft activate/deactivate toggle
  (items are deleted instead).
- Dish photos built but OFF behind `menu_item_photos_enabled` (#206);
  upload/attach/remove return 403 `menu_photos_disabled` while off. Gate
  by `is_paid` when billing lands.
- `set_platform_flag` management command (#206), documented in
  `docs/SCRIPTS.md`.
- "More deals & specials" for registered users: `upcoming_deals` on
  `GET /locations/{id}` (null for public/unassigned callers) + restaurant-
  page section (#203); diner cards show days only (#205).
- Deal dates now required: `start_at` required, `end_at` required unless
  `ongoing: true`; "Ongoing (no end date)" checkbox (#203). No migration.
- Signed-out deal badge is the sign-in link: "Sign in to see deals" link
  (#201), then the badge itself became the link, banner on the restaurant
  page (#203).
- Favourites tiles show a "Deal(s) available today" panel with up to 2
  titles (`has_deal_today`, `deal_titles_today` on `/auth/me/follows`,
  #204).
- Deals shortcut button on the manager "Locations I manage" card and owner
  location rows (#202).
- Docs: wave-7 batch (#199), DECISIONS.md `user_profile` CCPA note (#200).

## Landed 2026-09-23, wave 7 (#197-#198)
- CCPA export + approved erasure now cover `user_profile` (#198): export
  gains `user_profile` (null when absent) and `data_scope.user_profile`
  (0 or 1); approved erasure hard-deletes the row, which also releases the
  #195 name lock; dev `delete_user_data` script mirrors it. No migration.
- DECISIONS.md wave-6 entries recorded (#197): activity tracking, name
  set-once, soft-delete gaps, S3 resize correction.
- Wave-6 docs batch merged (#196).

## Landed 2026-09-23, wave 6 (#192-#195)
- Admin Owners report: `GET /admin/owners` + `/admin/owners` page, linked
  from nav and the Overview tile (#192). Read-only; add-owner not built.
- Soft-delete listing (#193): admin "Delete listing" stamps
  `restaurant_brand.deleted_at` and auto-deactivates active locations to
  `owner_deactivated`; admin restore endpoint + "Deleted listings" filter;
  warning confirm dialog. Migration `0011`.
- Registered-user activity tracking (#194): searches + tile clicks for
  registered users only, 12-month retention, admin per-user view
  (`/admin/registered-users/[userSub]`), covered by CCPA export/delete.
  Migration `0012`.
- Display name is set-once (#195): `PATCH /auth/me` returns 409
  `name_locked`; admin change via `set_user_name` management command.
- Live in dev: migrations 0009-0012 applied via `alembic_upgrade`
  (2026-09-23).
- Wave-5 docs batch merged (#191).

## Landed 2026-09-23, wave 5 (#172-#190)
- **Deals engine live in dev** (deals reopened by the user 2026-09-23;
  payments/billing stay deferred). Deals are FREE-tier, no `is_paid` gate:
  - Backend (#185): `deal` table (`0009_deal`), owner/assigned-manager/admin
    CRUD, `GET /search?has_deals_today`, public `has_deal_today` boolean,
    deal content only for registered_user/admin/owning owner/assigned
    manager; `deal_expiry` cron flips expired deals with an audit row.
  - Policy docs reconciled (#186): public sees only "deal(s) available
    today"; root/backend `CLAUDE.md` + `DECISIONS.md` updated.
  - `deal_expiry` Lambda now a container image reusing the API image
    (#187), applied to dev via terraform 2026-09-23.
  - Frontend (#188): "Deals & specials" section in the location editor,
    "Deals today" search filter, tile badge, restaurant-page deal cards.
  - Two parallel `0009` Alembic heads merged (`0010_merge_0009_heads`) +
    `deal_expiry` engine dispose in `finally` + single-head guard test
    (#190).
  - Live in dev: `alembic_upgrade` applied (deal + last_seen_at
    migrations); `deal_expiry` Lambda runs and returns `{"expired": 0}`.
- Admin: Platform Overview page + `sort=followers` (#181); registered-user
  count, Cognito-backed (#180); registered-users report + `last_seen_at`
  tracking (#184); listings filters by owner/name/status/tier/city/claimed
  (#177); follower count on the listings tile (#178).
- Follower count on owner/manager dashboards only (#174); manager activity
  feed, narrower than owner's (#175); owner/manager preview of the
  diner-only follow icon on their own listing (#173).
- Real hard-delete for a location, closing the delete-brand dead end
  (#176).
- Fixes: follow icon position + stale My Favourites (#172); "Closed now" vs
  "Closed today" on console tiles (#179); manager location list shows the
  restaurant name + "Forgot password?" copy (#182); manager/owner/admin
  photo upload (frontend was still using PUT against a presigned-POST URL)
  (#183).
- BRD v3.8 (#189): current functionality by role, future items, known gaps;
  deals aligned as free-tier.

## Landed 2026-09-22, wave 4 (#165-#170)
- Terraform: S3 lifecycle plan warning fixed; DynamoDB `use_lockfile`
  migration deliberately left as a flagged human follow-up (#165).
- CCPA export/deletion now covers `listing_report` reporter data, matched
  by Cognito sub not free-text email (#166); frontend DataExport type
  caught up to match (#168).
- Admin claims queue warns when a claim approval couldn't add the
  claimant to the Cognito owner group (#167).
- **Restaurant status lifecycle shipped** (#169): owner self-service
  active / owner_deactivated / coming_soon toggle; closed_pending_reopen
  is one-way from the owner side, reopening needs an admin-approved
  request via a new `/admin/reopen-requests` queue. Hidden locations 404
  on direct URL and are excluded from search. Known gap: the manager's
  own dashboard list still filters to active-only.
- **Follow button shipped** (#170): heart icon on restaurant tiles and the
  detail page, registered_user only (matches the existing backend rule),
  hidden for owner/manager/admin, sign-in redirect when signed out.
- Manager console redesign (#163, merged) now reflected as Done.

## Landed 2026-09-22 (#151-#162)
- Site copy: "Indian restaurant" -> "desi restaurant" across user-facing
  text and the SEO title convention (#151).
- Top-bar account menu is role-aware: owner/manager get Account + Profile
  anchor, diner gets My Favorites (#152).
- Search location box now actually geocodes the typed city (#153) -- was
  previously cosmetic only, always showed the Dallas-default area.
- Dev seed: restaurants across more DFW cities, short test-user emails
  (`ownerN@test.com` / `Test123$`) (#154).
- Manager assignment rules: configurable caps (Postgres `platform_config`
  table, not DynamoDB -- see DECISIONS.md), same-owner-only, named-location
  error messages (#155).
- Restaurant page: back link + cuisine tags grouped/labeled (#156).
- Owner/manager console: hours refresh without a hard reload; tiles show
  the next opening time instead of a bare "Closed" (#157).
- **Production bug fixed**: CSV bulk import silently dropped every row's
  cuisine `type` column since the feature shipped (#158).
- Restaurant location phone is now required (#159).
- Owner-scoped activity/audit log, `GET /auth/me/activity` (#160).
- Editable display name for registered_user/manager, new `user_profile`
  table (#162).
- Follow-any-role (#161) was built then **closed unmerged** per user
  clarification: follow stays registered_user-only, not opened to
  owner/manager/admin.

## Recently landed (2026-09-17 → 2026-09-19, PRs #64–#134)
- Auth: sign-up / forgot-password / remember-me, post-confirmation role Lambda,
  account dropdown + logout, password reveal toggle, session uses the Cognito ID
  token (#79–#88, #97).
- Owner/admin: owner dashboard (tier + managers), manager discovery, admin
  parity, CSV bulk import, create-restaurant flow, CCPA export/delete (#70,
  #77–#78, #93–#94, #99).
- Reliability: Lambda management commands no longer reuse a stale DB engine,
  Aurora pool sizing + dashboard fetch cap (#100–#102, #114).
- Public site: sticky header (Add Your Restaurant middle / Sign In right),
  default coffee-cup image everywhere, redesigned restaurant profile (carousel,
  info card, hours starting today, about/specialties), report-a-problem,
  fine-grained tag filter, paid-first sort, search by restaurant name (#103–#113,
  #117, #122–#127, #133–#134).
- Claims: claim flow test setup (`dev_unclaim`), claim CTA hidden while a claim
  is pending, admin pending-claims queue `GET /claim` (#121, #128–#129, #133).
- Admin/account: notifications bell (`GET /admin/notifications`), account page
  redesign + role-specific layouts (#130–#132).
- Dev data: taxonomy, random hours, fictional phones seeded on dev (#109,
  #115, #118).
- BRD v3.7 (admin capabilities) (#111).

## Also landed (2026-09-19, #135–#147)
- Search Filters dropdown + chips (#135); admin console left-sidebar layout (#136).
- Claim approval adds the claimant to the Cognito `owner` group (#138 IAM applied to dev, #139).
- Geocode backfill run on dev: all 26 restaurants now have coordinates (#140, #143, #145).
- Owner console: single Business account page at `/account` (#142, #147); Add restaurant collects address/phone/website and geocodes (#144); authenticated fetches uncached (#141); scripts guide `docs/SCRIPTS.md` (#146).
- Payments/subscriptions/refunds deferred by decision (deals were deferred
  here too, reopened 2026-09-23 -- see wave 5).

## Known gaps (2026-09-25)
- `restaurant_cuisine` table deprecated (#230), still present; drop it in
  a later migration.
- `manager_not_found` message reveals whether an email has an account
  (left as is, pending a decision).
- Admin alert/UI for blocked cross-owner manager assignments not built
  (reason is only in the server log, #229).
- #230's Postgres/PostGIS-guarded search test has not been executed;
  #233 and #230's real pages were not viewed in a browser.
- Manager's own dashboard list (`GET /auth/me/managed-locations`) still
  filters to active locations only (hidden/coming-soon ones don't show).
- Admin new-user feed covers owner accounts only (no local diner user table;
  diner count/report are Cognito-backed via #180/#184).
- Soft-deleted listings (#193): admin notification counts still include
  items on deleted brands; approving a reopen request for a deleted
  brand's location leaves it invisible until the brand is restored.
- Activity tracking (#194): no per-user event cap; an admin viewing a
  diner's activity is not audit-logged.
- Admin owner/user directories are read-only reports (#184, #192); add
  owner, manual confirm, disable/enable and password reset not built.
- Social login not started. Payments/billing/refunds/payment reports
  deferred by decision. Deal alerts to followers not started.
- Menu (#206): prices are free text (not machine-readable); dish photos
  off.
- `NEXT_PUBLIC_CONTACT_EMAIL` set in Amplify (#150, applied to dev).

## Architect (schema + contracts)
- [x] 13 entities modeled, 2 migrations written (never run)
- [x] DATA_MODEL.md + API_CONTRACTS.md cover all Phase 1 endpoints
- [x] Location-manager contract, id/slug restaurant lookup contract — implemented + tests green
- [x] `GET /restaurants` (owner-scoped list) and `GET /cuisine-tags` (public)
      contracts written — implemented + tests green
- [x] Phase 1 completion plan produced (priority order + agent ownership for
      remaining pages: login, claim flow, admin claims queue, owner portal)

## Backend (FastAPI)
- [x] `/search`, `/restaurants` CRUD + owner-scoped list, `/restaurants/{id}/locations`
- [x] `/locations` CRUD + hours + photos sub-resource
- [x] `/locations/{id}/managers` (assign/list/remove)
- [ ] PR #78 (draft, not yet merged): `GET /auth/me/managed-locations`
      (a manager can now discover their own assigned locations without a
      location id up front); manager reactivation (soft-remove then
      re-assign to the same location) verified working, no bug found;
      platform admin full-access parity on `PATCH /locations/{id}`,
      `PUT /locations/{id}/hours`, and all four `/locations/{id}/photos*`
      routes (`POST /locations` and `POST /locations/{id}/managers` stay
      owner-only, deliberately — see `docs/DECISIONS.md`)
- [x] `/claim` (submit/approve/reject), `/auth/me`
- [x] `/cuisine-tags` (public read list)
- [x] `/restaurants/{id}/follow` (follow/unfollow, both idempotent) +
      `/auth/me/follows` (paginated) — PR #66, closes the tracked
      `docs/PROJECT_PLAN.csv` gap (`user_follow` table existed, no
      endpoint did)
- [x] CCPA data export/deletion (PR #70) — `GET /auth/me/data-export`
      (synchronous JSON, no async job/SES), `POST`/`GET /auth/me/data-deletion` +
      admin `/data-deletion/{id}/approve|reject` (review queue modeled on
      `/claim`). New `data_deletion_request` table + nullable
      `owner_account.personal_data_deleted_at` column (migration
      `20260916_0004`). `user_follow` hard-deleted on approval;
      `location_manager`/`claim_request` redacted in place;
      `owner_account` anonymized in place (never hard-deleted);
      `audit_log` retained untouched. See DECISIONS.md "CCPA data
      export/deletion" for the full reasoning — closes the tracked
      `docs/PROJECT_PLAN.csv` gap
- [x] Deals engine (#185, live in dev, free-tier)
- [x] Menu engine (#206, live in dev, free-tier; photos built but OFF)
- [ ] Stripe — Phase 2, deferred by decision
- [x] Dev/test seed script (`backend/app/scripts/seed_dev_data.py`, PR #46)
      — small, idempotent owner/brand/location/manager/claim rows across 3
      "(Dev Seed)"-labeled brands. Blocked on a human step it can't do
      itself: needs 6 real Cognito users created first (2 owner, 2 manager,
      1 admin, 1 registered_user — see the script's own header for the
      exact `aws cognito-idp` commands), their emails filled into
      `backend/app/scripts/seed_dev_identities.json` (gitignored, copied
      from the `.example` template). Also can't be run from a laptop even
      then — Aurora has no network path outside this Lambda's VPC (no NAT,
      no bastion, no RDS Data API — checked against `infra/modules/
      networking`/`infra/modules/aurora`), so `app/main.py`'s `handler` now
      branches on a direct `aws lambda invoke` management-command payload
      (`app/scripts/management.py`) as the way to actually run it once the
      real backend image is deployed (see next bullet down and "Blocking
      next steps" below).
- CSV bulk restaurant import (PR #93, draft) — extends PR #74's JSON
  bulk-import with a CSV path on the same `bulk_import_restaurants`
  management command: per-row `owner_email` resolution, free-text
  cuisine `type` matching (unmatched reported, not failed), new
  `restaurant_brand.website` column. New human-run
  `scripts/bulk_import_restaurants_csv.py` geocodes via Nominatim on the
  human's own machine (not inside the Lambda — no NAT Gateway, no
  internet route). Not yet applied to real AWS (migration file only).
- Container image built (Dockerfile); ECR repo now exists, but only a
  placeholder `:bootstrap` image has been pushed (one-time, to unblock
  Lambda's first create) — the real backend image still needs its first
  push, which happens automatically via `deploy-backend.yml` on the next
  `backend/**` merge to `main`
- S3 image resize pipeline (`docs/PROJECT_PLAN.csv` "S3 image resize
  pipeline") — code complete: presigned-upload-URL endpoint switched to
  presigned POST with a `raw/` key (S3-enforced 5MB cap — see
  DECISIONS.md), `POST /locations/{id}/photos` now stores the predicted
  `processed/`/`thumbnails/` keys instead of waiting on the async resize,
  new resize Lambda (`backend/app/lambda_handlers/resize_photo.py`)
  writes a 1200px processed JPEG + a 400px thumbnail (thumbnail was a
  user-requested addition beyond the BRD spec) then deletes `raw/`. Not
  deployed yet — needs its own `terraform apply` + one-time `:bootstrap`
  ECR push + `DEV_DEPLOY_RESIZE_ROLE_ARN` GitHub secret before it runs
  for real (see the PR)

## Frontend (Next.js)
- [x] Project scaffold, typed API client, auth helpers, route skeleton
- [x] Homepage built and merged: "Spice Market" direction, fully tokenized
      theme (Tailwind `brand.*` colors/fonts/radii/shadows — no hardcoded
      hex/fonts in components, so a future L&F change is a values-only edit)
- [x] Homepage wired to the real `/search` API client with graceful
      empty/error states — no fabricated restaurant data
- [x] Search results page and public restaurant detail page built (real
      results/pagination, hours, gallery, unclaimed-listing CTA)
- [x] Real Cognito login flow (email/password, in-memory token storage,
      server-verified session cookie — never localStorage)
- [x] Claim submission page + admin claims review queue (both Server
      Actions independently re-verify session/role server-side per call)
- [x] Owner dashboard + location editor (info, hours, photo gallery with
      free/paid limits, manager assignment with the 2-manager cap) —
      real presigned-S3 upload, 404/403 indistinguishable to unauthorized
      callers
- [x] Global error boundary (`app/error.tsx`) — found missing while manual
      testing; a data-fetch failure was falling through to Next.js's raw
      dev error screen instead of a graceful, branded state
- [x] Marketing copy reworded off repetitive "Indian" phrasing — new
      headline "Discover your taste," tagline "Discover Your Taste"
- [ ] PR #88 (draft, not yet merged): signed-in account dropdown in the
      shared `TopBar` (Hello, {name}, falling back to email; Profile →
      `/account`, Security → new `/account/security` change-password page,
      Logout). `TopBar` is now an async Server Component
      (`getServerSession()` + `GET /auth/me`); signed-out rendering is
      unchanged. Logout: new `DELETE /api/auth/session` route +
      `stopSessionKeepAlive()` + best-effort Amplify `signOut()`. Also
      fixed two real bugs this surfaced: `app/error.tsx` (a required
      Client Component) broke once `TopBar` pulled in `next/headers`
      (fixed via a new `TopBarShell.tsx` presentational split), and a
      375px mobile header overflow (fixed by hiding the "Add Your
      Restaurant" CTA below `sm:` only when signed in).
- [x] **`next build`/`next lint` fixed** — `next.config.ts` needed Next 15;
      converted to `next.config.mjs` (plain JS, works on the pinned Next
      14.2.18 — no version bump, per root `CLAUDE.md`'s settled Next 14
      stack decision). Verified with a real `next build` (success) and
      `next lint` (starts normally, no config-load error).
- `npm install` still unverified against the project's own npm registry
  (sandbox network issue) — verified once again against the public
  registry as a one-off; confirmed `@aws-amplify/auth@6.6.5` doesn't exist
  there (public jumps 6.5.2 → later 6.x series) — pin unchanged, needs a
  look separately. Also noted in passing: npm flags `next@14.2.18` itself
  for a known security advisory (nextjs.org/blog/security-update-2025-12-11)
  — separate from this fix, flagged for awareness.

## Infra (Terraform)
- [x] Modules written: aurora, ecr, lambda, cognito, s3, amplify, ses (deferred), eventbridge, iam, networking
- [x] **Applied to `swarasa-dev` (091823298313) on 2026-09-15 — all 61
      resources live**: Aurora Serverless v2 (PostGIS not yet enabled —
      needs an Alembic migration run), Lambda + API Gateway, Cognito user
      pool (4 groups, no users yet), ECR repo, S3 media bucket + CloudFront,
      Amplify app, IAM roles, networking (VPC, subnets, endpoints)
- Fixed along the way: Aurora `engine_version` `15.4` was deprecated by AWS
  mid-Phase-1 (bumped to `15.18`); several `description` fields on security
  groups / the DB subnet group used an em-dash, which AWS rejects as
  non-ASCII (swapped for a plain hyphen)
- **No seed data exists anywhere yet** — `restaurant_brand`/
  `restaurant_location`/etc. tables are empty, no Cognito users in any of
  the 4 roles. The seed script now exists (see Backend section above) but
  hasn't run against real Aurora — still needs the 6 Cognito users created
  and the real backend image deployed first
- State key convention set (`envs/dev/terraform.tfstate`) — in use, no
  migration needed (fresh state store on a fresh account)
- S3 image resize pipeline infra written, not yet applied: new
  `infra/modules/lambda_resize` module (resize Lambda, no VPC — S3-only,
  never touches Aurora), a second `module "ecr_resize"` (service_name
  "resize"), a resize-scoped IAM role (S3 get `raw/*`, put `processed/*`
  + `thumbnails/*`, delete `raw/*` only) and its own GitHub Actions OIDC
  deploy role, an `aws_s3_bucket_notification` wiring the media bucket's
  `raw/` prefix to it, and an `expire-stale-raw-uploads` S3 lifecycle
  rule as a cost backstop. See the PR's post-merge checklist for the
  exact human steps (apply, bootstrap image push, GitHub secret)
- Cognito post-confirmation Lambda written (PR #84), not yet applied:
  `infra/modules/cognito` extended with a small zip-packaged Lambda
  (`cognito-idp:AdminAddUserToGroup` on this one pool's ARN only, its own
  IAM role, never shared with the API Lambda's role) wired via
  `lambda_config { post_confirmation = ... }` — assigns a newly-confirmed
  sign-up to its `custom:role` pool group. No ECR/container image needed
  (stdlib + boto3 only); `data.archive_file` zips the handler straight
  from `backend/app/lambda_handlers/cognito_post_confirmation.py`, so
  Terraform itself is the deploy mechanism, no DevOps pipeline involved

## DevOps (CI/CD)
- [x] `deploy-backend.yml` reviewed and fixed (PR #39) — the image-scan
      critical-findings gate could be silently skipped on a workflow re-run;
      now unconditional
- [x] OIDC role, ECR repo, and `DEV_DEPLOY_ROLE_ARN` GitHub secret are all
      real now (2026-09-15) — pipeline is ready to fire
- [ ] Still never actually run — needs a real push under `backend/**` to
      `main` to trigger the first end-to-end pipeline run
- `deploy-resize.yml` written (S3 image resize pipeline) — mirrors
      `deploy-backend.yml`'s exact pattern for the resize Lambda's own
      image, its own path filter, its own OIDC role. Human review
      required before it's live, same as `deploy-backend.yml` was; not
      yet run even once — needs `terraform apply`, the one-time
      `:bootstrap` push, and the `DEV_DEPLOY_RESIZE_ROLE_ARN` secret first

## QA / Tests
- [x] pytest: 109 passing, 3 skipped (need real Postgres), 0 failing
- [x] Playwright e2e: 17 passing, 12 explicitly skipped (`test.fixme` with
      reasons, not silently disabled) — covers public page rendering,
      mobile viewport (375px), unauthenticated-redirect, and the new error
      boundary. Skipped: anything needing real Cognito/live backend data
      (claim approval, owner/manager permission boundaries, geo search)
- Real gap found and flagged (not fixed — out of QA's scope): zero
  `data-testid` attributes anywhere in `frontend/src`; e2e suite falls back
  to role/text/aria selectors. Fast-follow, not a blocker.

## Process
- [x] Draft-PR-until-Architect-approved safeguard live (merge button
      disabled during review)
- [x] `docs/CMD_LOG.md` write pattern fixed — orchestrator-only now,
      feature branches no longer touch it (was causing a merge conflict on
      nearly every PR)
- Flagged, non-blocking gaps: no presigned-upload endpoint for claim
  documents; no list-all-pending-claims endpoint (admin queue is
  lookup-by-id only); no `data-testid` convention (above); manager has no
  way to discover assigned locations from the dashboard (owner-scoped
  `GET /restaurants` has no manager path); `cover_photo_url` has no photo
  id, so an already-set cover can't be explicitly deleted (only replaced)

## Blocking next steps
1. Adopt a `data-testid` convention (Frontend Dev) so the e2e suite's
   selectors are more resilient — not urgent, but the fast-follow to do
   before it's a pain to retrofit
2. Seed script now exists (`backend/app/scripts/seed_dev_data.py`, PR #46)
   — what's left is human/AWS steps it deliberately can't do itself:
   (a) create 6 real Cognito users (2 owner, 2 manager, 1 admin,
   1 registered_user — exact commands in the script's own header) and
   fill their emails into `seed_dev_identities.json`; (b) get step 3 below
   done so a real image is running; (c) run
   `aws lambda invoke --function-name swarasa-api-dev --payload
   '{"_management_command": "seed_dev_data"}' ...` (explicit per-command
   approval, same as any AWS CLI use here) — this is the only run path
   that actually reaches Aurora, since it has no network route outside
   this Lambda's VPC (no NAT/bastion/RDS Data API)
3. Trigger the first real `deploy-backend.yml` run (merge something under
   `backend/**`) so the Lambda serves the real FastAPI app instead of the
   `:bootstrap` placeholder
