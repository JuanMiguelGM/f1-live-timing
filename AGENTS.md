# AGENTS.md — F1 Live Timing Board

This document provides guidance to AI coding agents working with this repository.

## What is this project?

A real-time Formula 1 live timing dashboard that shows all cars on a track map during races, qualifying, and practice sessions. It displays timing data, positions, gaps, sector times, and other telemetry information sourced from the official F1 live timing API.

## Development Commands

### Setup
```bash
bin/setup       # Install dependencies and prepare database
bin/dev         # Start the development server (uses Procfile.dev)
```

### Testing
```bash
bundle exec rspec                    # Run full test suite
bundle exec rspec spec/models        # Run model specs only
bundle exec rspec spec/requests      # Run request specs only
bundle exec rspec spec/system        # Run system/feature specs
```

### Code Quality
```bash
bundle exec rubocop                  # Run linter
bundle exec rubocop -a               # Auto-fix offenses
```

### Database
```bash
bin/rails db:migrate                 # Run pending migrations
bin/rails db:seed                    # Seed sample data
bin/rails db:reset                   # Drop, create, migrate, seed
```

## Architecture Overview

- **Framework**: Ruby on Rails (latest stable)
- **Database**: SQLite (local development, single-user app)
- **CSS**: Tailwind CSS
- **Real-time**: ActionCable (WebSockets) for pushing live data to the browser
- **Testing**: RSpec with FactoryBot
- **Linting**: RuboCop with rails-specific cops
- **Ruby version**: See `.ruby-version` or `.tool-versions`

### Core Domain Models (planned)
- **Season** — F1 season (year)
- **Race** — Grand Prix event (name, circuit, date)
- **Circuit** — Track layout data (name, country, SVG/coordinates for map rendering)
- **Session** — Practice, Qualifying, Sprint, Race within a Grand Prix
- **Driver** — Driver info (name, number, team, color)
- **Team** — Constructor (name, color)
- **TimingEntry** — Live timing data per driver per session (position, lap time, sector times, gap, interval, tire compound, pit stops)
- **CarPosition** — Real-time x/y coordinates of a car on the track map

### Key Features (planned)
- Live track map with car positions updated in real-time
- Timing tower (position, driver, gap to leader, interval, last lap, best lap)
- Sector times with color coding (personal best, session best)
- Tire compound and pit stop tracking
- Session status (green flag, yellow, red, safety car, VSC)
- Mini sector breakdown

### Data Source
- **OpenF1 API** (`api.openf1.org`) — Free, unofficial F1 live timing API
- **FastF1** — Python library for historical F1 data (may use for track maps and historical analysis)
- Possible fallback: SignalR stream from the official F1 live timing service

## Coding Style

- Follow standard Ruby/Rails conventions
- Use RuboCop defaults plus `rubocop-rails` and `rubocop-rspec` extensions
- Write RSpec tests for all new code (models, requests, system tests)
- Keep controllers thin, push logic to models or service objects
- Use Tailwind utility classes for styling; avoid custom CSS unless necessary
- Prefer `frozen_string_literal: true` magic comment in all Ruby files
- Use meaningful variable names; avoid abbreviations
- JavaScript for real-time map rendering should be clean and well-organized (Stimulus or vanilla JS)

## Security

- No API keys or tokens in the repository.
- Store any credentials in environment variables or Rails credentials.

## Git Workflow

- Main branch: `main`
- Feature branches: `feature/<description>`
- Bug fixes: `fix/<description>`
- Write meaningful commit messages describing the "why"
