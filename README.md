# Lotto Fun

> Disclaimer:  I don't encourage or endorse gambling.
> 
> Make sure to read the [LICENSE](./LICENSE) as you accept all responsibility related to the use of this application.

## About

Does history repeat itself?  Probably not in terms of the lottery.

...  but I was bored so I wrote a script to download the lottery history and rank the numbers by how often they have been drawn.

Maybe I'll buy a few tickets and track the success of the predictions.  Maybe I won't

### Regions

| Region       | Argument | Games               |
| ------------ | -------- | ------------------- |
| South Africa | `za`     | Lotto, Powerball    |
| UK           | `uk`     | Lotto, EuroMillions |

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

### Draw history

Every draw is saved in [data](./data), with one CSV file per game.  Each run fetches the latest draws, adds any new ones to the files and makes its predictions from everything saved.  If a lottery website can't be reached, the saved draws are used on their own.

Commit the files after a run to keep the new draws.  The UK website only shows the previous 180 days, so run it more often than that to avoid gaps.

For the UK, the saved draws start in June 2026.  Both rounds of each Lotto draw count.

For South Africa, only draws from June 2026 onwards are used.  That is when the current operator took over and changed the numbers in play (Lotto went from 58 numbers to 52 and the second Powerball drum from 20 to 16), so older draws aren't comparable.

### How the numbers are ranked

Numbers are ranked by how often they have been drawn.  Numbers that haven't been drawn yet rank last, and ties go to the lower number.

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
Most probable:   [8, 10, 19, 24, 46, 47]
Median probable: [2, 3, 4, 44, 48, 52]
Least probable:  [1, 27, 33, 37, 45, 49]
Mix probable:    [1, 2, 10, 24, 49, 52]

Powerball predictions
======================================================
Most probable:   [4, 9, 21, 38, 40, "powerball: 4"]
Median probable: [12, 22, 26, 34, 46, "powerball: 12"]
Least probable:  [1, 11, 35, 41, 48, "powerball: 14"]
Mix probable:    [4, 9, 11, 34, 46, "powerball: 4"]
```

UK (`uk`):

```
Lotto predictions
======================================================
Most probable:   [22, 32, 38, 42, 45, 54]
Median probable: [3, 8, 14, 21, 55, 57]
Least probable:  [1, 10, 16, 19, 36, 50]
Mix probable:    [3, 8, 16, 32, 50, 54]

EuroMillions predictions
======================================================
Most probable:   [8, 10, 37, 39, 48, "lucky stars: 2, 10"]
Median probable: [2, 5, 11, 23, 33, "lucky stars: 4, 6"]
Least probable:  [4, 6, 20, 40, 43, "lucky stars: 3, 7"]
Mix probable:    [4, 11, 23, 39, 48, "lucky stars: 2, 10"]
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
