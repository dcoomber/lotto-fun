# Lotto Fun

> Disclaimer:  I don't encourage or endorse gambling.
> 
> Make sure to read the [LICENSE](./LICENSE) as you accept all responsibility related to the use of this application.

## About

Does history repeat itself?  Probably not in terms of the lottery.

...  but I was bored so I wrote a script to download the lottery history and rank the numbers by how often they have been drawn.

Maybe I'll buy a few tickets and track the success of the predictions.  Maybe I won't

### Regions

| Region       | Argument | Games                                                     |
| ------------ | -------- | --------------------------------------------------------- |
| South Africa | `za`     | Lotto, Powerball                                          |
| UK           | `uk`     | Lotto, EuroMillions, Powerball, Set For Life, Thunderball |

The South African lottery website only works from a South African IP address, so you need a VPN to fetch new draws if you are elsewhere.  Without one, the saved draws are used.  The UK website has worked from both the UK and South Africa.

### South African Lotto

The South African lottery uses a format called 6/52, which means that six numbers are drawn from a pool of 52 numbers.  The odds of winning the jackpot are therefore 1 in 20,358,520.  These odds are per ticket and are the same whichever numbers you choose.  The overall odds of winning any prize in the South African Lotto are approximately 1 in 38.

### South African Powerball

The South African Powerball is a popular lottery game that operates on a similar format to the regular South African Lotto, but with a few key differences.  The game uses two separate drums to draw numbers, with the first drum containing 50 numbers and the second drum containing 16 numbers.

To play, you need to choose five numbers from the first drum, as well as one additional number from the second drum.  The goal is to match all six numbers to win the jackpot prize.

The odds of winning the South African Powerball jackpot are quite low, at 1 in 33,900,160.  However, the game also has several other prize tiers for players who match fewer numbers.  The overall odds of winning any prize in the Powerball game are approximately 1 in 15.

### UK Lotto

The UK Lotto uses a format called 6/59, which means that six numbers are drawn from a pool of 59 numbers.  Every draw has two rounds, each with its own six numbers, and every entry is in both.  The odds of winning the jackpot in a draw are 1 in 22,528,738, and the overall odds of winning any prize are approximately 1 in 5.

### EuroMillions

EuroMillions draws five main numbers from a pool of 50 and two "Lucky Stars" from a separate pool of 12.  The goal is to match all seven to win the jackpot.  The odds of winning the jackpot are 1 in 139,838,160, and the overall odds of winning any prize are approximately 1 in 13.

### UK Powerball

The UK joined the US Powerball in July 2026.  It draws five main numbers from a pool of 69 and one "Powerball" from a separate pool of 26.  The odds of winning the jackpot are 1 in 292,201,338, and the overall odds of winning any prize are approximately 1 in 13.

### Set For Life

Set For Life draws five main numbers from a pool of 47 and one "Life Ball" from a separate pool of 10.  The top prize is £10,000 every month for 30 years rather than a lump sum.  The odds of winning it are 1 in 15,339,390, and the overall odds of winning any prize are approximately 1 in 12.

### Thunderball

Thunderball draws five main numbers from a pool of 39 and one "Thunderball" from a separate pool of 14.  The top prize is fixed at £500,000.  The odds of winning it are 1 in 8,060,598, and the overall odds of winning any prize are approximately 1 in 13.

### Draw history

Every draw is saved in [data](./data), with one CSV file per game.  Each run fetches the latest draws, adds any new ones to the files and makes its predictions from everything saved.  If the latest draws can't be fetched, the saved draws are used on their own.

A warning means that a website couldn't be reached, or that there are draws missing from the files.  An error means that something needs fixing, e.g. a website has changed or doesn't match the saved draws, and no new draws are saved for that game until it is.

Commit the files after a run to keep the new draws.  The UK website only shows the previous 180 days, so run it more often than that to avoid gaps.

For the UK, the saved draws start in June 2026, or July 2026 for Powerball, which is when it launched.  Both rounds of each Lotto draw count.

For South Africa, only draws from June 2026 onwards are used.  That is when the current operator took over and changed the numbers in play (Lotto went from 58 numbers to 52 and the second Powerball drum from 20 to 16), so older draws aren't comparable.

### How the numbers are ranked

Numbers are ranked by how often they have been drawn.  Numbers that haven't been drawn yet rank last, and ties go to the lower number.

The "most", "median" and "least drawn" rows are the top, middle and bottom of that ranking.

### How the mixes are picked

The "older mix" and "newer mix" are random, but lean towards numbers that were common at different times:

- **Older mix** favours numbers that used to be common and have since cooled off.
- **Newer mix** favours numbers that are common now and weren't before.

They are picked like this:

1. The draws are split into even slices by age.  There are up to four, as long as a number is drawn at least twice per slice on average.
2. In each slice, a number scores by how far above average it was drawn.
3. For the older mix, each score is reduced by the number's best score in any newer slice, then multiplied by the age of the slice (1 for the newest, up to 4 for the oldest).  The newer mix does the same with time reversed.
4. A number's weight is 1 plus the total.  The numbers are then drawn like a raffle, where each one has as many tickets as its weight.

Special balls (e.g. the Powerball) are picked separately in the same way, with their own slices.  If there are only enough draws for one slice, both mixes favour the numbers drawn most overall.

The mixes stay the same until there is a new draw.

None of this improves the odds.  Every draw is independent, so any row is as likely to win as a quickpick.

## Using the scripts

```shell
docker compose build
docker compose run --rm app za
docker compose run --rm app uk
```

The argument is the region.  An optional date also walks through the draws from that date, as explained [below](#walking-through-past-draws):

```shell
docker compose run --rm app uk 2026-11-01
```

To run it without Docker (requires Ruby ~> 3.4):

```shell
ruby app/bin/predict.rb za
```

### Sample output

South Africa (`za`):

```
Lotto picks
======================================================
Most drawn:   [7, 8, 10, 24, 46, 47]
Median drawn: [2, 3, 4, 44, 48, 52]
Least drawn:  [1, 27, 33, 37, 45, 49]
Older mix:    [3, 10, 30, 33, 43, 51]
Newer mix:    [22, 31, 33, 39, 42, 46]

Powerball picks
======================================================
Most drawn:   [4, 9, 21, 38, 40, "powerball: 4"]
Median drawn: [14, 16, 22, 34, 46, "powerball: 12"]
Least drawn:  [1, 11, 35, 41, 48, "powerball: 14"]
Older mix:    [4, 10, 38, 40, 45, "powerball: 13"]
Newer mix:    [17, 27, 29, 40, 46, "powerball: 10"]
```

UK (`uk`):

```
Lotto picks
======================================================
Most drawn:   [22, 32, 38, 42, 45, 54]
Median drawn: [3, 8, 14, 15, 55, 57]
Least drawn:  [1, 7, 16, 19, 50, 58]
Older mix:    [13, 22, 23, 24, 42, 56]
Newer mix:    [11, 26, 34, 38, 43, 49]

EuroMillions picks
======================================================
Most drawn:   [8, 10, 37, 39, 48, "lucky stars: 2, 10"]
Median drawn: [2, 5, 11, 38, 50, "lucky stars: 1, 4"]
Least drawn:  [4, 6, 20, 40, 43, "lucky stars: 3, 7"]
Older mix:    [15, 28, 33, 39, 48, "lucky stars: 6, 12"]
Newer mix:    [8, 15, 37, 44, 47, "lucky stars: 1, 6"]

Powerball picks
======================================================
Most drawn:   [1, 3, 4, 15, 58, "powerball: 23"]
Median drawn: [60, 64, 67, 68, 69, "powerball: 1"]
Least drawn:  [52, 53, 62, 63, 66, "powerball: 26"]
Older mix:    [29, 37, 57, 58, 64, "powerball: 11"]
Newer mix:    [1, 5, 30, 32, 51, "powerball: 9"]

Set For Life picks
======================================================
Most drawn:   [1, 4, 10, 15, 19, "life ball: 10"]
Median drawn: [9, 14, 16, 40, 46, "life ball: 3"]
Least drawn:  [8, 25, 27, 31, 44, "life ball: 2"]
Older mix:    [7, 15, 17, 35, 40, "life ball: 10"]
Newer mix:    [2, 6, 10, 13, 18, "life ball: 2"]

Thunderball picks
======================================================
Most drawn:   [15, 16, 23, 25, 34, "thunderball: 3"]
Median drawn: [2, 5, 7, 12, 27, "thunderball: 14"]
Least drawn:  [13, 14, 17, 22, 39, "thunderball: 5"]
Older mix:    [3, 8, 15, 18, 39, "thunderball: 4"]
Newer mix:    [3, 4, 15, 25, 26, "thunderball: 3"]
```

### Walking through past draws

Given a date, the run also checks what the picks would have won in every saved draw from that date (on or after it).  Before each draw, the picks are made from the earlier draws only, just as a run before that draw would have made them.  Each round of a UK Lotto draw is checked on its own.

Only significant wins are listed: all of the balls picked, or all but one, counting the main and special balls together.  For example, 5 of 6 in Lotto (with the bonus shown if it was among the picks), 5 + 1 or 4 + 2 Lucky Stars in EuroMillions, and 5, or 4 + the Powerball, in Powerball.  After the wins, a summary says how many draws were checked.

Draws with fewer than 10 earlier draws are skipped, as picks from so little history mean very little, and the summary says how many.  The usual picks for the next draw follow the walk-through.

```
Thunderball from 2026-12-22
======================================================
Draw 4030 (2026-12-22) Most drawn:   [15, 16, 23, 25, 34, "thunderball: 3"] matched 5 + thunderball: 3
Checked 1 draw: 1 significant win
```

Winning in the past doesn't make a row more likely to win in future.

## Running the tests

The code is covered by a [Minitest](https://github.com/minitest/minitest) suite in `test/`.  Minitest and Rake ship with Ruby, so no gem installation is needed.  The tests use sample lottery results, so they don't need a network connection or a VPN.

To run the tests in Docker:

```shell
docker compose run --rm test
```

To run a single test file:

```shell
docker compose run --rm test ruby -Itest test/test_cli.rb
```

Local changes are picked up without rebuilding.  Add `--build` after `run` if the Dockerfile has changed.

To run them without Docker (requires Ruby ~> 3.4; a `.ruby-version` is provided for rbenv):

```shell
rake test
ruby -Itest test/test_cli.rb
```

## Experiments

I try out the predictions and compare the outcome to a randomly selected "quickpick".

Take a look at the [experiments](docs/experiments.md) page for the results.
