-- Сравнение исходных и преобразованных данных
SELECT
    'mock_data' AS source,
    COUNT(*) AS sales_count,
    SUM(sale_quantity) AS total_quantity,
    SUM(sale_total_price) AS total_revenue
FROM public.mock_data

UNION ALL

SELECT
    'fact_sales',
    COUNT(*),
    SUM(sale_quantity),
    SUM(sale_total_price)
FROM snowflake.fact_sales;

-- Проверка отсутствия потерянных записей
SELECT COUNT(*) AS missing_sales
FROM public.mock_data m
LEFT JOIN snowflake.fact_sales f
    ON f.source_row_id = m.row_id
WHERE f.sale_id IS NULL;

-- Проверка отсутствия лишних записей
SELECT COUNT(*) AS extra_sales
FROM snowflake.fact_sales f
LEFT JOIN public.mock_data m
    ON m.row_id = f.source_row_id
WHERE m.row_id IS NULL;

-- Проверка отсутствия дубликатов продаж
SELECT
    COUNT(*) - COUNT(DISTINCT source_row_id)
        AS duplicate_sales
FROM snowflake.fact_sales;

-- Проверка внешних ключей
SELECT
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_catalog = kcu.constraint_catalog
    AND tc.constraint_schema = kcu.constraint_schema
    AND tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_catalog = ccu.constraint_catalog
    AND tc.constraint_schema = ccu.constraint_schema
    AND tc.constraint_name = ccu.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
    AND tc.table_schema = 'snowflake'
ORDER BY tc.table_name, kcu.column_name;

-- Проверка сохранности всех исходных атрибутов
SELECT COUNT(*) AS mismatched_rows
FROM snowflake.fact_sales f
JOIN public.mock_data m
    ON m.row_id = f.source_row_id
JOIN snowflake.dim_customers c
    ON c.customer_id = f.customer_id
JOIN snowflake.dim_customer_pets cp
    ON cp.pet_id = c.pet_id
JOIN snowflake.dim_countries cc
    ON cc.country_id = c.country_id
JOIN snowflake.dim_sellers s
    ON s.seller_id = f.seller_id
JOIN snowflake.dim_countries sc
    ON sc.country_id = s.country_id
JOIN snowflake.dim_products p
    ON p.product_id = f.product_id
JOIN snowflake.dim_product_categories pc
    ON pc.category_id = p.category_id
JOIN snowflake.dim_brands b
    ON b.brand_id = p.brand_id
JOIN snowflake.dim_pet_categories pt
    ON pt.pet_category_id = p.pet_category_id
JOIN snowflake.dim_stores st
    ON st.store_id = f.store_id
JOIN snowflake.dim_countries stc
    ON stc.country_id = st.country_id
JOIN snowflake.dim_suppliers sp
    ON sp.supplier_id = f.supplier_id
JOIN snowflake.dim_countries spc
    ON spc.country_id = sp.country_id
JOIN snowflake.dim_dates d
    ON d.date_id = f.date_id
WHERE ROW(
    m.id,
    m.customer_first_name,
    m.customer_last_name,
    m.customer_age,
    m.customer_email,
    m.customer_country,
    m.customer_postal_code,
    m.customer_pet_type,
    m.customer_pet_name,
    m.customer_pet_breed,
    m.seller_first_name,
    m.seller_last_name,
    m.seller_email,
    m.seller_country,
    m.seller_postal_code,
    m.product_name,
    m.product_category,
    m.product_price,
    m.product_quantity,
    m.sale_date,
    m.sale_customer_id,
    m.sale_seller_id,
    m.sale_product_id,
    m.sale_quantity,
    m.sale_total_price,
    m.store_name,
    m.store_location,
    m.store_city,
    m.store_state,
    m.store_country,
    m.store_phone,
    m.store_email,
    m.pet_category,
    m.product_weight,
    m.product_color,
    m.product_size,
    m.product_brand,
    m.product_material,
    m.product_description,
    m.product_rating,
    m.product_reviews,
    m.product_release_date,
    m.product_expiry_date,
    m.supplier_name,
    m.supplier_contact,
    m.supplier_email,
    m.supplier_phone,
    m.supplier_address,
    m.supplier_city,
    m.supplier_country,
    m.source_file,
    m.source_file,
    m.source_file,
    m.source_file
) IS DISTINCT FROM ROW(
    f.original_sale_id,
    c.first_name,
    c.last_name,
    c.age,
    c.email,
    cc.country_name,
    c.postal_code,
    cp.pet_type,
    cp.pet_name,
    cp.pet_breed,
    s.first_name,
    s.last_name,
    s.email,
    sc.country_name,
    s.postal_code,
    p.product_name,
    pc.category_name,
    p.price,
    p.quantity,
    d.date_id,
    c.original_customer_id,
    s.original_seller_id,
    p.original_product_id,
    f.sale_quantity,
    f.sale_total_price,
    st.store_name,
    st.location,
    st.city,
    st.state,
    stc.country_name,
    st.phone,
    st.email,
    pt.category_name,
    p.weight,
    p.color,
    p.size,
    b.brand_name,
    p.material,
    p.description,
    p.rating,
    p.reviews,
    p.release_date,
    p.expiry_date,
    sp.supplier_name,
    sp.contact,
    sp.email,
    sp.phone,
    sp.address,
    sp.city,
    spc.country_name,
    f.source_file,
    c.source_file,
    s.source_file,
    p.source_file
);
