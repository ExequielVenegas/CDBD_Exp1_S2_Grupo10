-- =====================================================
-- PROYECTO: PRY2205 - Semana 2
-- =====================================================


-- CASO 1: Análisis de Facturas
-- Descripción: Reporte de facturas emitidas el año anterior
-- con clasificación de montos y formas de pago

SELECT 
    numfactura AS "N° Factura",
    TO_CHAR(fecha, 'DD "de" MONTH YYYY', 'NLS_DATE_LANGUAGE=SPANISH') AS "Fecha Emison",
    LPAD(rutcliente, 10, '0') AS "RUT Cliente",
    TO_CHAR(neto, '$999,999') AS "Monto Neto",
    TO_CHAR(iva, '$999,999') AS "Monto Iva",
    TO_CHAR(total, '$999,999') AS "Total factura",
    CASE 
        WHEN total BETWEEN 0 AND 50000 THEN 'Bajo'
        WHEN total BETWEEN 50001 AND 100000 THEN 'Medio'
        WHEN total > 100000 THEN 'Alto'
    END AS "Categoría Monto",
    CASE codpago
        WHEN 1 THEN 'EFECTIVO'
        WHEN 2 THEN 'TARJETA DEBITO'
        WHEN 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "Forma de Pago"
FROM factura
WHERE EXTRACT(YEAR FROM fecha) = EXTRACT(YEAR FROM SYSDATE) - 1
ORDER BY fecha DESC, neto DESC;


-- CASO 2: Clasificación de Clientes
-- Descripción: Reporte de clientes activos con categorización
-- de crédito y manejo de valores nulos

SELECT 
    LPAD(rutcliente, 12, '*') AS "RUT Cliente",
    INITCAP(nombre) AS "Cliente",
    NVL(TO_CHAR(telefono), 'Sin teléfono') AS "TELÉFONO",
    NVL(TO_CHAR(codcomuna), 'Sin comuna') AS "COMUNA",
    CASE 
        WHEN estado = 'A' THEN 'A'
        WHEN estado = 'B' THEN 'B'
    END AS "ESTADO",
    CASE
        WHEN (saldo / credito) * 100 < 50 THEN 
            'Bueno ( ' || TO_CHAR(credito - saldo, '$9,999,999') || ')'
        WHEN (saldo / credito) * 100 BETWEEN 50 AND 80 THEN 
            'Regular ( ' || TO_CHAR(saldo, '$9,999,999') || ')'
        WHEN (saldo / credito) * 100 > 80 THEN 'Crítico'
    END AS "Estado Crédito",
    CASE 
        WHEN mail IS NULL THEN 'Correo no registrado'
        ELSE SUBSTR(mail, INSTR(mail, '@') + 1)
    END AS "Dominio Correo"
FROM cliente
WHERE estado = 'A' 
  AND credito > 0
ORDER BY nombre ASC;


-- CASO 3: Stock de Productos
-- Descripción: Reporte de productos con alertas de stock,
-- conversión de dólares y cálculo de descuentos

-- Variables de sustitución
DEFINE TIPOCAMBIO_DOLAR = 950
DEFINE UMBRAL_BAJO = 40
DEFINE UMBRAL_ALTO = 60

SELECT 
    codproducto AS "ID Producto",
    descripcion AS "Descripción de Producto",
    CASE 
        WHEN valorcompradolar IS NULL THEN 'Sin registro'
        ELSE TO_CHAR(valorcompradolar, '999.99') || ' USD'
    END AS "Compra en USD",
    CASE 
        WHEN valorcompradolar IS NULL THEN 'Sin registro'
        ELSE TO_CHAR(ROUND(valorcompradolar * &TIPOCAMBIO_DOLAR), '$99,999') || ' PESOS'
    END AS "USD convertido",
    NVL(totalstock, 0) AS "Stock",
    CASE
        WHEN totalstock IS NULL THEN 'Sin datos'
        WHEN totalstock < &UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
        WHEN totalstock BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN '¡Reabastecer pronto!'
        WHEN totalstock > &UMBRAL_ALTO THEN 'OK'
    END AS "Alerta Stock",
    CASE
        WHEN totalstock > 80 THEN TO_CHAR(vunitario - ROUND(vunitario * 0.10), '$99,999')
        ELSE TO_CHAR(0, '$99,999')
    END AS "Precio Oferta",
    TO_CHAR(vunitario, '$99,999') AS "Precio Normal"
FROM producto
WHERE UPPER(descripcion) LIKE '%ZAPATO%'
  AND UPPER(procedencia) = 'I'
ORDER BY codproducto DESC;

-- Limpiar variables de sustitución
UNDEFINE TIPOCAMBIO_DOLAR
UNDEFINE UMBRAL_BAJO
UNDEFINE UMBRAL_ALTO


-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================