*PROYECTO DATA ANALISIS
*MULTIVARIADO_PROBABILIDAD.DO
*FECHA: 20261214 (TOMADO DE MULTIVARIADO_PRELIMINARES.DO; CREADO: 20190526; REVISIONES: 20200407, 20261013)
*ACOMPAÑA A: text\multivariado_probabilidad.tex (12 distribuciones de probabilidad y distribución muestral)
*CADA DISTRIBUCIÓN: (a) FDP Y FDA, (b) EJEMPLO DEL .TEX, (c) SIMULACIÓN VS TEORÍA

    clear
    #delimit ;

*********************************************************************;
*1. LIMPIAR;

    /* BORRAR DATOS, GRÁFICOS Y RESULTADOS */
    clear all;

*********************************************************************;
*2. DISTRIBUCIÓN UNIFORME;

*2.1 DISCRETA: UN DADO U{1,...,6};
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* SEIS VALORES */
    set obs 6;
    /* VALORES 1 A 6 */
    generate x = _n;
        label var x "Dado (x)";
    /* FDP: f(x) = 1/6 */
    generate x_fdp = 1/6;
        label var x_fdp "f(x)";
    /* FDA: F(x) = SUMA ACUMULADA DE f(x) */
    generate x_fda = sum(x_fdp);
        label var x_fda "F(x)";
    /* GRÁFICO FDP */
    twoway dropline x_fdp x, name(unif_d_fdp, replace);
    /* GRÁFICO FDA (ESCALERA) */
    twoway line x_fda x, connect(stairstep) name(unif_d_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine unif_d_fdp unif_d_fda, cols(1) name(unif_d, replace);
    /* E[X] = 3.5 */
    summarize x;
    /* Var[X] = (6^2 - 1)/12 = 35/12 */
    display (6^2 - 1)/12;

*2.2 DISCRETA: SIMULACIÓN DEL DADO;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 OBSERVACIONES */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* ENTEROS 1 A 6 CON EL MISMO PESO */
    generate dado = runiformint(1,6);
        label var dado "Dado";
    /* UNA BARRA POR VALOR */
    histogram dado, discrete name(h_dado, replace);
    /* PROMEDIO CERCA DE 3.5 */
    summarize dado;

*2.3 CONTINUA: ESPERA DEL BUS U(0,15);
    #delimit ;
    /* FDP: f(x) = 1/15 */
    twoway function y = 1/15, range(0 15) name(unif_c_fdp, replace);
    /* FDA: F(x) = x/15 */
    twoway function y = x/15, range(0 15) name(unif_c_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine unif_c_fdp unif_c_fda, cols(1) name(unif_c, replace);
    /* ESPERA ESPERADA: 15/2 = 7.5 */
    display 15/2;
    /* ESPERAR MÁS DE 10 MINUTOS: 1 - 10/15 */
    display 1 - 10/15;
    /* DESVIACIÓN ESTÁNDAR: 15/RAIZ(12) */
    display 15/sqrt(12);

*2.4 CONTINUA: SIMULACIÓN U(0,1);
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 OBSERVACIONES */
    set obs 1000;
    /* SEMILLA: LOS MISMOS NÚMEROS CADA VEZ */
    set seed 123456;
    /* U(0,1), LÍMITES POR DEFECTO */
    generate u1 = runiform();
        label var u1 "u1 = U(0,1)";
    /* ESTADÍSTICAS */
    summarize u1;
    /* HISTOGRAMA */
    histogram u1, name(h_u1, replace);
    /* MISMA SEMILLA */
    set seed 123456;
    /* U(0,1), LÍMITES EXPLÍCITOS */
    generate u2 = runiform(0,1);
        label var u2 "u2 = U(0,1)";
    /* MISMA SEMILLA, MISMOS NÚMEROS: UNA LÍNEA RECTA */
    scatter u1 u2, name(s_u1u2, replace);

*2.5 CONTINUA: SIMULACIÓN U(1,5);
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 OBSERVACIONES */
    set obs 1000;
    /* MISMA SEMILLA */
    set seed 123456;
    /* U(1,5) CON runiform(a,b) */
    generate u3 = runiform(1,5);
        label var u3 "u3 = U(1,5)";
    /* MISMA SEMILLA */
    set seed 123456;
    /* U(a,b) A MANO: (b - a)*U(0,1) + a = (5 - 1)*U(0,1) + 1 */
    generate u3a = (5 - 1)*runiform() + 1;
        label var u3a "u3a = U(1,5)";
    /* ESTADÍSTICAS: SON IGUALES */
    summarize u3 u3a;
    /* HISTOGRAMA */
    histogram u3, name(h_u3, replace);

*********************************************************************;
*3. DISTRIBUCIÓN BERNOULLI;

*3.1 FDP: COMPRA (1) O NO COMPRA (0), p = 0.3;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* DOS VALORES */
    set obs 2;
    /* VALORES 0 Y 1 */
    generate x = _n - 1;
        label var x "Compra (x)";
    /* FDP: f(0) = 0.7, f(1) = 0.3 */
    generate x_fdp = binomialp(1, x, 0.3);
        label var x_fdp "f(x)";
    /* VER LA FDP */
    list x x_fdp;
    /* GRÁFICO FDP */
    twoway dropline x_fdp x, xlabel(0 1) name(bern_fdp, replace);

*3.2 EJEMPLO;
    #delimit ;
    /* Var[X] = p(1 - p) */
    display 0.3*0.7;
    /* DESVIACIÓN ESTÁNDAR */
    display sqrt(0.3*0.7);
    /* COCIENTE p/q */
    display 0.3/0.7;

*3.3 SIMULACIÓN DESDE LA UNIFORME;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 LLAMADAS */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* U(0,1) */
    generate u = runiform();
    /* COMPRA SI U <= 0.3 */
    generate compra = (u <= 0.3);
        label var compra "Compra (No-Sí)";
    /* PROPORCIÓN DE COMPRAS CERCA DE 0.3 */
    tabulate compra;

*********************************************************************;
*4. DISTRIBUCIÓN BINOMIAL;

*4.1 FDP Y FDA: n = 10 LLAMADAS, p = 0.3;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* k = 0, 1, ..., 10 */
    set obs 11;
    /* NÚMERO DE COMPRAS */
    generate k = _n - 1;
        label var k "Compras (k)";
    /* FDP: P(X = k) */
    generate k_fdp = binomialp(10, k, 0.3);
        label var k_fdp "f(k)";
    /* FDA: P(X <= k) */
    generate k_fda = binomial(10, k, 0.3);
        label var k_fda "F(k)";
    /* GRÁFICO FDP */
    twoway dropline k_fdp k, name(bin_fdp, replace);
    /* GRÁFICO FDA */
    twoway line k_fda k, connect(stairstep) name(bin_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine bin_fdp bin_fda, cols(1) name(bin, replace);

*4.2 EJEMPLO;
    #delimit ;
    /* EXACTAMENTE 3 COMPRAS: 0.267 */
    display binomialp(10, 3, 0.3);
    /* AL MENOS UNA COMPRA: 1 - P(X = 0) = 0.972 */
    display 1 - binomialp(10, 0, 0.3);
    /* E[X] = np = 3 */
    display 10*0.3;
    /* Var[X] = np(1 - p) = 2.1 */
    display 10*0.3*0.7;
    /* TIRADOR: DOS ACIERTOS EN TRES TIROS, Bin(3, 0.7) = 0.441 */
    display binomialp(3, 2, 0.7);

*4.3 SIMULACIÓN;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 ASESORES, CADA UNO HACE 10 LLAMADAS */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* COMPRAS EN 10 LLAMADAS */
    generate compras = rbinomial(10, 0.3);
        label var compras "Compras en 10 llamadas";
    /* PROMEDIO CERCA DE 3 Y VARIANZA CERCA DE 2.1 */
    tabstat compras, statistics(mean var);
    /* UNA BARRA POR VALOR */
    histogram compras, discrete name(h_bin, replace);

*4.4 FORMA SEGÚN p (n = 60);
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* k = 0, 1, ..., 60 */
    set obs 61;
    /* NÚMERO DE ÉXITOS */
    generate k = _n - 1;
        label var k "Éxitos (k)";
    /* p = 0.25 */
    generate binomial_p025 = binomialp(60, k, 0.25);
        label var binomial_p025 "p = 0.25";
    /* p = 0.50 */
    generate binomial_p050 = binomialp(60, k, 0.50);
        label var binomial_p050 "p = 0.50";
    /* p = 0.75 */
    generate binomial_p075 = binomialp(60, k, 0.75);
        label var binomial_p075 "p = 0.75";
    /* FDP; LÍNEAS EN E[X] = np = 15, 30, 45 */
    twoway connected binomial_p* k, xline(15 30 45) name(bin_p, replace);

*********************************************************************;
*5. DISTRIBUCIÓN GEOMÉTRICA;

*5.1 FDP Y FDA: LLAMADAS HASTA LA PRIMERA COMPRA, p = 0.3;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* k = 1, 2, ..., 20 */
    set obs 20;
    /* LLAMADA DE LA PRIMERA COMPRA */
    generate k = _n;
        label var k "Llamadas (k)";
    /* FDP: (1 - p)^(k-1) p */
    generate k_fdp = (1 - 0.3)^(k - 1)*0.3;
        label var k_fdp "f(k)";
    /* FDA: 1 - (1 - p)^k */
    generate k_fda = 1 - (1 - 0.3)^k;
        label var k_fda "F(k)";
    /* GRÁFICO FDP */
    twoway dropline k_fdp k, name(geom_fdp, replace);
    /* GRÁFICO FDA */
    twoway line k_fda k, connect(stairstep) name(geom_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine geom_fdp geom_fda, cols(1) name(geom, replace);

*5.2 EJEMPLO;
    #delimit ;
    /* PRIMERA COMPRA EN LA TERCERA LLAMADA: 0.147 */
    display 0.7^2*0.3;
    /* MÁS DE 5 LLAMADAS: 0.168 */
    display 0.7^5;
    /* LLAMADAS ESPERADAS: 1/p = 3.33 */
    display 1/0.3;

*5.3 SIMULACIÓN;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 ASESORES */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* FRACASOS ANTES DE LA PRIMERA COMPRA + 1 = LLAMADAS */
    generate llamadas = rnbinomial(1, 0.3) + 1;
        label var llamadas "Llamadas hasta la primera compra";
    /* PROMEDIO CERCA DE 3.33 */
    summarize llamadas;
    /* UNA BARRA POR VALOR */
    histogram llamadas, discrete name(h_geom, replace);

*********************************************************************;
*6. DISTRIBUCIÓN EXPONENCIAL;
*EN STATA EL PARÁMETRO ES LA MEDIA 1/LAMBDA: LAMBDA = 2 -> 0.5;

*6.1 FDP Y FDA: TIEMPO ENTRE LLAMADAS, LAMBDA = 2 POR MINUTO;
    #delimit ;
    /* FDP */
    twoway function y = exponentialden(0.5, x), range(0 3) name(exp_fdp, replace);
    /* FDA */
    twoway function y = exponential(0.5, x), range(0 3) name(exp_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine exp_fdp exp_fda, cols(1) name(expo, replace);

*6.2 EJEMPLO;
    #delimit ;
    /* TIEMPO ESPERADO: 1/2 = 0.5 MINUTOS */
    display 1/2;
    /* MÁS DE UN MINUTO SIN LLAMADAS: 0.135 */
    display exponentialtail(0.5, 1);
    /* SIGUIENTE LLAMADA EN MENOS DE 15 SEGUNDOS: 0.393 */
    display exponential(0.5, 0.25);

*6.3 SIMULACIÓN VS TEORÍA;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 TIEMPOS ENTRE LLAMADAS */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* TIEMPOS EXPONENCIALES */
    generate t = rexponential(0.5);
        label var t "Minutos entre llamadas";
    /* PROMEDIO CERCA DE 0.5 */
    summarize t;
    /* HISTOGRAMA CON LA FDP TEÓRICA */
    twoway
        (histogram t, density)
        (function y = exponentialden(0.5, x), range(0 3))
        ,
        legend(order(1 "Simulación" 2 "Teoría") position(6) rows(1))
        name(exp_sim, replace)
        ;

*********************************************************************;
*7. DISTRIBUCIÓN POISSON;

*7.1 FDP Y FDA: LLAMADAS EN UN MINUTO, LAMBDA = 2;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* k = 0, 1, ..., 10 */
    set obs 11;
    /* NÚMERO DE LLAMADAS */
    generate k = _n - 1;
        label var k "Llamadas (k)";
    /* FDP: P(N = k) */
    generate k_fdp = poissonp(2, k);
        label var k_fdp "f(k)";
    /* FDA: P(N <= k) */
    generate k_fda = poisson(2, k);
        label var k_fda "F(k)";
    /* GRÁFICO FDP */
    twoway dropline k_fdp k, name(pois_fdp, replace);
    /* GRÁFICO FDA */
    twoway line k_fda k, connect(stairstep) name(pois_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine pois_fdp pois_fda, cols(1) name(pois, replace);

*7.2 EJEMPLO;
    #delimit ;
    /* NINGUNA LLAMADA: 0.135, IGUAL A P(T > 1) DE LA EXPONENCIAL */
    display poissonp(2, 0);
    /* EXACTAMENTE 3 LLAMADAS: 0.180 */
    display poissonp(2, 3);
    /* A LO SUMO 2 LLAMADAS: 0.677 */
    display poisson(2, 2);

*7.3 SIMULACIÓN;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 MINUTOS */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* LLAMADAS POR MINUTO */
    generate llamadas = rpoisson(2);
        label var llamadas "Llamadas en un minuto";
    /* PROMEDIO Y VARIANZA CERCA DE 2 */
    tabstat llamadas, statistics(mean var);
    /* UNA BARRA POR VALOR */
    histogram llamadas, discrete name(h_pois, replace);

*7.4 DE LA POISSON A LA NORMAL: LAMBDA = 120 POR HORA;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* k = 80, ..., 160 */
    set obs 81;
    /* LLAMADAS EN UNA HORA */
    generate k = 79 + _n;
        label var k "Llamadas en una hora (k)";
    /* FDP POISSON(120) */
    generate k_pois = poissonp(120, k);
        label var k_pois "Poisson(120)";
    /* FDP NORMAL(120, 120) */
    generate k_norm = normalden(k, 120, sqrt(120));
        label var k_norm "N(120, 120)";
    /* LAS DOS CASI IGUALES */
    twoway
        (dropline k_pois k)
        (line k_norm k)
        ,
        legend(order(1 "Poisson" 2 "Normal") position(6) rows(1))
        name(pois_norm, replace)
        ;
    /* MÁS DE 140 LLAMADAS CON LA POISSON: 0.0331 */
    display poissontail(120, 141);
    /* MÁS DE 140 LLAMADAS CON LA NORMAL: 0.0306 */
    display 1 - normal((140.5 - 120)/sqrt(120));

*********************************************************************;
*8. DISTRIBUCIÓN NORMAL;

*8.1 FDP Y FDA: LLAMADAS POR HORA N(120, 120);
    #delimit ;
    /* FDP */
    twoway function y = normalden(x, 120, sqrt(120)), range(80 160) name(norm_fdp, replace);
    /* FDA */
    twoway function y = normal((x - 120)/sqrt(120)), range(80 160) name(norm_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine norm_fdp norm_fda, cols(1) name(norm, replace);

*8.2 EJEMPLO;
    #delimit ;
    /* z = (140.5 - 120)/RAIZ(120) = 1.87 */
    display (140.5 - 120)/sqrt(120);
    /* P(Z > 1.87) = 0.031 */
    display 1 - normal(1.87);
    /* z DEL 99% = 2.33 */
    display invnormal(0.99);
    /* CAPACIDAD PARA EL 99% DE LAS HORAS: 146 */
    display 120 + invnormal(0.99)*sqrt(120);

*8.3 SIMULACIÓN N(0,1);
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 OBSERVACIONES */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* N(0,1), PARÁMETROS POR DEFECTO */
    generate n1 = rnormal();
        label var n1 "n1 = N(0,1)";
    /* MISMA SEMILLA */
    set seed 123456;
    /* N(0,1), PARÁMETROS EXPLÍCITOS */
    generate n2 = rnormal(0,1);
        label var n2 "n2 = N(0,1), igual a n1";
    /* MISMA SEMILLA, MISMOS NÚMEROS: UNA LÍNEA RECTA */
    scatter n1 n2, name(s_n1n2, replace);
    /* NUEVA SEMILLA */
    set seed 654321;
    /* N(0,1), OTROS NÚMEROS */
    generate n3 = rnormal(0,1);
        label var n3 "n3 = N(0,1)";
    /* OTRA SEMILLA: SIN RELACIÓN */
    scatter n1 n3, name(s_n1n3, replace);
    /* HISTOGRAMA CON LA FDP TEÓRICA */
    twoway
        (histogram n3, density)
        (function y = normalden(x), range(-4 4))
        ,
        legend(order(1 "Simulación" 2 "Teoría") position(6) rows(1))
        name(norm_sim, replace)
        ;

*8.4 SUMA DE NORMALES;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 OBSERVACIONES */
    set obs 1000;
    /* LAS MISMAS NORMALES DE 8.3: n1 Y n2 CON SEMILLA 123456, n3 CON SEMILLA 654321 */
    set seed 123456;
    generate n1 = rnormal();
        label var n1 "n1 = N(0,1)";
    set seed 123456;
    generate n2 = rnormal(0,1);
        label var n2 "n2 = N(0,1), igual a n1";
    set seed 654321;
    generate n3 = rnormal(0,1);
        label var n3 "n3 = N(0,1)";
    /* n4 = n2 + n3 */
    generate n4 = n2 + n3;
        label var n4 "n4 = n2 + n3";
    /* VARIANZA CERCA DE 1 + 1 = 2 */
    tabstat n4, statistics(mean var);
    /* TODAS LAS NORMALES, DE A PARES */
    graph matrix n*, half name(m_normales, replace);

*********************************************************************;
*9. DISTRIBUCIÓN LOGNORMAL;

*9.1 FDP Y FDA: PRECIO DE APARTAMENTOS, LN(PRECIO) ~ N(6, 0.5^2);
    #delimit ;
    /* FDP: f(x) = NORMAL(LN x)/x; LÍNEAS EN MEDIANA (403) Y MEDIA (457) */
    twoway function y = normalden(ln(x), 6, 0.5)/x, range(1 1500) xline(403 457) name(lnorm_fdp, replace);
    /* FDA */
    twoway function y = normal((ln(x) - 6)/0.5), range(1 1500) name(lnorm_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine lnorm_fdp lnorm_fda, cols(1) name(lnorm, replace);

*9.2 EJEMPLO;
    #delimit ;
    /* MEDIANA: e^6 = 403 MILLONES */
    display exp(6);
    /* MEDIA: e^(6 + 0.25/2) = 457 MILLONES */
    display exp(6 + 0.5^2/2);
    /* PRECIO MAYOR A 600 MILLONES: 0.214 */
    display 1 - normal((ln(600) - 6)/0.5);

*9.3 SIMULACIÓN;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 APARTAMENTOS */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* PRECIO = e^NORMAL */
    generate precio = exp(rnormal(6, 0.5));
        label var precio "Precio (Millones $ COP)";
    /* MEDIA MAYOR QUE LA MEDIANA */
    tabstat precio, statistics(mean p50);
    /* HISTOGRAMA CON LA FDP TEÓRICA */
    twoway
        (histogram precio, density)
        (function y = normalden(ln(x), 6, 0.5)/x, range(1 1500))
        ,
        legend(order(1 "Simulación" 2 "Teoría") position(6) rows(1))
        name(lnorm_sim, replace)
        ;
    /* LOGARITMO DEL PRECIO */
    generate precio_ln = ln(precio);
        label var precio_ln "Precio (Millones $ COP) (Ln)";
    /* EL LOGARITMO ES NORMAL */
    histogram precio_ln, normal name(h_lnorm_ln, replace);

*********************************************************************;
*10. DISTRIBUCIÓN t-STUDENT;

*10.1 FDP: t CON 1, 2, 3 Y 15 GRADOS DE LIBERTAD, Y LA NORMAL;
    #delimit ;
    twoway
        (function y = tden(1, x), range(-4 4))
        (function y = tden(2, x), range(-4 4))
        (function y = tden(3, x), range(-4 4))
        (function y = tden(15, x), range(-4 4))
        (function y = normalden(x), range(-4 4))
        ,
        legend(order(1 "gl = 1" 2 "gl = 2" 3 "gl = 3" 4 "gl = 15" 5 "N(0,1)") position(6) rows(1))
        name(t_fdp, replace)
        ;

*10.2 EJEMPLO: n = 16, PROMEDIO = 5.2, s = 1.2;
    #delimit ;
    /* t(15; 0.975) = 2.131 */
    display invttail(15, 0.025);
    /* LÍMITE INFERIOR: 4.56 */
    display 5.2 - invttail(15, 0.025)*1.2/sqrt(16);
    /* LÍMITE SUPERIOR: 5.84 */
    display 5.2 + invttail(15, 0.025)*1.2/sqrt(16);
    /* MARGEN CON LA NORMAL: 0.59 */
    display 1.96*1.2/sqrt(16);
    /* EL MISMO INTERVALO CON UN COMANDO */
    cii means 16 5.2 1.2;

*********************************************************************;
*11. DISTRIBUCIÓN CHI-CUADRADO;

*11.1 FDP: 1, 2, 3, 10 Y 15 GRADOS DE LIBERTAD;
    #delimit ;
    twoway
        (function y = chi2den(1, x), range(0 35))
        (function y = chi2den(2, x), range(0 35))
        (function y = chi2den(3, x), range(0 35))
        (function y = chi2den(10, x), range(0 35))
        (function y = chi2den(15, x), range(0 35))
        ,
        legend(order(1 "gl = 1" 2 "gl = 2" 3 "gl = 3" 4 "gl = 10" 5 "gl = 15") position(6) rows(1))
        name(chi2_fdp, replace)
        ;

*11.2 EJEMPLO: n = 16, s^2 = 1.44;
    #delimit ;
    /* PERCENTIL 2.5: 6.262 */
    display invchi2(15, 0.025);
    /* PERCENTIL 97.5: 27.488 */
    display invchi2(15, 0.975);
    /* LÍMITE INFERIOR: 0.79 */
    display 15*1.44/invchi2(15, 0.975);
    /* LÍMITE SUPERIOR: 3.45 */
    display 15*1.44/invchi2(15, 0.025);

*11.3 CHI-CUADRADO CON 2 GL = EXPONENCIAL CON LAMBDA = 1/2 (MEDIA 2);
    #delimit ;
    twoway
        (function y = chi2den(2, x), range(0 10) lwidth(thick))
        (function y = exponentialden(2, x), range(0 10))
        ,
        legend(order(1 "Chi2 (2 gl)" 2 "Exp(1/2)") position(6) rows(1))
        name(chi2_exp, replace)
        ;

*********************************************************************;
*12. DISTRIBUCIÓN GAMMA;
*EN STATA gammaden(FORMA, ESCALA, 0, x); ESCALA = 1/LAMBDA = 0.5;

*12.1 FDP Y FDA: TIEMPO HASTA LA TERCERA LLAMADA, Gamma(3, 2);
    #delimit ;
    /* FDP, CON LA EXPONENCIAL (FORMA 1) PARA COMPARAR */
    twoway
        (function y = gammaden(3, 0.5, 0, x), range(0 5))
        (function y = gammaden(1, 0.5, 0, x), range(0 5))
        ,
        legend(order(1 "Gamma(3,2)" 2 "Gamma(1,2) = Exp(2)") position(6) rows(1))
        name(gamma_fdp, replace)
        ;
    /* FDA */
    twoway function y = gammap(3, x/0.5), range(0 5) name(gamma_fda, replace);
    /* LOS DOS GRÁFICOS JUNTOS */
    graph combine gamma_fdp gamma_fda, cols(1) name(gamma, replace);

*12.2 EJEMPLO;
    #delimit ;
    /* E[T] = 3/2 = 1.5 MINUTOS */
    display 3/2;
    /* Var[T] = 3/4 */
    display 3/4;
    /* TERCERA LLAMADA EN EL PRIMER MINUTO: 0.323 */
    display gammap(3, 1/0.5);
    /* LO MISMO CON LA POISSON: AL MENOS 3 LLAMADAS EN UN MINUTO */
    display 1 - poisson(2, 2);

*12.3 SIMULACIÓN VS TEORÍA;
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 TIEMPOS */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* TIEMPOS GAMMA */
    generate t3 = rgamma(3, 0.5);
        label var t3 "Minutos hasta la tercera llamada";
    /* PROMEDIO CERCA DE 1.5 Y VARIANZA CERCA DE 0.75 */
    tabstat t3, statistics(mean var);
    /* HISTOGRAMA CON LA FDP TEÓRICA */
    twoway
        (histogram t3, density)
        (function y = gammaden(3, 0.5, 0, x), range(0 5))
        ,
        legend(order(1 "Simulación" 2 "Teoría") position(6) rows(1))
        name(gamma_sim, replace)
        ;

*********************************************************************;
*13. DISTRIBUCIÓN BETA;

*13.1 FDP: A PRIORI Beta(1,1) Y A POSTERIORI Beta(8,4);
    #delimit ;
    twoway
        (function y = betaden(1, 1, x), range(0 1))
        (function y = betaden(8, 4, x), range(0 1))
        ,
        xline(0.5)
        legend(order(1 "A priori Beta(1,1)" 2 "A posteriori Beta(8,4)") position(6) rows(1))
        name(beta_fdp, replace)
        ;
    /* FDA A POSTERIORI */
    twoway function y = ibeta(8, 4, x), range(0 1) name(beta_fda, replace);

*13.2 EJEMPLO: 7 COMPRAS EN 10 LLAMADAS;
    #delimit ;
    /* MEDIA A POSTERIORI: 8/12 = 0.667 */
    display 8/12;
    /* DESVIACIÓN ESTÁNDAR: 0.131 */
    display sqrt(8*4/((8 + 4)^2*(8 + 4 + 1)));
    /* P(p > 0.5 | DATOS) = 0.887 */
    display 1 - ibeta(8, 4, 0.5);

*13.3 SIMULACIÓN DESDE DOS GAMMA: W = X/(X + Y);
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* 1,000 OBSERVACIONES */
    set obs 1000;
    /* SEMILLA */
    set seed 123456;
    /* X ~ Gamma(8, 1) */
    generate g1 = rgamma(8, 1);
    /* Y ~ Gamma(4, 1) */
    generate g2 = rgamma(4, 1);
    /* PROPORCIÓN W = X/(X + Y) */
    generate w = g1/(g1 + g2);
        label var w "W = X/(X + Y)";
    /* PROMEDIO CERCA DE 0.667 */
    summarize w;
    /* HISTOGRAMA CON LA FDP Beta(8,4) */
    twoway
        (histogram w, density)
        (function y = betaden(8, 4, x), range(0 1))
        ,
        legend(order(1 "Simulación" 2 "Beta(8,4)") position(6) rows(1))
        name(beta_sim, replace)
        ;

*********************************************************************;
*14. OTRA DISTRIBUCIÓN: F;
    #delimit ;

    /* DENSIDAD F CON (1,1), (2,5), (5,10) Y (10,20) GRADOS DE LIBERTAD */
    twoway
        (function y = Fden(1, 1, x), range(0 5))
        (function y = Fden(2, 5, x), range(0 5))
        (function y = Fden(5, 10, x), range(0 5))
        (function y = Fden(10, 20, x), range(0 5))
        ,
        legend(order(1 "(1,1)" 2 "(2,5)" 3 "(5,10)" 4 "(10,20)") position(6) rows(1))
        name(f_fdp, replace)
        ;

*********************************************************************;
*15. DISTRIBUCIÓN MUESTRAL DE LA MEDIA;

*15.1 POBLACIÓN NORMAL N(500,150);
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* POBLACIÓN DE 1,000,000 */
    set obs 1000000;
    /* SEMILLA */
    set seed 71772;
    /* POBLACIÓN N(500,150) */
    generate x_1 = rnormal(500,150);
        label var x_1 "Población N(500,150)";
    /* PROMEDIO Y DESVIACIÓN ESTÁNDAR DE LA POBLACIÓN */
    tabstat x_1, statistics(mean sd);
    /* HISTOGRAMA DE LA POBLACIÓN */
    histogram x_1, title(Población) name(normal_pob, replace);
    /* ORDEN ALEATORIO */
    generate aux_u = runiform();
    /* ORDENAR AL AZAR */
    sort aux_u;
    /* 5,000 MUESTRAS DE 200 OBSERVACIONES (SIN REEMPLAZO) */
    egen muestra_id = seq(), from(1) to(5000);
    /* UNA FILA POR MUESTRA CON SU PROMEDIO */
    collapse (mean) muestra_media = x_1, by(muestra_id);
        label var muestra_media "Promedio de la muestra";
    /* HISTOGRAMA DE LOS PROMEDIOS */
    histogram muestra_media, title(Promedios muestrales) name(normal_muestra, replace);
    /* SD DE LOS PROMEDIOS CERCA DE 150 / RAIZ(200) = 10.6 */
    tabstat muestra_media, statistics(mean sd);

*15.2 POBLACIÓN UNIFORME U(0,1);
    #delimit ;
    /* BORRAR DATOS */
    clear;
    /* POBLACIÓN DE 1,000,000 */
    set obs 1000000;
    /* SEMILLA */
    set seed 71772;
    /* POBLACIÓN U(0,1) */
    generate x_1 = runiform();
        label var x_1 "Población U(0,1)";
    /* PROMEDIO Y DESVIACIÓN ESTÁNDAR DE LA POBLACIÓN */
    tabstat x_1, statistics(mean sd);
    /* HISTOGRAMA DE LA POBLACIÓN */
    histogram x_1, title(Población) name(unif_pob, replace);
    /* ORDEN ALEATORIO */
    generate aux_u = runiform();
    /* ORDENAR AL AZAR */
    sort aux_u;
    /* 5,000 MUESTRAS DE 200 OBSERVACIONES (SIN REEMPLAZO) */
    egen muestra_id = seq(), from(1) to(5000);
    /* UNA FILA POR MUESTRA CON SU PROMEDIO */
    collapse (mean) muestra_media = x_1, by(muestra_id);
        label var muestra_media "Promedio de la muestra";
    /* HISTOGRAMA DE LOS PROMEDIOS: NORMAL AUNQUE LA POBLACIÓN ES UNIFORME */
    histogram muestra_media, title(Promedios muestrales) name(unif_muestra, replace);
    /* PROMEDIO Y DESVIACIÓN ESTÁNDAR DE LOS PROMEDIOS */
    tabstat muestra_media, statistics(mean sd);

*15.3 DATOS REALES: ESTATURA DE ESTUDIANTES;
    #delimit ;
    /* ENCUESTA DE ESTUDIANTES */
    use http://rodrigotaborda.com/ad/data/ee/encuesta_estudiantes_202yxx_old.dta, clear;
    /* ESTATURA Y GÉNERO */
    keep estatura genero_num;
    /* ESTATURA POR GÉNERO */
    tabstat estatura, statistics(mean sd n) by(genero_num);
    /* HISTOGRAMA DE LA ESTATURA */
    histogram estatura, title(Estatura) name(est_pob, replace);
    /* HISTOGRAMAS SUPERPUESTOS POR GÉNERO */
    twoway
        (histogram estatura if genero_num == 0, color(blue%50) percent)
        (histogram estatura if genero_num == 1, color(red%50) percent)
        ,
        legend(order(1 "Hombre" 2 "Mujer"))
        name(est_pob_genero, replace)
        ;
    /* SEMILLA: LAS MISMAS MUESTRAS CADA VEZ */
    set seed 123456;
    /* ORDEN ALEATORIO DENTRO DE CADA GÉNERO */
    generate aux_u = runiform();
    /* ORDENAR POR GÉNERO Y AL AZAR */
    sort genero_num aux_u;
    /* 125 MUESTRAS */
    egen muestra_id = seq(), from(1) to(125);
    /* UNA FILA POR MUESTRA Y GÉNERO CON SU PROMEDIO */
    collapse (mean) estatura_media = estatura, by(muestra_id genero_num);
        label var estatura_media "Promedio de la muestra (estatura)";
    /* PROMEDIOS MUESTRALES POR GÉNERO */
    tabstat estatura_media, statistics(mean sd n) by(genero_num);
    /* DENSIDADES DE LOS PROMEDIOS POR GÉNERO */
    twoway
        (kdensity estatura_media if genero_num == 0)
        (kdensity estatura_media if genero_num == 1)
        ,
        legend(order(1 "Hombre" 2 "Mujer"))
        name(est_muestra_genero, replace)
        ;

*********************************************************************;

    #delimit cr
