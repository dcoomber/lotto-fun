# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A small Ruby app that downloads South African Lotto and Powerball draw history from the National Lottery website and generates number "predictions" (most/median/least/mix probable) using binomial probability over historical draw frequency. No external gems — standard library only (`net/http`, `json`, `date`).

## Running

The app runs via Docker Compose. `DRAWS` (number of future draws to predict for) comes from `.env`:

```shell
cp -i .env.example .env
docker compose build && docker compose run app
```

Scripts can also be run directly with Ruby (~> 3.3), taking the draw count as an argument (defaults to 1):

```shell
ruby app/bin/lotto.rb 10
ruby app/bin/powerball.rb 10
```

## Testing

Minitest (standard library) tests live in `test/`, covering the pure-logic modules (`LotteryAnalyzer`, `Stats`); the `bin/` scripts and HTTP client are untested glue. A `.ruby-version` pins 3.3.5 for rbenv.

```shell
rake test                             # whole suite
ruby -Itest test/test_stats.rb        # single file
docker compose run --rm test          # in Docker
```

GitHub Actions runs the suite on pull requests (`.github/workflows/test.yml`). There is no linter configured.

## Architecture

- `app/bin/lotto.rb` and `app/bin/powerball.rb` — entry points. Each defines its game's constants (ball count, API URL, game name), fetches history, and prints predictions. Lotto is 6 balls from 52; Powerball is 5 balls from 50 plus a separate powerball from 20, which `powerball.rb` analyzes separately with its own frequency/probability pass.
- `app/lib/rest.rb` — `history_request(url, game_name)` POSTs a multipart form to the nationallottery.co.za historical-data endpoint (last 12 months, limit 51 draws) and returns `[response_code, parsed_json]`. Draw rows are hashes with `ball1`..`ballN` keys (plus `powerball` for Powerball).
- `app/lib/lottery_analyzer.rb` — `LotteryAnalyzer.analyze_draws` tallies ball frequency across draws and returns a hash of ball → binomial probability, sorted descending; `generate_predictions` slices that sorted key list into `:most`, `:median`, `:least`, and `:mix` picks.
- `app/lib/stats.rb` — `Stats.binomial_probability(hit_rate, number_of_draws, probability)`.

The Dockerfile copies the whole repo into the image (minus `.dockerignore` entries), and the compose file bind-mounts the repo root over `/app` at runtime, so local edits are picked up without rebuilding. Compose defines two services: `app` (runs both prediction scripts) and `test` (runs `rake test`).

## Experiments

`docs/experiments.md` and `docs/experiments/` track real-world comparisons of predictions vs. quickpicks, one markdown file per month.
