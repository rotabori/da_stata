*PROYECTO DATA ANALISIS
*MULTIVARIADO_PRELIMINARES.DO
*FECHA: 20261214 (CREADO: 20190526; REVISIONES: 20200407, 20261013)
*ACOMPAÑA A: text\multivariado_preliminares.tex (notación, funciones, variable aleatoria, tendencia central, dispersión, posición, correlación)

    clear
    #delimit ;

*********************************************************************;
*1. LIMPIAR;

    /* BORRAR GRÁFICOS EN MEMORIA */
    graph drop _all;
    /* BORRAR DATOS EN MEMORIA */
    clear;
    /* SEMILLA PARA QUE LOS RESULTADOS SE PUEDAN REPRODUCIR */
    set seed 20261214;

*********************************************************************;
*2. NOTACIÓN: SUBÍNDICE, SUMATORIA, INTERVALOS;

*2.1 LISTA DE VALORES w1, w2, ..., w8;
    /* INPUT NO FUNCIONA CON #DELIMIT ; */
    #delimit cr
    /* ESCRIBIR LA LISTA */
    input w
    7
    11
    11
    8
    12
    7
    6
    6
    end
    /* VOLVER A #DELIMIT ; */
    #delimit ;
        label var w "w";

*2.2 SUBÍNDICE;
    /* EL SUBÍNDICE i ES LA POSICIÓN EN LA LISTA */
    generate i = _n;
        label var i "Subíndice (i)";
    /* VER i Y w(i) */
    list i w;

*2.3 SUMATORIA;
    /* SUMA ACUMULADA: w1, w1+w2, w1+w2+w3, ... */
    generate w_acum = sum(w);
        label var w_acum "Suma acumulada de w";
    /* VER LA SUMA ACUMULADA */
    list i w w_acum;
    /* SUMATORIA DE i = 1 A 8 */
    tabstat w, statistics(sum);

*2.4 INTERVALOS;
    /* ABIERTO (6,11): 6 < w < 11 */
    count if w > 6 & w < 11;
    /* CERRADO [6,11]: 6 <= w <= 11 */
    count if w >= 6 & w <= 11;
    /* CERRADO-ABIERTO [6,11): 6 <= w < 11 */
    count if w >= 6 & w < 11;
    /* ABIERTO-CERRADO (6,11]: 6 < w <= 11 */
    count if w > 6 & w <= 11;

*********************************************************************;
*3. FUNCIONES;

*3.1 FUNCIÓN LINEAL;
    /* y = x, CON EJES EN 0 */
    twoway function y = x, range(-7 7) yline(0) xline(0) xsize(5) ysize(5) name(f_lineal, replace);
    /* y = 0.5x, MENOR PENDIENTE */
    twoway function y = 0.5*x, range(-7 7) yline(0) xline(0) xsize(5) ysize(5) name(f_lineal05, replace);

*3.2 FUNCIÓN LOGARITMO;
    /* log2(8) = 3 PORQUE 2^3 = 8 */
    display ln(8)/ln(2);
    /* COMPROBAR: 2^3 */
    display 2^3;
    /* LOGARITMO BASE 10 */
    twoway function y = log10(x), range(0.1 7) yline(0) xline(0) name(f_log10, replace);

*3.3 FUNCIÓN LOGARITMO NATURAL;
    /* EL NÚMERO e */
    display exp(1);
    /* LOGARITMO NATURAL */
    twoway function y = ln(x), range(0.1 7) yline(0) xline(0) name(f_ln, replace);
    /* LOS DOS LOGARITMOS EN UN GRÁFICO */
    twoway
        (function y = ln(x), range(0.1 7))
        (function y = log10(x), range(0.1 7))
        ,
        yline(0) xline(0)
        legend(order(1 "Ln" 2 "Log 10") position(6) rows(1))
        name(f_logs, replace)
        ;
    /* LOGARITMO NATURAL DE LA LISTA w */
    generate w_ln = ln(w);
        label var w_ln "w (Ln)";
    /* VER w Y SU LOGARITMO */
    list w w_ln;

*********************************************************************;
*4. VARIABLE ALEATORIA;

    /* BORRAR LA LISTA */
    clear;
    /* 500 EMPLEADOS DE UNA EMPRESA */
    set obs 500;
    /* IDENTIFICADOR DEL EMPLEADO */
    generate id = _n;
        label var id "Empleado (Id)";

*4.1 CONTINUA (SOLO POSITIVA): SALARIO;
    /* SALARIO MENSUAL (COP), MEDIANA CERCA DE 3.3 MILLONES */
    generate salario = round(exp(rnormal(15,0.4)), 1000);
        label var salario "Salario mensual ($ COP)";
    /* DISTRIBUCIÓN DEL SALARIO */
    histogram salario, name(h_salario, replace);
    /* LOGARITMO NATURAL DEL SALARIO */
    generate salario_ln = ln(salario);
        label var salario_ln "Salario mensual ($ COP) (Ln)";
    /* DISTRIBUCIÓN DEL LOGARITMO: MÁS SIMÉTRICA */
    histogram salario_ln, name(h_salario_ln, replace);

*4.2 DISCRETA: NÚMERO DE HIJOS;
    /* NÚMERO DE HIJOS (0, 1, 2, ...) */
    generate hijos = rpoisson(1.2);
        label var hijos "Hijos (Número)";
    /* FRECUENCIAS */
    tabulate hijos;
    /* UNA BARRA POR VALOR */
    histogram hijos, discrete name(h_hijos, replace);

*4.3 CONSTANTE: NO HAY NADA QUE DECIR;
    /* TODOS TIENEN EL MISMO VALOR */
    generate constante = 1;
        label var constante "Constante";
    /* DESVIACIÓN ESTÁNDAR = 0: NO VARÍA */
    summarize salario hijos constante;

*********************************************************************;
*5. ORGANIZACIÓN DE LOS DATOS;

    /* MATRIZ X DE n FILAS (UNIDADES) Y k COLUMNAS (VARIABLES) */
    display "n = " _N "   k = " c(k);
    /* PRIMERAS FILAS DE LA MATRIZ */
    list in 1/5;
    /* MUCHAS UNIDADES EN UN SOLO MOMENTO: CORTE TRANSVERSAL */
    describe;

*********************************************************************;
*6. MEDIDAS DE TENDENCIA CENTRAL;

    /* BORRAR LOS DATOS DE EMPLEADOS */
    clear;
    /* INPUT NO FUNCIONA CON #DELIMIT ; */
    #delimit cr
    /* x Y y DE LA PRESENTACIÓN, PESO PARA PROMEDIO PONDERADO, LISTAS A Y B DE LA MEDIANA */
    input x y peso a b
    7  15 1 11  1
    11 20 2 11  4
    11 23 1 16  8
    8  17 1 17  8
    12 25 2 25 10
    7  13 1  . 16
    6  12 1  . 16
    6  14 1  . 19
    end
    /* VOLVER A #DELIMIT ; */
    #delimit ;
        label var x    "x";
        label var y    "y";
        label var peso "Peso (w)";
        label var a    "Lista A";
        label var b    "Lista B";

*6.1 PROMEDIO;
    /* PROMEDIO CON STATA */
    summarize x;
    /* SUMA DE x */
    tabstat x, statistics(sum n);
    /* PROMEDIO A MANO: 68 / 8 = 8.5 */
    display 68/8;

*6.2 PROMEDIO PONDERADO;
    /* PESO POR VALOR */
    generate peso_x = peso*x;
        label var peso_x "Peso x x";
    /* SUMA DE PESO*x Y SUMA DE PESOS */
    tabstat peso_x peso, statistics(sum);
    /* PROMEDIO PONDERADO CON STATA */
    summarize x [aweight = peso];

*6.3 MEDIANA;
    /* MEDIANA DE x */
    tabstat x, statistics(p50);
    /* LISTA A (5 VALORES): EL DE LA MITAD = 16 */
    /* LISTA B (8 VALORES): PROMEDIO DEL 4o Y 5o = (8 + 10)/2 = 9 */
    tabstat a b, statistics(n p50);

*6.4 MODA;
    /* FRECUENCIA DE CADA VALOR */
    tabulate x;
    /* 6, 7 Y 11 SE REPITEN DOS VECES: LA MODA NO ES ÚNICA */
    egen moda_min = mode(x), minmode;
        label var moda_min "Moda (menor)";
    /* LA MODA MÁS GRANDE */
    egen moda_max = mode(x), maxmode;
        label var moda_max "Moda (mayor)";
    /* VER LAS DOS */
    list moda_min moda_max in 1;

*********************************************************************;
*7. MEDIDAS DE DISPERSIÓN;

*7.1 SUMA DE DESVIACIONES;
    /* DESVIACIÓN DEL PROMEDIO: d = x - 8.5 */
    generate d = x - 8.5;
        label var d "Desviación (d)";
    /* LA SUMA DE LAS DESVIACIONES ES 0 */
    tabstat d, statistics(sum);

*7.2 DESVIACIÓN ESTÁNDAR Y VARIANZA;
    /* DESVIACIÓN AL CUADRADO */
    generate d2 = d^2;
        label var d2 "Desviación al cuadrado (d^2)";
    /* SUMA DE d^2 */
    tabstat d2, statistics(sum);
    /* VARIANZA DIVIDIENDO POR n = 8 */
    display 42/8;
    /* DESVIACIÓN ESTÁNDAR DIVIDIENDO POR n */
    display sqrt(42/8);
    /* STATA DIVIDE POR n - 1 = 7 (MUESTRA) */
    tabstat x, statistics(var sd);
    /* COMPROBAR: DIVIDIENDO POR n - 1 */
    display sqrt(42/7);
    /* COEFICIENTE DE VARIACIÓN = sd / PROMEDIO */
    tabstat x, statistics(cv);

*7.3 RANGO Y RANGO MEDIO;
    /* MÍNIMO, MÁXIMO Y RANGO */
    tabstat x, statistics(min max range);
    /* RANGO MEDIO = (MÍNIMO + MÁXIMO) / 2 */
    display (6 + 12)/2;

*********************************************************************;
*8. MEDIDAS DE POSICIÓN Y ESTANDARIZACIÓN;

*8.1 CUARTILES Y PERCENTILES;
    /* Q1, Q2 (MEDIANA), Q3 Y RANGO INTERCUARTIL */
    tabstat x, statistics(p25 p50 p75 iqr);
    /* PERCENTILES Y OTRAS MEDIDAS */
    summarize x, detail;

*8.2 PUNTAJE z;
    /* z = (x - PROMEDIO) / DESVIACIÓN ESTÁNDAR (STATA USA n - 1) */
    generate z = (x - 8.5)/sqrt(42/7);
        label var z "x estandarizada (z)";
    /* LO MISMO CON STATA */
    egen z_stata = std(x);
        label var z_stata "x estandarizada (z, Stata)";
    /* COMPARAR */
    list x z z_stata;
    /* z TIENE PROMEDIO 0 Y DESVIACIÓN ESTÁNDAR 1 */
    summarize z;

*********************************************************************;
*9. COVARIANZA Y CORRELACIÓN;

*9.1 DATOS BIVARIADOS;
    /* PARES (x, y) */
    list x y;
    /* GRÁFICO DE DISPERSIÓN */
    twoway scatter y x, name(dispersion, replace);

*9.2 COVARIANZA;
    /* DESVIACIÓN DE y: PROMEDIO DE y = 17.375 */
    summarize y;
    /* DESVIACIÓN DE y */
    generate d_y = y - 17.375;
        label var d_y "Desviación de y";
    /* PRODUCTO DE DESVIACIONES */
    generate d_xy = d*d_y;
        label var d_xy "Producto de desviaciones (x, y)";
    /* SUMA DEL PRODUCTO */
    tabstat d_xy, statistics(sum);
    /* COVARIANZA CON STATA (DIVIDE POR n - 1) */
    correlate x y, covariance;

*9.3 CORRELACIÓN;
    /* CORRELACIÓN DE PEARSON */
    correlate x y;
    /* NO CAMBIA CON UNA TRANSFORMACIÓN LINEAL DE x */
    generate x_lineal = 2*x + 10;
        label var x_lineal "2x + 10";
    /* MISMA CORRELACIÓN */
    correlate x_lineal y;

*********************************************************************;

    #delimit cr
