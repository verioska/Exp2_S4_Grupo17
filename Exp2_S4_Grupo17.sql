--Caso 1
SELECT 
    T.NOMBRE || ' ' || T.APPATERNO || ' ' || T.APMATERNO AS NOMBRE_COMPLETO,
     REGEXP_REPLACE(TO_CHAR(T.NUMRUT), '(\d{1,2})(\d{3})(\d{3})', '\1.\2.\3')
    || '-' || T.DVRUT AS RUT,
    TT.DESC_CATEGORIA AS TIPO_TRABAJADOR,
    C.NOMBRE_CIUDAD AS CIUDAD,
     '$' || TO_CHAR(T.SUELDO_BASE, 'FM999G999G999') AS SUELDO_BASE
FROM 
    TRABAJADOR T
    JOIN TIPO_TRABAJADOR TT
        ON T.ID_CATEGORIA_T = TT.ID_CATEGORIA
    LEFT JOIN COMUNA_CIUDAD C
        ON T.ID_CIUDAD = C.ID_CIUDAD
WHERE 
    T.SUELDO_BASE BETWEEN 650000 AND 3000000
ORDER BY 
    NOMBRE_COMPLETO;




--Caso 2 
SELECT
    REGEXP_REPLACE(TO_CHAR(T.NUMRUT), '(\d{1,2})(\d{3})(\d{3})', '\1.\2.\3')
        || '-' || T.DVRUT AS RUT_TRABAJADOR,

    T.NOMBRE || ' ' || T.APPATERNO || ' ' || T.APMATERNO AS NOMBRE_TRABAJADOR,

    COUNT(TC.NRO_TICKET) AS TOTAL_TICKETS,

    SUM(TC.MONTO_TICKET) AS TOTAL_VENDIDO,

    SUM(CT.VALOR_COMISION) AS COMISION_TOTAL,

    TT.DESC_CATEGORIA AS TIPO_TRABAJADOR,

    C.NOMBRE_CIUDAD AS CIUDAD_TRABAJADOR

FROM TRABAJADOR T
JOIN TIPO_TRABAJADOR TT 
    ON T.ID_CATEGORIA_T = TT.ID_CATEGORIA
JOIN COMUNA_CIUDAD C 
    ON T.ID_CIUDAD = C.ID_CIUDAD
JOIN TICKETS_CONCIERTO TC 
    ON T.NUMRUT = TC.NUMRUT_T
LEFT JOIN COMISIONES_TICKET CT
    ON TC.NRO_TICKET = CT.NRO_TICKET

WHERE 
    TT.DESC_CATEGORIA = 'CAJERO'
GROUP BY
    T.NUMRUT, T.DVRUT,
    T.NOMBRE, T.APPATERNO, T.APMATERNO,
    TT.DESC_CATEGORIA,
    C.NOMBRE_CIUDAD
HAVING
    SUM(TC.MONTO_TICKET) > 50000
ORDER BY TOTAL_VENDIDO DESC;


--Caso 3

SELECT
      REGEXP_REPLACE(TO_CHAR(T.NUMRUT), '(\d{1,2})(\d{3})(\d{3})', '\1.\2.\3')
    || '-' || T.DVRUT AS RUT_trabajador,

    INITCAP(t.appaterno || ' ' || t.apmaterno || ' ' || t.nombre) AS nombre_trabajador,

    EXTRACT(YEAR FROM t.fecing) AS anio_ingreso,

    FLOOR(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) AS anios_antiguedad,

    (SELECT COUNT(*) 
     FROM asignacion_familiar af
     WHERE af.numrut_t = t.numrut) AS num_cargas_familiares,

    i.nombre_isapre,

    '$' || TO_CHAR(t.sueldo_base, 'FM999G999G999') AS sueldo_base,

    CASE 
        WHEN i.nombre_isapre = 'FONASA' THEN 'FONASA'
        ELSE 'ISAPRE'
    END AS sistema_salud,

    CASE 
        WHEN FLOOR(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) <= 10 
            THEN ROUND(t.sueldo_base * 0.10)
        ELSE 
            ROUND(t.sueldo_base * 0.15)
    END AS bono_antiguedad,


    CASE 
        WHEN i.nombre_isapre = 'FONASA'
            THEN ROUND(t.sueldo_base * 0.01)
        ELSE 
            0
    END AS bono_fonasa,

    a.nombre_afp,

    ec.id_estcivil_est AS estado_civil

FROM trabajador t
JOIN isapre i
    ON i.cod_isapre = t.cod_isapre

JOIN afp a
    ON a.cod_afp = t.cod_afp

JOIN est_civil ec
    ON ec.numrut_t = t.numrut

WHERE 
    (ec.fecter_estcivil IS NULL 
     OR ec.fecter_estcivil > SYSDATE)

ORDER BY
    nombre_trabajador;


