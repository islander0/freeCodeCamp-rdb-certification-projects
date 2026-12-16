#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
else
  if [[ $1 =~ ^[0-9]+$ ]]; then
    CONDITION="properties.atomic_number = $1"
  elif [[ ${#1} > 2 ]]; then
    CONDITION="name = '$1'"
  elif [[ ${#1} -le 2 ]]; then
    CONDITION="symbol = '$1'"
  else
    echo "I could not find that element in the database."
    exit 0
  fi

  ATOMIC_NUMBER=$($PSQL "SELECT elements.atomic_number FROM elements JOIN properties ON properties.atomic_number = elements.atomic_number WHERE $CONDITION")

  if [[ -z $ATOMIC_NUMBER ]]; then
    echo "I could not find that element in the database."
    exit 0
  fi

  ELEMENT_NAME=$($PSQL "SELECT name FROM elements JOIN properties ON properties.atomic_number = elements.atomic_number WHERE $CONDITION")
  ELEMENT_SYMBOL=$($PSQL "SELECT symbol FROM elements JOIN properties ON properties.atomic_number = elements.atomic_number WHERE $CONDITION")
  ELEMENT_TYPE=$($PSQL "SELECT type FROM types JOIN properties ON properties.type_id = types.type_id JOIN elements USING(atomic_number) WHERE $CONDITION")
  ATOMIC_MASS=$($PSQL "SELECT atomic_mass FROM types JOIN properties ON properties.type_id = types.type_id JOIN elements USING(atomic_number) WHERE $CONDITION")
  MELTING_POINT=$($PSQL "SELECT melting_point_celsius FROM elements JOIN properties ON properties.atomic_number = elements.atomic_number WHERE $CONDITION")
  BOILING_POINT=$($PSQL "SELECT boiling_point_celsius FROM elements JOIN properties ON properties.atomic_number = elements.atomic_number WHERE $CONDITION")

  echo "The element with atomic number $ATOMIC_NUMBER is $ELEMENT_NAME ($ELEMENT_SYMBOL). It's a $ELEMENT_TYPE, with a mass of $ATOMIC_MASS amu. $ELEMENT_NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
fi