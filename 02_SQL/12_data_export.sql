-- =====================================================
-- OLIST E-COMMERCE CAPSTONE PROJECT
-- Script 12: Analytical Dataset Export
-- Purpose: Prepare datasets for Python and Tableau
-- =====================================================

USE olist_ecommerce;

-- Order-level analytical dataset

SELECT *
FROM vw_order_analysis;

-- Item-level analytical dataset

SELECT *
FROM vw_order_item_analysis;