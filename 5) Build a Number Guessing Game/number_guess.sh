#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"

ENTER_USER() {
  if [[ $1 ]]; then
    echo $1
  fi

  read USERNAME
  if [[ ${#USERNAME} -gt 22 ]]; then
    ENTER_USER "Select a username less than 23 characters:"
  fi

  if [[ -z $($PSQL "SELECT username FROM users WHERE username = '$USERNAME'") ]]; then
    echo "Welcome, $USERNAME! It looks like this is your first time here."
    $PSQL "INSERT INTO users(username) VALUES('$USERNAME')" > /dev/null
    GAMES_PLAYED=0
    BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
  else
    GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USERNAME'")
    BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi
}
ENTER_USER

SECRET_NUMBER=$(( 1 + RANDOM % 1000 ))
NUMBER_OF_GUESSES=0
echo "Guess the secret number between 1 and 1000:"

MAIN_MENU() {
  if [[ $1 ]]; then
    echo $1
  fi
  
  read GUESS

  if [[ $GUESS =~ ^[0-9]+$ ]]; then
    NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES+1))
    if [[ $GUESS -lt $SECRET_NUMBER ]]; then
      MAIN_MENU "It's higher than that, guess again:"
    elif [[ $GUESS -gt $SECRET_NUMBER ]]; then
      MAIN_MENU "It's lower than that, guess again:"
    else
      echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

      GAMES_PLAYED=$((GAMES_PLAYED+1))
      $PSQL "UPDATE users SET games_played = $GAMES_PLAYED WHERE username='$USERNAME'" > /dev/null

      if [[ -z $BEST_GAME ]]; then
        $PSQL "UPDATE users SET best_game = $NUMBER_OF_GUESSES WHERE username='$USERNAME'" > /dev/null
      elif [[ $NUMBER_OF_GUESSES -lt $BEST_GAME ]]; then
        $PSQL "UPDATE users SET best_game = $NUMBER_OF_GUESSES WHERE username='$USERNAME'" > /dev/null
      fi
    fi
  else
    MAIN_MENU "That is not an integer, guess again:"
  fi
}
MAIN_MENU