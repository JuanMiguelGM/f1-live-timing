# F1 Live Timing Board

A real-time Formula 1 timing dashboard built with Ruby on Rails. Shows timing data, positions, gaps, sector times, and telemetry during races, qualifying, and practice sessions, sourced from the [OpenF1 API](https://openf1.org).

![Homepage](docs/screenshot_homepage.png)

![Timing Tower](docs/screenshot_timing.png)

## Features

- **Timing tower** with position, driver, interval, gap, last/best lap, sector times, tire compound, pit stops, and speed trap
- **Track map** with car positions rendered as team-colored dots on an SVG circuit outline
- **Season calendar** with race cards, session status badges, and winner display
- **Off-session dashboard** with countdown to next session and last session results
- **Real-time updates** via ActionCable during live sessions (auto-detects live sessions, polls OpenF1 every 5s)
- **Race control feed** with flag status banner (green/yellow/red/SC/VSC)
- **Weather strip** showing air/track temperature, humidity, wind, and rain indicator
- **Team radio panel** with audio playback
- **Fastest lap** toast notifications and purple row highlighting
- **Position change** animations with up/down arrows
- **Sector time coloring** (green = personal best, purple = session best)
- **Responsive layout** that stacks on narrower viewports
- **Local timezone** display for all session times

## Tech Stack

- Ruby 4.0.1 / Rails 8.1.2
- SQLite (WAL mode)
- Tailwind CSS v4
- ActionCable (async adapter, no Redis needed)
- Stimulus controllers
- concurrent-ruby for threaded polling
- RSpec + FactoryBot (122 specs)
- RuboCop with rails + rspec plugins

## Setup

```bash
bin/setup
```

## Seed Data

Sync race data from the OpenF1 API:

```bash
bin/rails 'openf1:sync_season[2026]'     # Sync races and sessions
bin/rails 'openf1:sync_drivers[9839]'     # Sync drivers from a session
bin/rails 'openf1:sync_timing[9839]'      # Sync timing data
bin/rails 'openf1:sync_positions[9839]'   # Sync car positions
```

Or seed everything at once:

```bash
bin/rails db:seed
```

## Run

```bash
bin/dev
```

Then open http://localhost:3001

## Tests

```bash
bundle exec rspec           # Run full suite (122 specs)
bundle exec rubocop         # Lint (0 offenses)
```

## Data Source

All data comes from the [OpenF1 API](https://openf1.org) — a free, community-maintained Formula 1 live timing API. No API key required.

## License

This project is for personal/educational use.
