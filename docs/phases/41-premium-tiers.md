# Phase 41: Premium tiers

Branch: `claude/project-thread-xu1etz`, cut from `40-feat-branding`.
Not in the original plan: before the first store upload M reviewed what
the free tier carried and moved four more features behind Premium, keeping
the doctor report free so the free tier stays worth having. The yearly
plan gains a 7-day free trial, set up in the stores.
Requirement IDs: FR-27 (widened).

## What was done

### What is free and what is Premium now

`AppPremium.features` in `lib/config/app_config.dart` stays the only list
of what Premium covers. It grew from four features to eight:

| Always free, never time-limited | Premium |
| ------------------------------- | ------- |
| Logging attacks, check-ins and doses | Clinician share link (phase 34) |
| Weather feed, pressure and the always-shown factors (AQI, UV, daylight, sunrise and sunset) | Experiments (phase 30) |
| The daily risk level, its top factors and the trigger load meter on the risk screen | Extended environment factors (phase 35) |
| Medication log and overuse notes | Backup across phones (phase 33) |
| **Doctor report as PDF and CSV**, export and delete everything | **Your factors**: the per-factor lists with sample sizes (phase 20) |
| Questionnaires, routines, notifications | **How the risk level has done**: the accuracy self-audit (phase 36) |
| The risk home-screen widget (phase 26) | **Health data sync**: Apple Health and Health Connect import and write-back (phase 14) |
| | **Watch apps**: the Wear OS and Apple Watch companions (phases 27 and 28) |

The doctor report stays free on purpose: M's call was that gating it
would make the free tier useless. The home-screen widget stays free too:
there is only the one risk widget, and FR-16's "beyond the basic risk
widget" has nothing to gate yet. Any widget added later goes behind
Premium.

### Locks

Every lock reuses `PremiumLockCard` and keeps what the person already has:

- **Your factors**: the four bucket lists give way to the lock. The
  intro, the method page and the disclaimer stay, and the lock says the
  daily level with its top factors stays free on the risk screen.
- **Self-audit**: after ten attacks the settings entry still appears and
  the page shows the lock instead of the counts, the trend and the share
  switch. The frozen daily levels are still recorded, so subscribing
  later shows the whole history. Before ten attacks the page still says
  how many are needed, with no lock.
- **Health data**: the lock takes the place of the read switches, the
  write-back switch and Import now. A type that was switched on before
  Premium lapsed is still listed and can be switched off, which deletes
  what was imported, as before. `HealthSync` enforces it too: without
  Premium nothing can be switched on, `sync()` imports nothing even with
  consent left over, and an ended attack is not written back. The
  onboarding health page shows a one-line note instead of the switches,
  not a paywall.
- **Watch**: the phone still sends the watch a state, so the watch learns
  it is locked instead of showing a stale level. The state carries
  `locked: true`, the new `locked` label and no level, factors, pressure
  or attack. Both watch apps then show the note and hide the start, end
  and intensity controls. Commands that still arrive are applied as
  before: a locked watch shows no controls, so anything that comes in was
  tapped while Premium was on or before the watch heard it had lapsed,
  and an attack the person logged is theirs to keep. A change in Premium
  re-sends the watch state at once (`PremiumIdentitySync`).

### Watch protocol change

`WatchState` gains `locked` (sent only when true, read as false when
absent, so older phones and watches keep working) and `WatchLabels`
gains `locked`. The Dart package, the Swift package and the fixture
`state.json` moved together.

### Free trial on the yearly plan

The trial is a store offer, not an app clock: the app shows a trial only
when the store reports one for this customer, so it never promises a trial
to someone who has used theirs. `RevenueCatGateway.trialDaysOf` reads it
from the Play default option's free phase or the App Store introductory
price of zero. The yearly button then reads "Yearly, $19.99, first 7 days
free" and the terms gain a sentence saying the trial becomes a paid
subscription unless cancelled.

### Copy

The paywall lists the eight features and a new always-free card that names
the report, questionnaires, routines, reminders and the widget. The
Settings > Premium hint lists the new features first. New strings in all
seven languages plus the pseudo-locale; the translations were written
without a native-speaker review (CONFIGURATION item 16).

## Tests

- `premium_state_test.dart`: the feature set is the eight above; a trial
  is read from a Play free phase and an App Store zero intro price, and a
  discounted first month is not a trial.
- `premium_flow_test.dart`: the free-tier test now visits the method
  page, routines and notifications instead of "Your factors"; the yearly
  button shows the trial and the terms say what it becomes, or neither for
  a customer without one; "Your factors" and Health data show the lock
  and open the paywall while the risk screen and the method page stay
  open.
- `insights_screen_test.dart`, `audit_flow_test.dart`,
  `health_settings_screen_test.dart`: each screen locked, with what stays.
- `health_sync_test.dart`: without Premium nothing turns on, nothing is
  imported, switching off still deletes, and an ended attack is not
  written back.
- `watch_flow_test.dart`: the locked state, a command landing anyway, and
  Premium turning on unlocking the watch at once.
- `watch_protocol_test.dart`, `wear_app_test.dart`,
  `WatchProtocolKitTests.swift`: `locked` on the wire and on both watch
  screens.

## Acceptance criteria

- [ ] Sandbox purchases with the trial on both stores (Manual checks).
- [x] The free tier is still never time-limited (test kept).
- [x] The doctor report, PDF and CSV, opens with no lock (free-tier test).

## Manual checks

Use a staging build with the RevenueCat keys set and the trial offers
created (CONFIGURATION item 15).

1. **Locks.** With no subscription open Settings > Your factors, Settings
   > Health data and, after ten attacks, Settings > How the risk level has
   done. Each shows the lock; the risk screen and the doctor report do
   not. The watch shows the Premium note and no start button.
2. **Trial.** On a fresh sandbox account the yearly button says "first 7
   days free" and the terms mention the trial. Buy it; the locks lift and
   the watch shows the level within a few seconds. On an account that has
   used the trial the button shows the plain price.
3. **Lapse.** Let the sandbox subscription expire. The locks return, the
   watch shows the note, and a type switched on under Health data is
   still listed and can be switched off.

## What M must fill in

CONFIGURATION item 15 gains the trial: a 7-day free introductory offer on
the yearly subscription in App Store Connect, and a 7-day free trial offer
on the yearly base plan in Play Console. RevenueCat picks both up without
further setup.

## Risk and rollback

- To free one of the new features, remove it from `AppPremium.features`.
  Nothing else needs to change: the locks, `HealthSync` and `WatchSync`
  all read that set.
- The watch protocol change is backward compatible in both directions.
