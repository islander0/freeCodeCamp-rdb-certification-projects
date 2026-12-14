#! /bin/bash
PSQL="psql -tA --username=freecodecamp --dbname=salon -c"

MAIN_MENU() {
  if [[ $1 ]]; then
    echo -e "\n$1"
  else
    echo -e "\n --- Salon Appointment Scheduler ---\n"
  fi

  echo "$($PSQL "SELECT * FROM services")" | sed -E 's/\|/) /'

  read SERVICE_ID_SELECTED
  # select service
  if [[ $SERVICE_ID_SELECTED > 3 || $SERVICE_ID_SELECTED < 1 ]]; then
    MAIN_MENU "Please input a valid service."
  else
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id='$SERVICE_ID_SELECTED'")
    # get customer's phone number
    echo -e "\nWhat is your phone number?"
    read CUSTOMER_PHONE
    if [[ -z $CUSTOMER_PHONE ]]; then
      MAIN_MENU "Please enter a valid phone number."
    else
      # check if there's a name associated with the phone number
      if [[ -z $($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'") ]]; then
        echo -e "\nPlease enter your name, new customer:"
        read CUSTOMER_NAME
        if [[ -z $CUSTOMER_NAME ]]; then
          MAIN_MENU "Please enter a valid name."
        fi
      else
        CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
        echo "You're already a customer, $CUSTOMER_NAME."
      fi
      # get service time
      echo -e "\nSelect appointment time:"
      read SERVICE_TIME
      if [[ -z $SERVICE_TIME ]]; then
        MAIN_MENU "\nPlease enter a valid time."
      else
        # customers
        $PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')"
        # appointments
        $PSQL "INSERT INTO appointments(service_id, time) VALUES($SERVICE_ID_SELECTED, '$SERVICE_TIME')"
        # goodbye message
        echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
      fi
    fi
  fi
} 

MAIN_MENU