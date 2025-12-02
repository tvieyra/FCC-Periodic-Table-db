# Periodic table script
#!/bin/bash
# Connect to the database
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# No argument provided
if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit
fi

# Determine argument type (atomic number, symbol, or name)
if [[ $1 =~ ^[0-9]+$ ]]; then
  ELEMENT_QUERY=$($PSQL "SELECT atomic_number, symbol, name, type, atomic_mass, melting_point_celsius, boiling_point_celsius 
    FROM elements 
    JOIN properties USING(atomic_number) 
    JOIN types USING(type_id) 
    WHERE atomic_number = $1;")
else
  ELEMENT_QUERY=$($PSQL "SELECT atomic_number, symbol, name, type, atomic_mass, melting_point_celsius, boiling_point_celsius 
    FROM elements 
    JOIN properties USING(atomic_number) 
    JOIN types USING(type_id) 
    WHERE symbol = INITCAP('$1') OR name = INITCAP('$1');")
fi

# Check if element was found
if [[ -z $ELEMENT_QUERY ]]; then
  echo "I could not find that element in the database."
  exit
fi

# Parse result
IFS='|' read -r ATOMIC_NUMBER SYMBOL NAME TYPE MASS MELT BOIL <<< "$ELEMENT_QUERY"

# Output formatted result
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
