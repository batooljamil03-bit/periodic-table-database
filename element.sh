#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z "$1" ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

if [[ "$1" =~ ^[0-9]+$ ]]; then
  CONDITION="e.atomic_number = $1"
else
  ELEMENT=$(printf '%s' "$1" | sed "s/'/''/g")
  CONDITION="e.symbol = '$ELEMENT' OR e.name = '$ELEMENT'"
fi

RESULT=$($PSQL "
SELECT
  e.atomic_number,
  e.name,
  e.symbol,
  p.atomic_mass,
  p.melting_point_celsius,
  p.boiling_point_celsius,
  t.type
FROM elements e
JOIN properties p ON e.atomic_number = p.atomic_number
JOIN types t ON p.type_id = t.type_id
WHERE $CONDITION;
")

if [[ -z "$RESULT" ]]; then
  echo "I could not find that element in the database."
else
  IFS="|" read -r NUMBER NAME SYMBOL MASS MELTING BOILING TYPE <<< "$RESULT"
  MASS=$(echo "$MASS" | sed 's/0*$//;s/\.$//')

  echo "The element with atomic number $NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
fi

# End of element lookup script
