# AGENTS.md

This file provides guidance to coding agents when working with code in this repository. `CLAUDE.md` only imports this file, so make changes here.

## What this is

A small Ruby app that downloads lottery draw history and generates number "predictions" (most/median/least/mix probable) using binomial probability over historical draw frequency. It is organised by region. Only South Africa (`za`: Lotto and Powerball) is implemented; the UK is planned. Keep it lean: no external gems, standard library only.

## Running

The region is a required argument. The number of future draws to predict for is an optional second argument, defaulting to `DRAWS` from `.env`, then 1:

```shell
cp -i .env.example .env
docker compose build
docker compose run --rm app za
docker compose run --rm app za 5
```

Or directly with Ruby (~> 3.3), which does not read `.env`:

```shell
ruby app/bin/predict.rb za 10
```

The South African lottery site is only expected to work from a South African IP address, so live runs may need a VPN. The tests never use the network.

## Testing

Minitest (standard library) tests live in `test/`, covering everything except the HTTP request itself. Region parsers are tested against saved API responses in `test/fixtures/<region>/`. A `.ruby-version` pins 3.3.5 for rbenv.

```shell
rake test                             # whole suite
ruby -Itest test/test_stats.rb        # single file
docker compose run --rm test          # in Docker
```

GitHub Actions runs the suite on pull requests (`.github/workflows/test.yml`). There is no linter configured.

## Architecture

- `app/bin/predict.rb` - entry point, a thin wrapper around `CLI.run`.
- `app/lib/cli.rb` - parses arguments, looks the region up in `CLI::REGIONS` and reports each of its games. A game that fails raises `HistoryError`, which is printed without stopping the other games (exit status 1). Bad arguments exit with 2.
- `app/lib/regions/za.rb` - the South African games and how to fetch them. `fetch_history(game)` POSTs JSON to the undocumented endpoint behind the site's Results page; `parse_history` turns the response into rows with `ball1`..`ballN` keys (plus `powerball` for Powerball).
- `app/lib/predictor.rb` - formats the predictions for one game. A separately drawn ball (`:special`) gets its own frequency/probability pass.
- `app/lib/lottery_analyzer.rb` - `LotteryAnalyzer.analyze_draws` tallies ball frequency across draws and returns a hash of every ball in the pool → probability of being drawn at least once (one minus the binomial probability of zero hits), most frequent first, ties by ball number. The order, and so the picks, are the same for any number of draws; `generate_predictions` slices that sorted key list into `:most`, `:median`, `:least`, and `:mix` picks.
- `app/lib/stats.rb` - `Stats.binomial_probability(hit_rate, number_of_draws, probability)`.

To add a region, create a module in `app/lib/regions/` with a `GAMES` list and a `fetch_history(game)` that returns the same row format, then register it in `CLI::REGIONS`.

`Regions::ZA::HISTORY_START` is 1 June 2026 because the ball pools changed when the current operator took over (Lotto 1-58 to 1-52, powerball 1-20 to 1-16). Never mix draws from before that date. `parse_history` rejects numbers outside a game's pool, so another rule change fails loudly instead of skewing the predictions.

The Dockerfile copies the whole repo into the image (minus `.dockerignore` entries), and the compose file bind-mounts the repo root over `/app` at runtime, so local edits are picked up without rebuilding. Compose defines two services: `app` (runs `predict.rb` with the arguments given) and `test` (runs `rake test`).

## Experiments

`docs/experiments.md` and `docs/experiments/` track real-world comparisons of predictions vs. quickpicks, one markdown file per month.
