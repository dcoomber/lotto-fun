# AGENTS.md

This file provides guidance to coding agents when working with code in this repository. `CLAUDE.md` only imports this file, so make changes here.

## What this is

A small Ruby app that downloads lottery draw history and generates number "predictions" (most drawn, median drawn, least drawn, and two weighted random mixes) by how often and when each ball has been drawn. It is organised by region. The regions are South Africa (`za`: Lotto and Powerball) and the UK (`uk`: Lotto, EuroMillions, Powerball, Set For Life and Thunderball). Keep it lean: no external gems, standard library only.

## Running

The region is a required argument. An optional ISO 8601 date (`2026-11-01`) also walks through what the picks would have won in each draw from that date:

```shell
docker compose build
docker compose run --rm app za
docker compose run --rm app uk
```

Or directly with Ruby (~> 3.4):

```shell
ruby app/bin/predict.rb za
docker compose run --rm app uk 2026-11-01   # with a walk-through
```

Each run adds new draws to `data/<region>/<game>.csv`, which is committed to git. Don't edit those files by hand.

The South African lottery site returns HTTP 403 outside South Africa, so fetching new draws needs a VPN; otherwise the saved draws are used. The UK site has worked from both countries. The tests never use the network.

## Testing

Minitest (standard library) tests live in `test/`, covering everything except requests to the real sites (`HTTP.fetch` is tested against a local server). Region parsers are tested against saved draw data in `test/fixtures/<region>/`, trimmed to a few draws. Run them in Docker:

```shell
docker compose run --rm test                                 # whole suite
docker compose run --rm test ruby -Itest test/test_cli.rb    # single file
```

`rake test` and `ruby -Itest test/test_cli.rb` also work without Docker, if Ruby 3.4.13 (pinned for rbenv in `.ruby-version`) is installed.

GitHub Actions runs the suite in Docker on pull requests (`.github/workflows/test.yml`). There is no linter configured.

## Architecture

- `app/bin/predict.rb` - entry point, a thin wrapper around `CLI.run`.
- `app/lib/cli.rb` - parses arguments (a region and optional date), looks the region up in `CLI::REGIONS` and reports each of its games. Each game's latest draws are fetched and saved, then the predictions are made from every saved draw. If fetching or saving fails, it falls back to the saved draws: with a warning for an `UnreachableError`, or an error and exit status 1 for any other `HistoryError`. Without usable saved draws the game is skipped, also with exit status 1. One game failing never stops the others. Gaps in the draw numbers give a warning. Bad arguments exit with 2.
- `app/lib/regions/` - one module per region with its `GAMES` and `fetch_history(game)`, which returns an array of `Draw`s. `parse_history` does the parsing, separately from the request so that it can be tested.
  - `za.rb` POSTs JSON to the undocumented endpoint behind the site's Results page.
  - `uk.rb` GETs the draw history page and reads the JSON embedded in its script tags (Next.js page data), not the HTML. Each Lotto draw has two rounds, which become two `Draw`s.
- `app/lib/http.rb` - `HTTP.fetch` sends a request and turns failures that may be temporary (no connection, 403, 408, 429, 5xx) into an `UnreachableError`. Any other response, including a redirect, is a `HistoryError`, as the site has probably changed.
- `app/lib/draw_store.rb` - `DrawStore` reads and adds to a game's CSV file, oldest draw first. It never changes a saved draw: if the site disagrees with the file (other than in the order of the balls), it raises a `HistoryError`.
- `app/lib/draw.rb` - the number, date, round and balls (`main` and `special`) of one draw. `Draw.build` rejects numbers that don't fit the game or are repeated, so a rule change fails loudly instead of skewing the predictions.
- `app/lib/predictor.rb` - `Predictor.picks` makes the picks for one game, and `report` formats them. Separately drawn balls (`:special`) are ranked on their own, and left out if players don't pick them (`predict_special: false`, e.g. the bonus ball).
- `app/lib/lottery_analyzer.rb` - `LotteryAnalyzer.rank_balls` returns every ball in the pool, most frequently drawn first, ties by ball number; `generate_predictions` slices that list into `:most`, `:median` and `:least` picks.
- `app/lib/walkthrough.rb` - `Walkthrough.check` re-picks before each draw from a date using `Predictor.picks` on the earlier draws only (lower draw numbers, so not the other round of the same draw), and collects the significant wins: all picked balls (main and special together) or all but one. Draws with fewer than `MIN_HISTORY` earlier draws are skipped. `Walkthrough.report` formats them, printed before the usual picks.
- `app/lib/weighted_mix.rb` - `WeightedMix.pick` makes the "older mix" and "newer mix": a raffle weighted by when each ball was common (the README explains the rules). It is seeded from the draws, so the picks only change when there is a new draw. Changing the seed or the order of the raffle changes every pick.

To add a region, create a module in `app/lib/regions/` with a `GAMES` list and a `fetch_history(game)`, then register it in `CLI::REGIONS`.

`Regions::ZA::HISTORY_START` is 1 June 2026 because the ball pools changed when the current operator took over (Lotto 1-58 to 1-52, powerball 1-20 to 1-16). Never mix draws from before that date.

The Dockerfile copies the whole repo into the image (minus `.dockerignore` entries), and the compose file bind-mounts the repo root over `/app` at runtime, so local edits are picked up without rebuilding. Compose defines two services: `app` (runs `predict.rb` with the arguments given) and `test` (runs `rake test`).

## Experiments

`docs/experiments.md` and `docs/experiments/` track real-world comparisons of predictions vs. quickpicks, one markdown file per month.
