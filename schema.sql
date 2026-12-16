CREATE TABLE dim_person (
    person_key SERIAL PRIMARY KEY,
    person_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    branch VARCHAR(100) NOT NULL,
    plan VARCHAR(50) NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE,
    is_current BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_plan CHECK (plan IN ('standart', 'premium'))
);

CREATE TABLE dim_item (
    item_id INT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE dim_date (
    date DATE PRIMARY KEY,
    year INT NOT NULL,
    month INT NOT NULL,
    day INT NOT NULL
);

CREATE TABLE fact_events (
    event_id INT PRIMARY KEY,
    person_key INT NOT NULL REFERENCES dim_person(person_key),
    item_id INT NOT NULL REFERENCES dim_item(item_id),
    branch VARCHAR(100) NOT NULL,
    event_date DATE NOT NULL REFERENCES dim_date(date),
    quantity INT NOT NULL CHECK (quantity > 0)
);
