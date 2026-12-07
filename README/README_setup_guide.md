## Ownership Transfer – Database Setup Guide  
  
To run the database and server succesfuly ensure you did the following steps:

1. Clone GitHub repository https://github.com/Tesoley/Ownership-Transfer  
or download zip file with the project.  
 
Open Terminal in the extracted project folder containing run.sh and docker-compose.yml.

2. Ensure your desktop Docker is running  
  
3. Launch the PostgreSQL container (regdb): ```docker compose up -d --wait```  
  
4. To verify that the container is running: ```docker compose ps```  
  
5. Make the script executable:  
```chmod +x run.sh```
  
6. run modules to load the data and tables:  
```./run.sh module1```  
 ```./run.sh module2```  
```./run.sh module3```  
  
  
### In case you cannot see the tables:
  
<img src="image.png" alt="Description" width="500">  
  
Enter Servers  -> Register -> Server -> Connection
  
Fulfill connections with passwords from docker-compose.yml

## Паралельні сценарії

Після module3 файл sql/17_concurrency.sql виконується
по кроках у двох окремих сесіях. Кожна відкривається командою:

./run.sh psql

Після завершення тесту виконати:

./run.sh history

Окремий сценарій успадкування та подання продажу
готується командою:

./run.sh story

УВАГА: story видаляє поточні дані Docker-проєкту
та створює чисту базу для цього сценарію.

Далі виконувати файли 19 і 20 по кроках у двох сесіях.
Інструкція: README/README_parallel_story.md.

## Експеримент продуктивності

Проводити окремо, після збереження результатів інших тестів:

./run.sh reset
./run.sh module1
./run.sh module4

УВАГА: reset видаляє поточні дані Docker-проєкту.
Модулі зі вставками не слід повторно запускати
на вже заповненій базі.