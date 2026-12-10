-- =====================================================
-- RESET DE DESENVOLVIMENTO/CI — DESTRUTIVO
-- APAGA integralmente o banco loja_ecommerce.
-- Nunca execute em ambiente com dados que devam ser preservados.
-- =====================================================

DROP DATABASE IF EXISTS loja_ecommerce;
CREATE DATABASE loja_ecommerce
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
