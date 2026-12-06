## Ownership Transfer – Database Setup Guide  
  
To run the database and server succesfuly ensure you did the following steps:

1. Clone GitHub repository https://github.com/Tesoley/Ownership-Transfer  
or download zip file with the project.  
  
2. Ensure your desktop Docker is running  
  
3. Launch the PostgreSQL container (regdb): ```docker compose up -d --wait```  
  
4. To verify that the container is running: ```docker compose ps```  
  
5. Make the script executable:  
```chmod +x run.sh```
  
6. run modules to load the data and tables:  
```./run.sh module1```  
 ```./run.sh module2```  
```./run.sh module3```  
```./run.sh module4```  
  
  
  
We can also do reset using: ```docker compose exec db psql -U postgres -d regdb -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"```  
  


### In case you cannot see the tables:
  
<img src="image.png" alt="Description" width="500">  
  
Enter Servers  -> Register -> Server -> Connection
  
Fulfill connections with passwords from docker-compose.yml