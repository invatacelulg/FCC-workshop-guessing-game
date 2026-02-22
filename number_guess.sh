#!/bin/bash

echo "Enter your username:" 
read username

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

secret_number=$((RANDOM % 1000 + 1))

query_username=$($PSQL "select username from users where username='$username'")

if [[ -n "$query_username" ]]
then
  query_played=$($PSQL "select games_played from users where username='$username'")
  if [[ $query_played -gt 0 ]]
  then
    best_game=$($PSQL "select best_game from users where username='$username'")
    echo -e "\nWelcome back, $username! You have played $query_played games, and your best game took $best_game guesses."
  else
    echo -e "\nWelcome, $username! It looks like this is your first time here."
  fi
else
  insert_user=$($PSQL "INSERT INTO users(username) VALUES('$username')")
  echo -e "\nWelcome, $username! It looks like this is your first time here."
fi

echo -e "\nGuess the secret number between 1 and 1000:"
read guess
current_number_of_guesses=0

while [[ $guess != $secret_number ]]
do
  if [[ ! $guess =~ ^[0-9]+$ ]]
  then
    echo -e "\nThat is not an integer, guess again:"
  elif [[ $guess -lt $secret_number ]]
  then
    echo "It's higher than that, guess again:"
  elif [[ $guess -gt $secret_number ]]
  then
    echo "It's lower than that, guess again:"
  fi
  (( current_number_of_guesses++ ))
  read guess
done

# This is now outside the loop
(( current_number_of_guesses++ ))
echo "You guessed it in $current_number_of_guesses tries. The secret number was $secret_number. Nice job!"

update_games=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username='$username'")
echo $update_games
update_latest_number_guesses=$($PSQL "UPDATE users SET number_guesses=$current_number_of_guesses WHERE username='$username'")
check_best_game=$($PSQL "SELECT best_game FROM users WHERE username='$username'")

if [[ -z $check_best_game || $current_number_of_guesses -lt $check_best_game ]]
then
  update_best_game=$($PSQL "UPDATE users SET best_game = $current_number_of_guesses WHERE username='$username'")
fi