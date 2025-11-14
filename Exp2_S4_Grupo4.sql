-- Caso 1: Listado de Trabajadores

/* trabajadores cuyo sueldos base esté entre
un margen de $650.000 y $3.000.000 */

SELECT 
    UPPER(
          TRIM(
            REPLACE(
                NVL(t.nombre, '') || ' ' || 
                NVL(t.appaterno, '') || ' ' || 
                NVL(t.apmaterno, ''),
                '  ', ' '
            )
        )
    ) AS "Nombre Completo Trabajador",
    TRIM(TO_CHAR(t.numrut,'99G999G999'))|| '-' || t.dvrut AS "RUT Trabajador",
    tt.desc_categoria AS "Tipo Trabajador",
    UPPER(cc.nombre_ciudad) AS "Ciudad Trabajador",
    TO_CHAR(t.sueldo_base, 'L999G999G999') AS "Sueldo Base"
FROM trabajador t
INNER JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
INNER JOIN comuna_ciudad cc ON t.id_ciudad = cc.id_ciudad
WHERE
    t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY
    cc.nombre_ciudad DESC,
    t.sueldo_base ASC;

-- Caso 2: Listado Cajeros
/*
un registro bitácora por trabajador que haya vendido tickets, se tendrá que listar a todos los trabajadores que tengan rol de CAJERO:
• Cantidad de tickets vendidos
• Total vendido entre los tickets
• Comisión total que estos tengan.
• Nombre de la comuna del trabajador
Es importante destacar que Conciertos Chile solo requiere información de la suma de los montos de los tickets sea superior a $50.000.
*/

SELECT
    TRIM(TO_CHAR(t.numrut,'99G999G999')) || '-' || t.dvrut AS "Rut Trabajador",
    TRIM(
        REPLACE(
            NVL(INITCAP(t.nombre), '') || ' ' || 
            NVL(UPPER(t.appaterno), ''),
            '  ', ' '
        )
    ) AS "Nombre Completo Trabajador",
    COUNT(tc.nro_ticket) AS "Total Tickets",
    TO_CHAR(SUM(tc.monto_ticket), 'L999G999G999') AS "Total Vendido",
    TO_CHAR(SUM(ct.valor_comision),'L999G999G999')AS "Comision Total",
    tt.desc_categoria AS "Tipo Trabajador",
    UPPER(cc.nombre_ciudad) AS "Ciudad Trabajador"
FROM trabajador t
    INNER JOIN tickets_concierto tc ON t.numrut = tc.numrut_t
    INNER JOIN comisiones_ticket ct ON tc.nro_ticket = ct.nro_ticket
    INNER JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
    INNER JOIN comuna_ciudad cc ON t.id_ciudad = cc.id_ciudad
WHERE
    UPPER(tt.desc_categoria) = 'CAJERO'
GROUP BY
    t.numrut,
    t.dvrut,
    t.nombre,
    t.appaterno,
    t.apmaterno,
    tt.desc_categoria,
    cc.nombre_ciudad
HAVING
    SUM(tc.monto_ticket) > 50000
ORDER BY 
    SUM(tc.monto_ticket) DESC;

--Caso 3: Listado de Bonificaciones

/*
Calculo de bonos por antigëdad y Fonasa. 
Muestra solo el estado civil vigente y cuenta las cargas familiares.
Ordena por RUT ascendente. 
*/

SELECT
TRIM(TO_CHAR(t.numrut,'99G999G999')) || '-' || t.dvrut AS "RUT trabajador",
INITCAP(
          TRIM(
            REPLACE(
                NVL(t.nombre, '') || ' ' || 
                NVL(t.appaterno, ''),
                '  ', ' '
            )
        )
    ) AS "Trabajador Nombre",
EXTRACT(YEAR FROM t.fecing) AS "Año Ingreso",
ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) AS "Años Antigüedad",
COUNT(af.numrut_carga) AS "Num.Cargas Familiares",
INITCAP(i.nombre_isapre) AS "Nombre Isapre",  
TO_CHAR(t.sueldo_base, 'L999G999G999') AS "Sueldo Base",
TO_CHAR(CASE
WHEN (i.nombre_isapre) = 'FONASA' THEN t.sueldo_base * 0.01
ELSE 0
END, 'L999G999G999') AS "Bono Fonasa",
TO_CHAR(CASE 
        WHEN ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) <= 10 THEN t.sueldo_base * 0.10
        ELSE t.sueldo_base * 0.15
    END, 'L999G999G999') AS "Bono Antigüedad",
INITCAP(a.nombre_afp) AS "Nombre AFP",
UPPER(ec.desc_estcivil) AS "Estado Civil"
FROM trabajador t
LEFT JOIN asignacion_familiar af ON t.numrut = af.numrut_t
INNER JOIN afp a ON t.cod_afp = a.cod_afp
INNER JOIN isapre i ON t.cod_isapre = i.cod_isapre
INNER JOIN est_civil ec_hist ON t.numrut = ec_hist.numrut_t
INNER JOIN estado_civil ec ON ec_hist.id_estcivil_est = ec.id_estcivil
WHERE (ec_hist.fecter_estcivil IS NULL OR ec_hist.fecter_estcivil > SYSDATE)
GROUP BY
    t.numrut,
    t.dvrut,
    t.nombre,
    t.appaterno,
    t.fecing,
    i.nombre_isapre,
    t.sueldo_base,
    a.nombre_afp,
    ec.desc_estcivil
ORDER BY t.numrut ASC;



