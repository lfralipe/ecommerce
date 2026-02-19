-- =====================================================
-- CRIAÇÃO DO BANCO
-- =====================================================

DROP DATABASE IF EXISTS ecommerce;
CREATE DATABASE ecommerce;
USE ecommerce;

-- =====================================================
-- CLIENTS
-- =====================================================

CREATE TABLE clients (
    idClient INT AUTO_INCREMENT PRIMARY KEY,
    clientType ENUM('PF','PJ') NOT NULL,
    Fname VARCHAR(100),
    CPF CHAR(11),
    CNPJ CHAR(15),
    Address VARCHAR(255),

    CONSTRAINT unique_cpf_client UNIQUE (CPF),
    CONSTRAINT unique_cnpj_client UNIQUE (CNPJ),

    CONSTRAINT chk_client_type CHECK (
        (clientType = 'PF' AND CPF IS NOT NULL AND CNPJ IS NULL)
        OR
        (clientType = 'PJ' AND CNPJ IS NOT NULL AND CPF IS NULL)
    )
);

-- =====================================================
-- PRODUCT
-- =====================================================

CREATE TABLE product (
    idProduct INT AUTO_INCREMENT PRIMARY KEY,
    Pname VARCHAR(255) NOT NULL,
    classification_kids BOOLEAN DEFAULT FALSE,
    category ENUM('Eletrônico','Vestimenta','Brinquedos','Alimentos','Móveis') NOT NULL,
    avaliacao FLOAT DEFAULT 0,
    size VARCHAR(10)
);

-- =====================================================
-- ORDERS
-- =====================================================

CREATE TABLE orders (
    idOrder INT AUTO_INCREMENT PRIMARY KEY,
    idOrderClient INT NOT NULL,
    orderStatus ENUM('Cancelado','Confirmado','Em processamento')
        DEFAULT 'Em processamento',
    orderDescription VARCHAR(255),
    sendValue FLOAT DEFAULT 10,
    paymentCash BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_orders_client
        FOREIGN KEY (idOrderClient)
        REFERENCES clients(idClient)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- DELIVERY
-- =====================================================

CREATE TABLE delivery (
    idDelivery INT AUTO_INCREMENT PRIMARY KEY,
    idOrder INT UNIQUE,
    deliveryStatus ENUM('Aguardando envio','Em transporte','Entregue')
        DEFAULT 'Aguardando envio',
    trackingCode VARCHAR(50),

    CONSTRAINT fk_delivery_order
        FOREIGN KEY (idOrder)
        REFERENCES orders(idOrder)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- PAYMENTS
-- =====================================================

CREATE TABLE payments (
    idClient INT NOT NULL,
    idPayment INT NOT NULL,
    typePayment ENUM('Boleto','Cartão','Dois cartões') NOT NULL,
    limitAvailable FLOAT,

    PRIMARY KEY (idClient, idPayment),

    CONSTRAINT fk_payments_client
        FOREIGN KEY (idClient)
        REFERENCES clients(idClient)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- =====================================================
-- SUPPLIER
-- =====================================================

CREATE TABLE supplier (
    idSupplier INT AUTO_INCREMENT PRIMARY KEY,
    SocialName VARCHAR(255) NOT NULL,
    CNPJ CHAR(15) NOT NULL,
    contact CHAR(11) NOT NULL,

    CONSTRAINT unique_supplier UNIQUE (CNPJ)
);

-- =====================================================
-- SELLER
-- =====================================================

CREATE TABLE seller (
    idSeller INT AUTO_INCREMENT PRIMARY KEY,
    SocialName VARCHAR(255) NOT NULL,
    AbstName VARCHAR(255),
    CNPJ CHAR(15),
    CPF CHAR(11),
    location VARCHAR(255),
    contact CHAR(11) NOT NULL,

    CONSTRAINT unique_cnpj_seller UNIQUE (CNPJ),
    CONSTRAINT unique_cpf_seller UNIQUE (CPF)
);

-- =====================================================
-- PRODUCT STORAGE
-- =====================================================

CREATE TABLE productStorage (
    idProdStorage INT AUTO_INCREMENT PRIMARY KEY,
    storageLocation VARCHAR(255),
    quantity INT DEFAULT 0
);

-- =====================================================
-- TABELAS N:N
-- =====================================================

-- PRODUCT x ORDERS
CREATE TABLE productOrder (
    idPOproduct INT,
    idPOorder INT,
    poQuantity INT DEFAULT 1,
    poStatus ENUM('Disponível','Sem estoque') DEFAULT 'Disponível',

    PRIMARY KEY (idPOproduct, idPOorder),

    CONSTRAINT fk_productorder_product
        FOREIGN KEY (idPOproduct)
        REFERENCES product(idProduct)
        ON DELETE CASCADE,

    CONSTRAINT fk_productorder_order
        FOREIGN KEY (idPOorder)
        REFERENCES orders(idOrder)
        ON DELETE CASCADE
);

-- PRODUCT x SELLER
CREATE TABLE productSeller (
    idPseller INT,
    idPproduct INT,
    prodQuantity INT DEFAULT 1,

    PRIMARY KEY (idPseller, idPproduct),

    CONSTRAINT fk_product_seller
        FOREIGN KEY (idPseller)
        REFERENCES seller(idSeller)
        ON DELETE CASCADE,

    CONSTRAINT fk_product_product
        FOREIGN KEY (idPproduct)
        REFERENCES product(idProduct)
        ON DELETE CASCADE
);

-- PRODUCT x SUPPLIER
CREATE TABLE productSupplier (
    idPsSupplier INT,
    idPsProduct INT,
    quantity INT NOT NULL,

    PRIMARY KEY (idPsSupplier, idPsProduct),

    CONSTRAINT fk_product_supplier_supplier
        FOREIGN KEY (idPsSupplier)
        REFERENCES supplier(idSupplier)
        ON DELETE CASCADE,

    CONSTRAINT fk_product_supplier_product
        FOREIGN KEY (idPsProduct)
        REFERENCES product(idProduct)
        ON DELETE CASCADE
);

-- PRODUCT x STORAGE
CREATE TABLE storageLocation (
    idLproduct INT,
    idLstorage INT,
    location VARCHAR(255) NOT NULL,

    PRIMARY KEY (idLproduct, idLstorage),

    CONSTRAINT fk_storage_location_product
        FOREIGN KEY (idLproduct)
        REFERENCES product(idProduct)
        ON DELETE CASCADE,

    CONSTRAINT fk_storage_location_storage
        FOREIGN KEY (idLstorage)
        REFERENCES productStorage(idProdStorage)
        ON DELETE CASCADE
);


Quantos pedidos foram feitos?

SELECT 
    c.idClient,
    c.Fname,
    COUNT(o.idOrder) AS total_pedidos
FROM clients c
LEFT JOIN orders o 
    ON c.idClient = o.idOrderClient
GROUP BY c.idClient, c.Fname
ORDER BY total_pedidos DESC;

Algum vendedor também é fornecedor?

SELECT 
    s.idSeller,
    s.SocialName AS Nome_Vendedor,
    f.idSupplier,
    f.SocialName AS Nome_Fornecedor
FROM seller s
INNER JOIN supplier f 
    ON s.CNPJ = f.CNPJ;



Relação de produtos, fornecedores e estoques:

SELECT 
    p.Pname AS Produto,
    f.SocialName AS Fornecedor,
    ps.quantity AS Quantidade_Fornecedor,
    st.storageLocation AS Nome_Estoque,
    st.quantity AS Quantidade_Estoque,
    sl.location AS Localizacao
FROM product p
INNER JOIN productSupplier ps 
    ON p.idProduct = ps.idPsProduct
INNER JOIN supplier f 
    ON ps.idPsSupplier = f.idSupplier
INNER JOIN storageLocation sl 
    ON p.idProduct = sl.idLproduct
INNER JOIN productStorage st 
    ON sl.idLstorage = st.idProdStorage;


Relação de nomes dos fornecedores e nomes dos produtos:

SELECT 
    f.SocialName AS Fornecedor,
    p.Pname AS Produto
FROM supplier f
INNER JOIN productSupplier ps 
    ON f.idSupplier = ps.idPsSupplier
INNER JOIN product p 
    ON ps.idPsProduct = p.idProduct
ORDER BY f.SocialName;


