# F1 Live Timing Board — Implementation Plan

## Context

Real-time Formula 1 timing dashboard showing cars on a track map during races, qualifying, and practice sessions. Displays timing data, positions, gaps, sector times, and telemetry sourced from the OpenF1 API.

**Tech stack**: Ruby 4.0.1, Rails 8.1.2, SQLite, Tailwind CSS v4, ActionCable, Stimulus, RSpec, RuboCop
**Data source**: OpenF1 API (`api.openf1.org/v1`)
**Target**: Desktop-primary, single-user, auto-detect live sessions

---

## Phase 1: Rails Scaffold + Models + API Client + Data Sync [COMPLETED]

### 1.1 Rails app generation
```bash
rails new . --database=sqlite3 --css=tailwind --skip-jbuilder --skip-action-mailbox --skip-action-mailer --skip-active-storage --skip-action-text
```

### 1.2 Gems added
- `rspec-rails`, `factory_bot_rails` (test group)
- `rubocop`, `rubocop-rails`, `rubocop-rspec` (dev/test group)
- `webmock` (test group — for stubbing HTTP in specs)
- Uses `net/http` (stdlib) for API calls — `httpx` was dropped because webmock doesn't support it

### 1.3 Config files
- `.rubocop.yml` — Uses `plugins:` (not `require:` for rubocop v1.85+), excludes `db/migrate/`, tuned Metrics (MethodLength: 20, AbcSize: 30, CyclomaticComplexity: 20)
- `spec/rails_helper.rb` — FactoryBot include, `require 'webmock/rspec'`
- `spec/support/factory_bot.rb`

### 1.4 Database models (8 tables)

| Model | Key fields | Relations |
|-------|-----------|-----------|
| **Team** | name, colour (hex) | has_many :drivers |
| **Circuit** | api_key (unique), short_name, name, country, svg_data, track_coordinates_json | has_many :races |
| **Season** | year (unique) | has_many :races |
| **Race** | api_meeting_key (unique), name, official_name, start_date, end_date | belongs_to :season, :circuit; has_many :sessions |
| **Driver** | number, full_name, name_acronym, headshot_url | belongs_to :team; has_many :timing_entries, :car_positions |
| **Session** | api_session_key (unique), session_type, status, start_date, end_date | belongs_to :race; has_many :timing_entries, :car_positions; scopes: live, finished, upcoming, by_date |
| **TimingEntry** | position, gap_to_leader, interval, last_lap_time, best_lap_time, sector_1/2/3_time, sector_1/2/3_pb, sector_1/2/3_sb, tire_compound, tire_age, pit_stop_count, speed_trap | belongs_to :session, :driver (unique composite index); scope: by_position |
| **CarPosition** | x, y, z, recorded_at | belongs_to :session, :driver (unique composite index) |

### 1.5 Service objects
- `app/services/open_f1_client.rb` — Net::HTTP client, BASE_URL `https://api.openf1.org/v1`, methods: meetings, sessions, drivers, laps, stints, positions, locations. Custom `ApiError`.
- `app/services/sync/meetings_sync.rb` — Creates Season, Circuit, Race from API. Idempotent via find_or_create_by.
- `app/services/sync/sessions_sync.rb` — Creates Sessions, determines status (upcoming/live/finished) from dates.
- `app/services/sync/drivers_sync.rb` — Creates Teams and Drivers from session data.
- `app/services/sync/timing_sync.rb` — Syncs positions/intervals, laps (with personal/session best computation), and stints (tire compound/age/pit count).
- `app/services/sync/positions_sync.rb` — Syncs latest car x/y/z coordinates per driver.

### 1.6 Rake tasks + seeds
- `lib/tasks/openf1.rake` — `openf1:sync_season[year]`, `openf1:sync_drivers[session_key]`, `openf1:sync_timing[session_key]`, `openf1:sync_positions[session_key]`
- `db/seeds.rb` — Syncs current year meetings, sessions, drivers. Handles ApiError.

### 1.7 Specs
- 8 model specs, 8 factory files, 4+ service specs (OpenF1Client with webmock stubs, MeetingsSync, DriversSync, SessionsSync)

### Notes
- Tailwind CSS v4 uses CSS-first config — `@source` directives in `app/assets/tailwind/application.css` are required for class detection
- Dev server runs on port 3001 (port 3000 in use by another app)

---

## Phase 2: Core UI — Dashboard + Timing Tower + Track Map [COMPLETED]

### Routes
```ruby
root 'dashboard#show'
resources :races, only: %i[index show]
resources :sessions, only: [:show] do
  member do
    get :timing_data   # JSON
    get :positions      # JSON
  end
end
```

### Controllers
- `DashboardController#show` — Finds current session (live > latest finished > next upcoming), loads timing entries + car positions with eager loading
- `SessionsController` — show, timing_data (JSON), positions (JSON). JSON split into private helpers: timing_entry_json, timing_fields, sector_fields, car_position_json
- `RacesController` — index (season calendar), show (race detail with sessions list)

### Views (dark theme, `bg-gray-950 text-gray-100 font-mono`)
- `layouts/application.html.erb` — Dark theme layout with navbar + full-height main
- `shared/_navbar.html.erb` — "F1 LIVE TIMING" logo, Calendar link, session info bar with status badge
- `shared/_session_status_badge.html.erb` — Green (live, pulsing) / Gray (finished) / Yellow (upcoming)
- `shared/_timing_tower.html.erb` — Sticky header table: P, Driver, Int, Gap, Last, Best, S1-S3, Tire, Pit, Spd
- `shared/_timing_row.html.erb` — Row with team color left border, color dot, driver acronym, formatted data
- `shared/_track_map.html.erb` — SVG with track outline + car dots (circle + driver number text)
- `dashboard/show.html.erb` — 60/40 split (track map left, timing tower right), empty state handling
- `sessions/show.html.erb` — Same layout for specific session
- `races/index.html.erb` — Grid of race cards
- `races/show.html.erb` — Race detail with session list

### Helpers
- `TimingHelper` — TIRE_COLORS/TIRE_SHORT hashes, format_gap, format_interval, sector_color_class (purple=SB, green=PB), tire_compound_class, tire_short_name, team_color_style, team_color_dot
- `TrackMapHelper` — track_map_bounds, normalize_car_position (maps raw x/y to SVG coordinates)

### Services
- `TrackMapBuilder` — Fetches location data, samples ~300 points, normalizes to 800x800 SVG viewBox, generates SVG path string, stores on Circuit

### Stimulus controllers
- `timing_tower_controller.js` — targets: container, tbody. Methods: updateRow, reorderRows, setCellText, formatGap
- `track_map_controller.js` — targets: container, svg, car. Method: updateCarPosition

### Specs
- 3 request specs (dashboard, sessions, races), 1 helper spec (timing_helper), 1 service spec (track_map_builder)

### Tailwind CSS v4 setup
The `app/assets/tailwind/application.css` file must include:
```css
@import "tailwindcss";
@source "../../views";
@source "../../helpers";
@source "../../javascript";
```

---

## Phase 3: Real-Time Data Pipeline [COMPLETED]

**Architecture**: `OpenF1 API ← poll 5s → LiveSessionPoller → DB upsert → ActionCable broadcast → Browser (Stimulus)`

### ActionCable
- `app/channels/application_cable/connection.rb` + `channel.rb` — Base classes
- `app/channels/session_channel.rb` — Streams typed messages per session, rejects invalid session IDs
- ActionCable mounted at `/cable` in routes
- `@rails/actioncable` pinned in importmap
- `app/javascript/channels/consumer.js` — ActionCable consumer

### Services
- `app/services/live_session_poller.rb` — Uses `Concurrent::TimerTask` (5s interval), polls timing + positions via existing sync services, broadcasts `:timing_update` and `:position_update` messages via SessionChannel. Handles API errors gracefully.
- `app/services/session_lifecycle_manager.rb` — Uses `Concurrent::TimerTask` (60s interval), checks for live sessions, auto-starts/stops LiveSessionPollers. Thread-safe via Mutex.

### JavaScript
- `app/javascript/controllers/live_session_controller.js` — Stimulus controller, subscribes to SessionChannel when `data-live-session-live-value="true"`, dispatches received data to timing_tower and track_map controllers. Shows/hides "CONNECTED" indicator.

### Initializer
- `config/initializers/live_poller.rb` — Starts SessionLifecycleManager in background thread on server boot (only in server process, not test/rake/console)

### Views updated
- Dashboard and session views wire up `live-session` controller with `data-live-session-live-value`
- Navbar shows "CONNECTED" indicator during live sessions

### Design decisions
- Single-process, threaded — no Redis/Sidekiq needed for this single-user SQLite app
- `concurrent-ruby` 1.3.6 comes as a Rails dependency, no extra gem needed
- Net::HTTP (stdlib) for API calls — webmock compatible

### Specs
- `spec/channels/session_channel_spec.rb` — subscribe/reject tests
- `spec/services/live_session_poller_spec.rb` — start/stop, polling + broadcast, error handling
- `spec/services/session_lifecycle_manager_spec.rb` — start/stop pollers based on session status

---

## Phase 4: Off-Session Experience + Calendar [COMPLETED]

### Dashboard off-session experience
- `DashboardController` refactored: only shows timing tower for live sessions, otherwise renders off-session partial
- `app/views/dashboard/_off_session.html.erb` — Shows countdown to next session + last session top-10 results table
- `app/javascript/controllers/countdown_controller.js` — Real-time countdown timer (days/hours/min/sec)
- `app/javascript/controllers/session_poll_controller.js` — Polls `/api/session_status` every 30s, auto-reloads page when a session goes live

### Session status API
- `app/controllers/api/session_status_controller.rb` — Returns `{ live: true/false, session_id, ... }` JSON
- Route: `GET /api/session_status` under `namespace :api`

### Enhanced race views
- `races/index.html.erb` — Past races dimmed with opacity, live races pulse green, upcoming in yellow. Shows race winner (P1 driver) on completed race cards.
- `races/show.html.erb` — Shows top-3 podium for finished sessions inline
- `app/helpers/race_helper.rb` — `race_time_status(race)` returns :live/:upcoming/:past, `race_winner(race)` finds P1 from finished Race session
- `RacesController` updated with eager loading for timing entries

### Specs
- Dashboard request spec updated for off-session rendering (last results, countdown)
- `spec/requests/session_status_spec.rb` — live/not-live/empty scenarios
- `spec/helpers/race_helper_spec.rb` — race_time_status and race_winner

---

## Phase 5: Extras — Flags, Radio, Weather, Notifications [COMPLETED]

### 3 new models + migrations
- `RaceControlMessage` — session_id, category, flag, scope, sector, message, driver_number, lap_number, recorded_at. Scopes: by_time, flags_only. Index on (session_id, recorded_at).
- `WeatherSnapshot` — session_id, air_temperature, track_temperature, humidity, pressure, wind_speed, wind_direction, rainfall, recorded_at. Scope: latest. Index on (session_id, recorded_at).
- `TeamRadio` — session_id, driver_id, recording_url, recorded_at. Scope: by_time. Index on (session_id, recorded_at).
- Session model updated with `has_many` for all three. Driver model updated with `has_many :team_radios`.

### Sync services
- `app/services/sync/race_control_sync.rb` — Syncs from `/race_control`, skips already-synced messages by recorded_at
- `app/services/sync/weather_sync.rb` — Syncs latest from `/weather`, only creates if newer than existing
- `app/services/sync/team_radio_sync.rb` — Syncs from `/team_radio`, matches drivers by number
- `OpenF1Client` — Added `race_control`, `weather`, `team_radio` methods

### LiveSessionPoller updates
- Now polls race_control, weather, team_radio in addition to timing/positions
- Broadcasts `:race_control_update` (with messages + current_flag), `:weather_update`, `:team_radio_update`

### UI components
- **Flag banner** (`_flag_banner.html.erb` + `flag_controller.js`) — Color-coded banner for GREEN/YELLOW/RED/SC/VSC flags, hidden during green flag
- **Race control feed** (`_race_control_feed.html.erb` + `race_control_controller.js`) — Timestamped scrollable panel, collapsible, auto-prepends new messages
- **Weather strip** (`_weather_strip.html.erb` + `weather_controller.js`) — In navbar: air/track temps, humidity, wind, RAIN indicator
- **Team radio panel** (`_team_radio_panel.html.erb` + `team_radio_controller.js`) — Collapsible panel with HTML5 audio players, NEW badge for unread
- **Fastest lap** — Purple row highlight (`fastest-lap-row` CSS class), toast notification popup lasting 4s
- **Position change arrows** — Green up / red down arrows with position delta, auto-remove after 5s
- `TimingHelper` — Added `FLAG_CLASSES` hash and `flag_message_class` helper

### Layout changes
- Dashboard and session views now use `flex-col` with bottom panel row (50/50 split: race control | team radio)
- Flag banner inserted between navbar and main content
- Weather strip added to navbar

### Specs
- 3 model specs, 3 factory files, 3 sync service specs
- Updated LiveSessionPoller and SessionLifecycleManager specs for new API methods

---

## Phase 6: Polish + Performance [COMPLETED]

### Performance
- N+1 query fix in `timing_sync.rb` — preload all entries once instead of querying per-driver per-sector
- N+1 query fix in `races_controller.rb` — use in-memory sort on preloaded associations instead of `.order()` re-query
- SQLite WAL mode enabled via `pragmas: journal_mode: wal` in `database.yml`
- `requestAnimationFrame` batching for car position updates in `track_map_controller.js`
- Debounced row reordering in `timing_tower_controller.js` via `requestAnimationFrame`

### Track map enhancements
- Smooth CSS transitions already present (`transition-transform duration-500 ease-linear` on car `<g>` elements)
- Batched position updates via `requestAnimationFrame` for smoother rendering

### Responsive design
- Track map stacks above timing tower on viewports < 1024px (`flex-col lg:flex-row`)
- Bottom panels (race control + team radio) stack vertically on < 640px (`flex-col sm:flex-row`)
- Timing tower table scrolls horizontally with `overflow-x-auto` and `min-w-[640px]`

### Code quality
- Full RuboCop compliance — 94 files, 0 offenses
- 9 system specs with Capybara (rack_test driver): dashboard, session navigation, calendar

### Specs added
- `spec/system/dashboard_spec.rb` — live session rendering, off-session view, countdown, last results
- `spec/system/session_navigation_spec.rb` — session detail, JSON timing endpoint
- `spec/system/calendar_spec.rb` — race calendar, race detail, navigation

---

## Dependency Graph

```
Phase 1 → Phase 2 → Phase 3 → Phase 6
                       ├──→ Phase 4
                       └──→ Phase 5
```

Phases 4 and 5 can run in parallel after Phase 3.
Phase 6 should be last (polishing what's already built).

---

## Current Status

| Phase | Status | Specs |
|-------|--------|-------|
| Phase 1 | COMPLETED | 52 specs |
| Phase 2 | COMPLETED | +22 specs (74 total) |
| Phase 3 | COMPLETED | +8 specs (82 total) |
| Phase 4 | COMPLETED | +9 specs (91 total) |
| Phase 5 | COMPLETED | +22 specs (113 total) |
| Phase 6 | COMPLETED | +9 specs (122 total) |

**All 122 specs passing, 0 RuboCop offenses.**

---

## Verification checklist

After each phase:
1. `bundle exec rspec` — all specs pass
2. `bundle exec rubocop --cache false` — no offenses
3. `bin/dev` — app boots and renders correctly on port 3001
4. After Phase 1: `rails openf1:sync_season[2025]` populates DB
5. After Phase 2: dashboard renders with seeded data
6. After Phase 3: during a live session, data updates in real-time in the browser
7. After Phase 4: off-session dashboard shows countdown + last results
8. After Phase 5: flag/weather/radio panels render during live session
9. After Phase 6: no N+1 queries, smooth animations, responsive layout

---

## Key technical decisions

- **Net::HTTP over httpx** — webmock doesn't support httpx; stdlib Net::HTTP works with webmock for testing
- **Tailwind CSS v4** — Uses `@source` directives (not JS config) for class detection
- **concurrent-ruby TimerTask** — Threaded polling, no Redis/Sidekiq overhead for single-user app
- **ActionCable async adapter** — In-process WebSocket, no external dependencies
- **RuboCop plugins syntax** — rubocop v1.85+ uses `plugins:` not `require:` in config
- **Dev server port 3001** — Port 3000 occupied by another app
