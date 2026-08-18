# Billetto Rails Test

A Ruby on Rails application that integrates with the Billetto API to fetch and ingest events, displays them in a web interface, and allows authenticated users to upvote or downvote events.

## Features

- Fetch events from the Billetto API
- Import and persist events in PostgreSQL
- Idempotent event imports
- Background event imports using Active Job
- Clerk authentication
- Sign in / sign out
- Authenticated event voting
- One vote per user per event
- Upvote and downvote counts
- Database-level integrity constraints
- RSpec test coverage
- Billetto API error handling

---

## Tech Stack

- Ruby
- Ruby on Rails
- PostgreSQL
- RSpec
- Clerk
- Billetto API
- Active Job
- Importmap

---

## Architecture

The application separates external API integration, data transformation, persistence, background processing, and web presentation.

## Requirements
Make sure the following are installed:

    * Ruby
    * Bundler
    * PostgreSQL
    * Rails

## Environment Variables
The application uses environment variables for credentials rather than committing secrets to the repository.

Create a .env file locally:
BILLETTO_API_KEY=your_api_key
BILLETTO_API_SECRET=your_api_secret
BILLETTO_BASE_URL=https://billetto.dk

CLERK_PUBLISHABLE_KEY=your_publishable_key
CLERK_SECRET_KEY=your_secret_key

The .env file should be included in .gitignore:

## Setup

Clone the repository and install dependencies:
    bundle install
    bin/rails db:prepare
    bin/rails db:migrate
    bin/rails server

Open: http://localhost:3000/events

## Import Events

Events are imported through a background job:
    Billetto API
        ↓
    Billetto::Adapter
        ↓
    EventMapper
        ↓
    EventsImporter
        ↓
    Event

## Voting

Authenticated users can upvote or downvote an event.
The database prevents:
    * Duplicate events using billetto_id
    * Multiple votes from the same user for an event
    * Invalid vote values

## Testing

Run: bundle exec rspec
Current test status:
    38 examples, 0 failures


Check Rails autoloading:
    bin/rails zeitwerk:check