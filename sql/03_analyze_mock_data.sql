-- Количество записей и уникальных идентификаторов
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS original_ids,
    COUNT(DISTINCT row_id) AS unique_rows
FROM mock_data;

-- Проверка идентификаторов внутри каждого файла
SELECT
    source_file,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(DISTINCT sale_customer_id) AS customer_ids,
    COUNT(DISTINCT sale_seller_id) AS seller_ids,
    COUNT(DISTINCT sale_product_id) AS product_ids
FROM mock_data
GROUP BY source_file
ORDER BY source_file;

-- Проверка соответствия идентификаторов
SELECT
    COUNT(*) FILTER (
        WHERE id IS DISTINCT FROM sale_customer_id
    ) AS customer_id_mismatch,
    COUNT(*) FILTER (
        WHERE id IS DISTINCT FROM sale_seller_id
    ) AS seller_id_mismatch,
    COUNT(*) FILTER (
        WHERE id IS DISTINCT FROM sale_product_id
    ) AS product_id_mismatch
FROM mock_data;

-- Количество уникальных значений измерений
SELECT
    COUNT(DISTINCT customer_email) AS customers,
    COUNT(DISTINCT seller_email) AS sellers,
    COUNT(DISTINCT product_name) AS product_names,
    COUNT(DISTINCT product_category) AS product_categories,
    COUNT(DISTINCT product_brand) AS brands,
    COUNT(DISTINCT pet_category) AS pet_categories,
    COUNT(DISTINCT store_name) AS store_names,
    COUNT(DISTINCT store_email) AS store_emails,
    COUNT(DISTINCT supplier_name) AS supplier_names,
    COUNT(DISTINCT supplier_email) AS supplier_emails,
    COUNT(DISTINCT sale_date) AS sale_dates
FROM mock_data;

-- Перечень категорий товаров
SELECT product_category, COUNT(*) AS row_count
FROM mock_data
GROUP BY product_category
ORDER BY row_count DESC;

-- Перечень категорий домашних животных
SELECT pet_category, COUNT(*) AS row_count
FROM mock_data
GROUP BY pet_category
ORDER BY row_count DESC;

-- Проверка количественных показателей
SELECT
    MIN(product_price) AS min_price,
    MAX(product_price) AS max_price,
    MIN(sale_quantity) AS min_quantity,
    MAX(sale_quantity) AS max_quantity,
    SUM(sale_quantity) AS total_quantity,
    SUM(sale_total_price) AS total_revenue
FROM mock_data;

-- Проверка соответствия суммы продажи цене и количеству
SELECT COUNT(*) AS price_mismatch_count
FROM mock_data
WHERE sale_total_price <> product_price * sale_quantity;

-- Диапазон дат продаж
SELECT
    MIN(sale_date) AS first_sale,
    MAX(sale_date) AS last_sale
FROM mock_data;

-- Пропущенные значения
SELECT
    COUNT(*) FILTER (
        WHERE customer_postal_code IS NULL
    ) AS missing_customer_postal,
    COUNT(*) FILTER (
        WHERE seller_postal_code IS NULL
    ) AS missing_seller_postal,
    COUNT(*) FILTER (
        WHERE store_state IS NULL
    ) AS missing_store_state
FROM mock_data;
