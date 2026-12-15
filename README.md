# Lotto Fun

> Disclaimer:  I don't encourage or endorse gambling as a means to get rich.
> 
> Make sure to read the [LICENSE](./LICENSE) as you accept all responsibility related to the use of this application.

## About

Does history repeat itself?  Probably not in terms of the lottery.

...  but I was bored so I wrote a script to download the lottery history and perform some arbitrary calculations to assess the probability of a number being drawn again.

Maybe I'll buy a few tickets and track the success of the predictions.  Maybe I won't

### Regions

| Region       | Argument | Games            |
| ------------ | -------- | ---------------- |
| South Africa | `za`     | Lotto, Powerball |

The South African lottery website is only expected to work from a South African IP address, so you may need a VPN if you are elsewhere.

### South African Lotto

The South African lottery uses a format called 6/52, which means that six numbers are drawn from a pool of 52 numbers.  The odds of winning the jackpot are therefore 1 in 20,358,520.  These odds remain the same regardless of how many tickets you buy.  The overall odds of winning any prize in the South African Lotto are approximately 1 in 38.

### South African Powerball

The South African Powerball is a popular lottery game that operates on a similar format to the regular South African Lotto, but with a few key differences.  The game uses two separate drums to draw numbers, with the first drum containing 50 numbers and the second drum containing 16 numbers.

To play, you need to choose five numbers from the first drum, as well as one additional number from the second drum.  The goal is to match all six numbers to win the jackpot prize.

The odds of winning the South African Powerball jackpot are quite low, at 1 in 33,900,160.  However, the game also has several other prize tiers for players who match fewer numbers.  The overall odds of winning any prize in the Powerball game are approximately 1 in 15.

### Draw history

Only draws from June 2026 onwards are used.  That is when the current operator took over and changed the numbers in play (Lotto went from 58 numbers to 52 and the second Powerball drum from 20 to 16), so older draws aren't comparable.

### How the numbers are ranked

Each number is ranked by the probability of it being drawn at least once in the given number of draws, based on how often it has been drawn before.  Numbers that haven't been drawn yet rank last.  More draws raise every probability but never change the order, so the predictions are the same for any number of draws.

## Using the scripts

```shell
cp -i .env.example .env
docker compose build
docker compose run --rm app za
```

The first argument is the region.  The number of draws to predict for comes from `DRAWS` in `.env`, or can be given as a second argument:

```shell
docker compose run --rm app za 5
```

To run it without Docker (requires Ruby ~> 3.3):

```shell
ruby app/bin/predict.rb za 5
```

### Sample output

```
Lotto predictions for 10 draw(s)
======================================================
Most probable:   [8, 10, 19, 24, 46, 47]
Median probable: [2, 3, 4, 44, 48, 52]
Least probable:  [1, 27, 33, 37, 45, 49]
Mix probable:    [1, 2, 10, 24, 49, 52]

Powerball predictions for 10 draw(s)
======================================================
Most probable:   [4, 9, 21, 38, 40, "powerball: 4"]
Median probable: [12, 22, 26, 34, 46, "powerball: 12"]
Least probable:  [1, 11, 35, 41, 48, "powerball: 14"]
Mix probable:    [4, 9, 34, 41, 46, "powerball: 4"]
```

## Running the tests

The code is covered by a [Minitest](https://github.com/minitest/minitest) suite in `test/`.  Minitest and Rake ship with Ruby, so no gem installation is needed.  The tests use saved lottery results, so they don't need a network connection or a VPN.

To run the tests locally (requires Ruby ~> 3.3; a `.ruby-version` is provided for rbenv):

```shell
rake test
```

To run a single test file:

```shell
ruby -Itest test/test_stats.rb
```

To run the tests in Docker:

```shell
docker compose build && docker compose run --rm test
```

## Experiments

I try out the predictions and compare the outcome to a randomly selected "quickpick".

Take a look at the [experiments](docs/experiments.md) page for the results.
