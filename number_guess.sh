#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

secret_number=echo $((RANDOM % 1000 + 1))

echo -e "\nEnter your username:"
read username

query_username=$($PSQL "select user_id from users where username='$username'")

if [[ -n "$query_username" ]]
then
query_played = $($PSQL "select count(games_played) from users where username='$username'")

if [[ $query_played -gr 0 ]]
then
  best_game=($PSQL "select best_game from users where username='$username'")
  echo -e "\nWelcome back, $username! You have played $query_played games, and your best game took $best_game guesses."
else
  echo -e "\nWelcome, $username! It looks like this is your first time here."
  echo
fi

fi