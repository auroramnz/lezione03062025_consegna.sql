-- ============================================================================
-- ESERCIZIO: INTERROGARE, FILTRARE E RAGGRUPPARE
-- Database di riferimento: AdventureWorksDW
-- ============================================================================

-- Selezioniamo il database corretto su cui lavorare
USE AdventureWorksDW; 


-- ----------------------------------------------------------------------------
-- 1. Esercizio Schema concettuale: Verifica Chiave Primaria su DimProduct
-- ----------------------------------------------------------------------------
-- CONSIDERAZIONI E RAGIONAMENTI:
-- Per verificare che ProductKey sia una chiave primaria a livello di dati, 
-- dobbiamo accertarci che ogni valore sia unico (nessun duplicato) e non nullo.
-- Raggruppiamo i record per ProductKey e usiamo HAVING per estrarre eventuali 
-- chiavi duplicate. Se la query restituisce 0 righe, il campo è univoco.

SELECT 
    ProductKey, 
    COUNT(*) AS ConteggioDuplicati
FROM 
    DimProduct
GROUP BY 
    ProductKey
HAVING 
    COUNT(*) > 1; -- Filtro applicato sul conteggio aggregato


-- ----------------------------------------------------------------------------
-- 2. Verifica Chiave Primaria Composta (SalesOrderNumber, SalesOrderLineNumber)
-- ----------------------------------------------------------------------------
-- CONSIDERAZIONI E RAGIONAMENTI:
-- Applichiamo la stessa logica del punto 1. Raggruppiamo per la combinazione 
-- delle due colonne: se la coppia di valori compare più di una volta, il vincolo
-- di unicità della chiave primaria composta sarebbe violato.

SELECT 
    SalesOrderNumber,
    SalesOrderLineNumber,
    COUNT(*) AS ConteggioDuplicati
FROM 
    FactResellerSales
GROUP BY 
    SalesOrderNumber,
    SalesOrderLineNumber
HAVING 
    COUNT(*) > 1;


-- ----------------------------------------------------------------------------
-- 3. Conteggio Transazioni Giornaliere dal 1° Gennaio 2020
-- ----------------------------------------------------------------------------
-- REGOLA: Usiamo WHERE per filtrare la colonna data prima del raggruppamento.

SELECT 
    OrderDate AS DataOrdine,
    COUNT(SalesOrderLineNumber) AS NumeroTransazioni
FROM 
    FactResellerSales
WHERE 
    OrderDate >= '2020-01-01'
GROUP BY 
    OrderDate
ORDER BY 
    DataOrdine ASC;


-- ----------------------------------------------------------------------------
-- 4. Analisi Vendite per Prodotto dal 1° Gennaio 2020 (Alias Parlanti)
-- ----------------------------------------------------------------------------
SELECT 
    p.EnglishProductName AS NomeProdotto,
    SUM(f.SalesAmount) AS FatturatoTotale,
    SUM(f.OrderQuantity) AS QuantitaTotaleVenduta,
    AVG(f.UnitPrice) AS PrezzoMedioVendita
FROM 
    FactResellerSales f
INNER JOIN 
    DimProduct p ON f.ProductKey = p.ProductKey
WHERE 
    f.OrderDate >= '2020-01-01'
GROUP BY 
    p.ProductKey, 
    p.EnglishProductName
ORDER BY 
    FatturatoTotale DESC;


-- ----------------------------------------------------------------------------
-- 5. Esercizio Schema concettuale: Fatturato e Quantità per Categoria
-- ----------------------------------------------------------------------------
-- CONSIDERAZIONI SULLO SCHEMA CONCETTUALE:
-- La categoria non è presente in FactResellerSales o in DimProduct. 
-- Per raggiungerla dobbiamo unire le tabelle seguendo la catena delle relazioni:
-- FactResellerSales -> DimProduct -> DimProductSubcategory -> DimProductCategory

SELECT 
    pc.EnglishProductCategoryName AS NomeCategoriaProdotto,
    SUM(f.SalesAmount) AS FatturatoTotale,
    SUM(f.OrderQuantity) AS QuantitaTotaleVenduta
FROM 
    FactResellerSales f
INNER JOIN 
    DimProduct p ON f.ProductKey = p.ProductKey
INNER JOIN 
    DimProductSubcategory ps ON p.ProductSubcategoryKey = ps.ProductSubcategoryKey
INNER JOIN 
    DimProductCategory pc ON ps.ProductCategoryKey = pc.ProductCategoryKey
GROUP BY 
    pc.ProductCategoryKey, 
    pc.EnglishProductCategoryName
ORDER BY 
    FatturatoTotale DESC;


-- ----------------------------------------------------------------------------
-- 6. TIP: Fatturato per Città superiore a 60K dal 1° Gennaio 2020
-- ----------------------------------------------------------------------------
-- CONSIDERAZIONI SULLO SCHEMA CONCETTUALE:
-- Colleghiamo le vendite alla città passando attraverso l'anagrafica dei rivenditori:
-- FactResellerSales -> DimReseller -> DimGeography
--
-- APPLICAZIONE REGOLE DI FILTRO:
-- - WHERE: Filtra la colonna data prima del raggruppamento.
-- - HAVING: Filtra la somma del fatturato (funzione aggregata) dopo il GROUP BY.

SELECT 
    g.City AS Citta,
    SUM(f.SalesAmount) AS FatturatoTotale
FROM 
    FactResellerSales f
INNER JOIN 
    DimReseller r ON f.ResellerKey = r.ResellerKey
INNER JOIN 
    DimGeography g ON r.GeographyKey = g.GeographyKey
WHERE 
    f.OrderDate >= '2020-01-01'
GROUP BY 
    g.City
HAVING 
    SUM(f.SalesAmount) > 60000
ORDER BY 
    FatturatoTotale DESC;