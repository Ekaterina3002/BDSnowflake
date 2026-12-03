BEGIN;

CREATE SCHEMA snowflake;

CREATE TABLE snowflake.dim_countries (
    country_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_name TEXT NOT NULL UNIQUE
);

CREATE TABLE snowflake.dim_product_categories (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE snowflake.dim_brands (
    brand_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    brand_name TEXT NOT NULL UNIQUE
);

CREATE TABLE snowflake.dim_pet_categories (
    pet_category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE snowflake.dim_dates (
    date_id DATE PRIMARY KEY,
    year INTEGER NOT NULL,
    quarter INTEGER NOT NULL,
    month INTEGER NOT NULL,
    day INTEGER NOT NULL,
    day_of_week INTEGER NOT NULL
);

CREATE TABLE snowflake.dim_customer_pets (
    pet_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pet_type TEXT NOT NULL,
    pet_name TEXT NOT NULL,
    pet_breed TEXT NOT NULL,
    UNIQUE (pet_type, pet_name, pet_breed)
);

CREATE TABLE snowflake.dim_customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    original_customer_id INTEGER NOT NULL,
    source_file TEXT NOT NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    age INTEGER,
    email TEXT NOT NULL UNIQUE,
    postal_code TEXT,
    country_id INTEGER NOT NULL
        REFERENCES snowflake.dim_countries(country_id),
    pet_id BIGINT NOT NULL
        REFERENCES snowflake.dim_customer_pets(pet_id),
    UNIQUE (source_file, original_customer_id)
);

CREATE TABLE snowflake.dim_sellers (
    seller_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    original_seller_id INTEGER NOT NULL,
    source_file TEXT NOT NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    postal_code TEXT,
    country_id INTEGER NOT NULL
        REFERENCES snowflake.dim_countries(country_id),
    UNIQUE (source_file, original_seller_id)
);

CREATE TABLE snowflake.dim_products (
    product_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    original_product_id INTEGER NOT NULL,
    source_file TEXT NOT NULL,
    product_name TEXT NOT NULL,
    category_id INTEGER NOT NULL
        REFERENCES snowflake.dim_product_categories(category_id),
    brand_id INTEGER NOT NULL
        REFERENCES snowflake.dim_brands(brand_id),
    pet_category_id INTEGER NOT NULL
        REFERENCES snowflake.dim_pet_categories(pet_category_id),
    price NUMERIC,
    quantity INTEGER,
    weight NUMERIC,
    color TEXT,
    size TEXT,
    material TEXT,
    description TEXT,
    rating NUMERIC,
    reviews INTEGER,
    release_date DATE,
    expiry_date DATE,
    UNIQUE (source_file, original_product_id)
);

CREATE TABLE snowflake.dim_stores (
    store_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    store_name TEXT NOT NULL,
    location TEXT,
    city TEXT,
    state TEXT,
    country_id INTEGER NOT NULL
        REFERENCES snowflake.dim_countries(country_id),
    phone TEXT,
    email TEXT NOT NULL UNIQUE
);

CREATE TABLE snowflake.dim_suppliers (
    supplier_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_name TEXT NOT NULL,
    contact TEXT,
    email TEXT NOT NULL UNIQUE,
    phone TEXT,
    address TEXT,
    city TEXT,
    country_id INTEGER NOT NULL
        REFERENCES snowflake.dim_countries(country_id)
);

CREATE TABLE snowflake.fact_sales (
    sale_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    original_sale_id INTEGER NOT NULL,
    source_file TEXT NOT NULL,
    date_id DATE NOT NULL
        REFERENCES snowflake.dim_dates(date_id),
    customer_id BIGINT NOT NULL
        REFERENCES snowflake.dim_customers(customer_id),
    seller_id BIGINT NOT NULL
        REFERENCES snowflake.dim_sellers(seller_id),
    product_id BIGINT NOT NULL
        REFERENCES snowflake.dim_products(product_id),
    store_id BIGINT NOT NULL
        REFERENCES snowflake.dim_stores(store_id),
    supplier_id BIGINT NOT NULL
        REFERENCES snowflake.dim_suppliers(supplier_id),
    sale_quantity INTEGER NOT NULL,
    sale_total_price NUMERIC NOT NULL,
    UNIQUE (source_file, original_sale_id)
);

COMMIT;
