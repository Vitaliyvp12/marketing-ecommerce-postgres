COPY campaigns
FROM '/data/campaigns.csv'
DELIMITER ','
CSV HEADER;

COPY customers
FROM '/data/customers.csv'
DELIMITER ','
CSV HEADER;

COPY products
FROM '/data/products.csv'
DELIMITER ','
CSV HEADER;

COPY events
FROM '/data/events.csv'
DELIMITER ','
CSV HEADER;

COPY transactions
FROM '/data/transactions.csv'
DELIMITER ','
CSV HEADER;