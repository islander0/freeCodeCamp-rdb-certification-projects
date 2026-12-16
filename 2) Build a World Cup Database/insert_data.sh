#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
while IFS="," read -r year round winner opponent winner_goals opponent_goals; do
  $PSQL "INSERT INTO teams(name)
        SELECT winner_opponent.name FROM (VALUES ('$winner'), ('$opponent')) AS winner_opponent(name)
        WHERE NOT EXISTS (SELECT 1 FROM teams WHERE teams.name = winner_opponent.name)"
  $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals)
        VALUES($year, '$round', (SELECT team_id FROM teams WHERE name = '$winner'), (SELECT team_id FROM teams WHERE name = '$opponent'), $winner_goals, $opponent_goals)"
done < <(tail -n +2 games.csv)