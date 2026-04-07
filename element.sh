#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Dacă nu primește argument
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  # Verificăm dacă argumentul este un număr (atomic_number) sau un șir (symbol/name)
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    WHERE_CLAUSE="atomic_number = $1"
  else
    WHERE_CLAUSE="symbol = '$1' OR name = '$1'"
  fi

  # Extragem datele din baza de date folosind JOIN între cele 3 tabele
  ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE $WHERE_CLAUSE")

  # Dacă nu găsește elementul
  if [[ -z $ELEMENT_DATA ]]
  then
    echo "I could not find that element in the database."
  else
    # Parsăm rezultatul (formatat cu | de la psql)
    echo "$ELEMENT_DATA" | while IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING
    do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    done
  fi
fi