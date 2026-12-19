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

Every draw is saved in [data](./data), with one CSV file per game.  Each run fetches the latest draws, adds any new ones to the files and makes its predictions from everything saved.  If a lottery website can't be reached, the saved draws are used on their own.

Commit the files after a run to keep the new draws.  The UK website only shows the previous 180 days, so run it more often than that to avoid gaps.

For the UK, the saved draws start in June 2026, or July 2026 for Powerball, which is when it launched.  Both rounds of each Lotto draw count.

For South Africa, only draws from June 2026 onwards are used.  That is when the current operator took over and changed the numbers in play (Lotto went from 58 numbers to 52 and the second Powerball drum from 20 to 16), so older draws aren't comparable.

### How the numbers are ranked

Numbers are ranked by how often they have been drawn.  Numbers that haven't been drawn yet rank last, and ties go to the lower number.

The mix takes two numbers each from the most, median and least drawn.  Games with five main numbers only have room for one of the least drawn, so a single special ball (e.g. the Powerball) is the least drawn one to even it out.  The two Lucky Stars are the most and the least drawn.

## Using the scripts

```shell
docker compose build
docker compose run --rm app za
docker compose run --rm app uk
```

The argument is the region.

To run it without Docker (requires Ruby ~> 3.4):

```shell
ruby app/bin/predict.rb za
```

### Sample output

South Africa (`za`):

```
Lotto predictions
======================================================
Most drawn:   [7, 8, 10, 24, 46, 47]
Median drawn: [2, 3, 4, 44, 48, 52]
Least drawn:  [1, 27, 33, 37, 45, 49]
Mix:          [1, 2, 10, 24, 27, 52]

Powerball predictions
======================================================
Most drawn:   [4, 9, 21, 38, 40, "powerball: 4"]
Median drawn: [14, 16, 22, 34, 46, "powerball: 12"]
Least drawn:  [1, 11, 35, 41, 48, "powerball: 14"]
Mix:          [4, 9, 11, 22, 34, "powerball: 14"]
```

UK (`uk`):

```
Lotto predictions
======================================================
Most drawn:   [22, 32, 38, 42, 45, 54]
Median drawn: [3, 8, 14, 15, 55, 57]
Least drawn:  [1, 7, 16, 19, 50, 58]
Mix:          [3, 8, 16, 32, 50, 54]

EuroMillions predictions
======================================================
Most drawn:   [8, 10, 37, 39, 48, "lucky stars: 2, 10"]
Median drawn: [2, 5, 11, 38, 50, "lucky stars: 1, 4"]
Least drawn:  [4, 6, 20, 40, 43, "lucky stars: 3, 7"]
Mix:          [2, 4, 5, 10, 39, "lucky stars: 2, 7"]

Powerball predictions
======================================================
Most drawn:   [1, 3, 4, 15, 58, "powerball: 23"]
Median drawn: [60, 64, 67, 68, 69, "powerball: 1"]
Least drawn:  [52, 53, 62, 63, 66, "powerball: 26"]
Mix:          [1, 3, 63, 67, 68, "powerball: 26"]

Set For Life predictions
======================================================
Most drawn:   [1, 4, 10, 15, 19, "life ball: 10"]
Median drawn: [9, 14, 16, 40, 46, "life ball: 3"]
Least drawn:  [8, 25, 27, 31, 44, "life ball: 2"]
Mix:          [4, 8, 9, 14, 15, "life ball: 2"]

Thunderball predictions
======================================================
Most drawn:   [15, 16, 23, 25, 34, "thunderball: 3"]
Median drawn: [2, 5, 7, 12, 27, "thunderball: 14"]
Least drawn:  [13, 14, 17, 22, 39, "thunderball: 5"]
Mix:          [5, 7, 13, 25, 34, "thunderball: 5"]
```

## Running the tests

The code is covered by a [Minitest](https://github.com/minitest/minitest) suite in `test/`.  Minitest and Rake ship with Ruby, so no gem installation is needed.  The tests use sample lottery results, so they don't need a network connection or a VPN.

To run the tests locally (requires Ruby ~> 3.4; a `.ruby-version` is provided for rbenv):

```shell
rake test
```

To run a single test file:

```shell
ruby -Itest test/test_cli.rb
```

To run the tests in Docker:

```shell
docker compose build && docker compose run --rm test
```

## Experiments

I try out the predictions and compare the outcome to a randomly selected "quickpick".

Take a look at the [experiments](docs/experiments.md) page for the results.
