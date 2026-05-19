#!/bin/bash

# Connect to the database using a variable for clean queries
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# 1. Check if an argument was provided
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  # 2. Check if the input is a number or text
  if [[ $1 =~ ^[0-8]+$ ]]
  then
    # If it's a number, look up by atomic_number
    CONDITION="WHERE e.atomic_number = $1"
  else
    # If it's text, look up by symbol OR name
    CONDITION="WHERE e.symbol = '$1' OR e.name = '$1'"
  fi

  # 3. Get the element data from the database using JOINs
  ELEMENT_DATA=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius FROM elements e JOIN properties p ON e.atomic_number = p.atomic_number JOIN types t ON p.type_id = t.type_id $CONDITION;")

  # 4. If the element doesn't exist in our database
  if [[ -z $ELEMENT_DATA ]]
  then
    echo "I could not find that element in the database."
  else
    # 5. Parse the data and print the formatted string
    echo "$ELEMENT_DATA" | while IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING
    do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    done
  fi
fi