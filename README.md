# Rails Events

Imports events from Billetto and lets signed-in users like/dislike them.

## Requirements

- Ruby 4.0.5 (see `.ruby-version`)
- PostgreSQL - running
- Redis - running (needed for Sidekiq)

## Setup

```bash
cp .env.example .env        # fill in BILLETTO_API_KEY/SECRET, CLERK keys
bundle install
bin/rails db:prepare
bin/rails catalog:ingest    # pulls events from Billetto
```

## Run (3 terminals)

```bash
redis-server                                # Terminal 1 - skip if already running
bundle exec sidekiq -C config/sidekiq.yml   # Terminal 2 - Clerk webhook job
bin/rails server                            # Terminal 3
```

Open <http://localhost:3000>.

## Tests

```bash
bundle exec rspec
```
