BEGIN;

-- Очистка аналитических таблиц перед повторной загрузкой
TRUNCATE TABLE
    snowflake.fact_sales,
    snowflake.dim_customers,
    snowflake.dim_sellers,
    snowflake.dim_products,
    snowflake.dim_stores,
    snowflake.dim_suppliers,
    snowflake.dim_customer_pets,
    snowflake.dim_countries,
    snowflake.dim_product_categories,
    snowflake.dim_brands,
    snowflake.dim_pet_categories,
    snowflake.dim_dates
RESTART IDENTITY;

-- Страны
INSERT INTO snowflake.dim_countries (country_name)
SELECT customer_country FROM public.mock_data
UNION
SELECT seller_country FROM public.mock_data
UNION
SELECT store_country FROM public.mock_data
UNION
SELECT supplier_country FROM public.mock_data;

-- Категории товаров
INSERT INTO snowflake.dim_product_categories (category_name)
SELECT DISTINCT product_category
FROM public.mock_data;

-- Бренды
INSERT INTO snowflake.dim_brands (brand_name)
SELECT DISTINCT product_brand
FROM public.mock_data;

-- Категории животных
INSERT INTO snowflake.dim_pet_categories (category_name)
SELECT DISTINCT pet_category
FROM public.mock_data;

-- Даты продаж
INSERT INTO snowflake.dim_dates (
    date_id,
    year,
    quarter,
    month,
    day,
    day_of_week
)
SELECT DISTINCT
    sale_date,
    EXTRACT(YEAR FROM sale_date)::INTEGER,
    EXTRACT(QUARTER FROM sale_date)::INTEGER,
    EXTRACT(MONTH FROM sale_date)::INTEGER,
    EXTRACT(DAY FROM sale_date)::INTEGER,
    EXTRACT(ISODOW FROM sale_date)::INTEGER
FROM public.mock_data;

-- Характеристики питомцев покупателей
INSERT INTO snowflake.dim_customer_pets (
    pet_type,
    pet_name,
    pet_breed
)
SELECT DISTINCT
    customer_pet_type,
    customer_pet_name,
    customer_pet_breed
FROM public.mock_data;

-- Покупатели
INSERT INTO snowflake.dim_customers (
    original_customer_id,
    source_file,
    first_name,
    last_name,
    age,
    email,
    postal_code,
    country_id,
    pet_id
)
SELECT
    m.sale_customer_id,
    m.source_file,
    m.customer_first_name,
    m.customer_last_name,
    m.customer_age,
    m.customer_email,
    m.customer_postal_code,
    c.country_id,
    p.pet_id
FROM public.mock_data m
JOIN snowflake.dim_countries c
    ON c.country_name = m.customer_country
JOIN snowflake.dim_customer_pets p
    ON p.pet_type = m.customer_pet_type
    AND p.pet_name = m.customer_pet_name
    AND p.pet_breed = m.customer_pet_breed;

-- Продавцы
INSERT INTO snowflake.dim_sellers (
    original_seller_id,
    source_file,
    first_name,
    last_name,
    email,
    postal_code,
    country_id
)
SELECT
    m.sale_seller_id,
    m.source_file,
    m.seller_first_name,
    m.seller_last_name,
    m.seller_email,
    m.seller_postal_code,
    c.country_id
FROM public.mock_data m
JOIN snowflake.dim_countries c
    ON c.country_name = m.seller_country;

-- Товары
INSERT INTO snowflake.dim_products (
    original_product_id,
    source_file,
    product_name,
    category_id,
    brand_id,
    pet_category_id,
    price,
    quantity,
    weight,
    color,
    size,
    material,
    description,
    rating,
    reviews,
    release_date,
    expiry_date
)
SELECT
    m.sale_product_id,
    m.source_file,
    m.product_name,
    c.category_id,
    b.brand_id,
    p.pet_category_id,
    m.product_price,
    m.product_quantity,
    m.product_weight,
    m.product_color,
    m.product_size,
    m.product_material,
    m.product_description,
    m.product_rating,
    m.product_reviews,
    m.product_release_date,
    m.product_expiry_date
FROM public.mock_data m
JOIN snowflake.dim_product_categories c
    ON c.category_name = m.product_category
JOIN snowflake.dim_brands b
    ON b.brand_name = m.product_brand
JOIN snowflake.dim_pet_categories p
    ON p.category_name = m.pet_category;

-- Магазины
INSERT INTO snowflake.dim_stores (
    store_name,
    location,
    city,
    state,
    country_id,
    phone,
    email
)
SELECT
    m.store_name,
    m.store_location,
    m.store_city,
    m.store_state,
    c.country_id,
    m.store_phone,
    m.store_email
FROM public.mock_data m
JOIN snowflake.dim_countries c
    ON c.country_name = m.store_country;

-- Поставщики
INSERT INTO snowflake.dim_suppliers (
    supplier_name,
    contact,
    email,
    phone,
    address,
    city,
    country_id
)
SELECT
    m.supplier_name,
    m.supplier_contact,
    m.supplier_email,
    m.supplier_phone,
    m.supplier_address,
    m.supplier_city,
    c.country_id
FROM public.mock_data m
JOIN snowflake.dim_countries c
    ON c.country_name = m.supplier_country;

-- Факты продаж
INSERT INTO snowflake.fact_sales (
    source_row_id,
    original_sale_id,
    source_file,
    date_id,
    customer_id,
    seller_id,
    product_id,
    store_id,
    supplier_id,
    sale_quantity,
    sale_total_price
)
SELECT
    m.row_id,
    m.id,
    m.source_file,
    d.date_id,
    c.customer_id,
    s.seller_id,
    p.product_id,
    st.store_id,
    sp.supplier_id,
    m.sale_quantity,
    m.sale_total_price
FROM public.mock_data m
JOIN snowflake.dim_dates d
    ON d.date_id = m.sale_date
JOIN snowflake.dim_customers c
    ON c.original_customer_id = m.sale_customer_id
    AND c.source_file = m.source_file
JOIN snowflake.dim_sellers s
    ON s.original_seller_id = m.sale_seller_id
    AND s.source_file = m.source_file
JOIN snowflake.dim_products p
    ON p.original_product_id = m.sale_product_id
    AND p.source_file = m.source_file
JOIN snowflake.dim_stores st
    ON st.email = m.store_email
JOIN snowflake.dim_suppliers sp
    ON sp.email = m.supplier_email;

-- Проверка отсутствия потерь при загрузке фактов
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM snowflake.fact_sales)
       <> (SELECT COUNT(*) FROM public.mock_data)
    THEN
        RAISE EXCEPTION 'Sales row count mismatch';
    END IF;
END $$;

COMMIT;
