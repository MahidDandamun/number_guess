#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read username

user_id=$($PSQL "SELECT user_id FROM users WHERE username = '$username'")

if [[ -z $user_id ]]; then
  $PSQL "INSERT INTO users(username) VALUES('$username')" > /dev/null
  user_id=$($PSQL "SELECT user_id FROM users WHERE username = '$username'")
  echo "Welcome, $username! It looks like this is your first time here."
else
  result=$($PSQL "SELECT COUNT(*), MIN(guess_count) FROM games WHERE user_id=$user_id")
  IFS='|' read games_played best_game <<< "$result"
  echo "Welcome back, $username! You have played $games_played games, and your best game took $best_game guesses."
fi

secret_number=$(( RANDOM % 1000 + 1 ))
number_of_guesses=0

echo "Guess the secret number between 1 and 1000:"
read guess

until [[ $guess == $secret_number ]]; do
  (( number_of_guesses++ ))
  if [[ ! $guess =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
  elif [[ $guess -lt $secret_number ]]; then
    echo "It's higher than that, guess again:"
  else
    echo "It's lower than that, guess again:"
  fi
  read guess
done

(( number_of_guesses++ ))
echo "You guessed it in $number_of_guesses tries. The secret number was $secret_number. Nice job!"
$PSQL "INSERT INTO games(user_id, guess_count) VALUES($user_id, $number_of_guesses)" > /dev/null