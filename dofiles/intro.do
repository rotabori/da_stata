*PROYECTO DATA ANALISIS
*INTRO.DO
*FECHA: 20261214 (CREADO: 20170817; REVISIONES: 20200407, 20261013)
*ACOMPAÑA A: text\principios.tex (información, organizar, analizar, población y muestra)
*COMANDOS BÁSICOS DE STATA APLICADOS A UNA POBLACIÓN SIMULADA DE CLIENTES

    clear
    #delimit ;

*********************************************************************;
*1. CONFIGURAR;

    /* CARPETA DE TRABAJO: CAMBIAR POR UNA CARPETA DE SU COMPUTADOR */
*    cd "C:\mi_carpeta";
    /* SUBIR DOS CARPETAS */
*    cd ../../;

    /* BORRAR GRÁFICOS EN MEMORIA */
    graph drop _all;
    /* BORRAR DATOS EN MEMORIA */
    clear;
    /* SEMILLA PARA QUE LOS RESULTADOS SE PUEDAN REPRODUCIR */
    set seed 20261214;

*********************************************************************;
*2. LEER DATOS;

*2.1 DATOS QUE VIENEN CON STATA;
    /* ABRIR DATOS DE EJEMPLO DE STATA */
    sysuse auto.dta, clear;
    /* VARIABLES, TIPOS Y ETIQUETAS */
    describe;

*2.2 ARCHIVO DE STATA (.dta);
    /* ABRIR UN ARCHIVO .dta (CAMBIAR POR EL NOMBRE DE SU ARCHIVO) */
*    use archivo.dta, clear;

*2.3 ARCHIVO DE TEXTO (.txt / .csv);
    /* delimiter(comma): COLUMNAS SEPARADAS POR COMA; encoding(utf8): CONSERVA LAS TILDES */
*    import delimited archivo.csv, delimiter(comma) encoding(utf8) clear;

*********************************************************************;
*3. SIMULAR DATOS (POBLACIÓN DE CLIENTES);

    /* BORRAR LOS DATOS DE EJEMPLO */
    clear;
    /* 10,000 CLIENTES = POBLACIÓN */
    set obs 10000;
    /* IDENTIFICADOR DEL CLIENTE */
    generate id = _n;
    /* 50 TIENDAS DE LA CADENA */
    generate tienda = runiformint(1,50);

    /* CIUDAD DE LA TIENDA (TEXTO, COMO LLEGA EN LA HOJA DE CÁLCULO) */
    generate ciudad = "";
    /* TIENDAS 1-15 EN BOGOTÁ */
    replace ciudad = "Bogotá"       if tienda <= 15;
    /* TIENDAS 16-25 EN MEDELLÍN */
    replace ciudad = "Medellín"     if tienda >= 16 & tienda <= 25;
    /* TIENDAS 26-35 EN CALI */
    replace ciudad = "Cali"         if tienda >= 26 & tienda <= 35;
    /* TIENDAS 36-43 EN BARRANQUILLA */
    replace ciudad = "Barranquilla" if tienda >= 36 & tienda <= 43;
    /* TIENDAS 44-50 EN BUCARAMANGA */
    replace ciudad = "Bucaramanga"  if tienda >= 44;

    /* SEXO: 55% MUJERES */
    generate aux_mujer = runiform() < 0.55;
    /* SEXO COMO TEXTO */
    generate cliente_sexo = cond(aux_mujer == 1, "Mujer", "Hombre");
    /* HORA DE LLEGADA A LA TIENDA (8 A 20 HORAS) */
    generate hora = 8 + 12*runiform();
    /* EDAD: QUIENES LLEGAN TEMPRANO SON MAYORES */
    generate cliente_edad = round(70 - 2.5*(hora - 8) + rnormal(0,10));
    /* EDAD MÍNIMA 18 */
    replace cliente_edad = 18 if cliente_edad < 18;
    /* EDAD MÁXIMA 80 */
    replace cliente_edad = 80 if cliente_edad > 80;
    /* INGRESO MENSUAL (COP), LOGNORMAL, MEDIANA CERCA DE 3.5 MILLONES */
    generate cliente_ingreso = round(exp(15.07 + 0.008*(cliente_edad - 40) + rnormal(0,0.6)), 1000);
    /* VALOR DE LA COMPRA (COP), LOGNORMAL */
    generate compra_valor = round(exp(11.5 + 0.4*(ln(cliente_ingreso) - 15.07) + 0.15*aux_mujer + rnormal(0,0.5)), 100);

    /* TAMAÑO DE LA COMPRA COMO TEXTO */
    generate compra_tamano = "";
    /* PEQUEÑA: MENOS DE 60,000 */
    replace compra_tamano = "Pequeño" if compra_valor < 60000;
    /* MEDIANA: ENTRE 60,000 Y 150,000 */
    replace compra_tamano = "Mediano" if compra_valor >= 60000 & compra_valor < 150000;
    /* GRANDE: 150,000 O MÁS */
    replace compra_tamano = "Grande"  if compra_valor >= 150000;

    /* SATISFACCIÓN 1 A 5 */
    generate satisfaccion = round(3.4 + rnormal(0,1));
    /* LÍMITE INFERIOR 1 */
    replace satisfaccion = 1 if satisfaccion < 1;
    /* LÍMITE SUPERIOR 5 */
    replace satisfaccion = 5 if satisfaccion > 5;

    /* NÚMERO ALEATORIO PARA ESCOGER EL COMENTARIO */
    generate aux_u = runiform();
    /* COMENTARIO LIBRE: DATO NO ESTRUCTURADO */
    generate comentario = "";
    /* COMENTARIO POSITIVO LARGO */
    replace comentario = "excelente servicio y buenos precios" if satisfaccion >= 4 & aux_u < 0.6;
    /* COMENTARIO POSITIVO CORTO */
    replace comentario = "todo bien" if satisfaccion >= 4 & aux_u >= 0.6;
    /* COMENTARIO NEUTRO */
    replace comentario = "servicio normal" if satisfaccion == 3;
    /* COMENTARIO NEGATIVO */
    replace comentario = "mala atención y demoras en la fila de pago" if satisfaccion <= 2;

    /* CLIENTE QUE LO REFIRIÓ (PARA MUESTREO BOLA DE NIEVE) */
    generate referido_por = runiformint(1,10000);

    /* BORRAR VARIABLES AUXILIARES (NO OBSERVADAS) */
    drop aux_*;

*********************************************************************;
*4. EXAMINAR LOS DATOS;

*4.1 OBSERVACIONES Y VARIABLES;
    /* FILAS = OBSERVACIONES, COLUMNAS = VARIABLES */
    display "Observaciones: " _N "   Variables: " c(k);
    /* VARIABLES, TIPOS Y ETIQUETAS */
    describe;

*4.2 VER LOS DATOS;
    /* VER LOS DATOS COMO HOJA DE CÁLCULO */
    browse;
    /* EDITAR COMO HOJA DE CÁLCULO (EVITARLO: LOS CAMBIOS NO QUEDAN EN EL .DO) */
*    edit;
    /* MIRAR LAS PRIMERAS FILAS */
    list in 1/5, abbreviate(15);
    /* LISTAR DOS VARIABLES, OBSERVACIONES 1 A 10 */
    list id ciudad in 1/10;

*********************************************************************;
*5. NOMBRES Y ETIQUETAS;

*5.1 CAMBIAR EL NOMBRE;
    /* hora PASA A cliente_hora (PREFIJO TEMÁTICO) */
    rename hora cliente_hora;

*5.2 ETIQUETAS DE VARIABLES;
    /* NOMBRE CORTO + ETIQUETA LARGA */
    label var id               "Cliente (Id)";
    label var tienda           "Tienda (Número)";
    label var ciudad           "Ciudad";
    label var cliente_sexo     "Sexo";
    label var cliente_hora     "Hora de llegada (Horas)";
    label var cliente_edad     "Edad (Años)";
    label var cliente_ingreso  "Ingreso mensual ($ COP)";
    label var compra_valor     "Valor de la compra ($ COP)";
    label var compra_tamano    "Tamaño de la compra";
    label var satisfaccion     "Satisfacción (1-5)";
    label var comentario       "Comentario del cliente";
    label var referido_por     "Referido por (Id cliente)";

*********************************************************************;
*6. CODIFICAR VARIABLES;

*6.1 BINARIA: 1 MUJER, 0 HOMBRE;
    /* ETIQUETA DE VALORES 0 NO - 1 SÍ */
    label define nosi 0 "No" 1 "Sí";
    /* VARIABLE BINARIA DESDE EL TEXTO */
    generate cliente_mujer = (cliente_sexo == "Mujer");
        label var cliente_mujer "Mujer (No-Sí)";
        label values cliente_mujer nosi;
    /* REVISAR LA CODIFICACIÓN */
    tabulate cliente_sexo cliente_mujer;

*6.2 RECODIFICAR: INTERCAMBIAR 0 Y 1;
    /* COPIA DE cliente_mujer */
    generate cliente_hombre = cliente_mujer;
    /* 0 PASA A 1 Y 1 PASA A 0 */
    recode cliente_hombre (0 = 1) (1 = 0);
        label var cliente_hombre "Hombre (No-Sí)";
        label values cliente_hombre nosi;
    /* REVISAR */
    tabulate cliente_mujer cliente_hombre;

*6.3 NOMINAL: CIUDAD (ENCODE NUMERA EN ORDEN ALFABÉTICO DESDE 1);
    /* TEXTO A NÚMERO CON ETIQUETA */
    encode ciudad, generate(ciudad_num);
        label var ciudad_num "Ciudad";
    /* VER LOS NÚMEROS ASIGNADOS */
    label list ciudad_num;

*6.4 ORDINAL: 0 PEQUEÑO, 1 MEDIANO, 2 GRANDE (ORDEN EXPLÍCITO);
    /* VARIABLE VACÍA */
    generate compra_tamano_num = .;
    /* PEQUEÑO = 0 */
    replace compra_tamano_num = 0 if compra_tamano == "Pequeño";
    /* MEDIANO = 1 */
    replace compra_tamano_num = 1 if compra_tamano == "Mediano";
    /* GRANDE = 2 */
    replace compra_tamano_num = 2 if compra_tamano == "Grande";
    /* ETIQUETAS DEL ORDEN */
    label define tamano 0 "Pequeño" 1 "Mediano" 2 "Grande";
        label values compra_tamano_num tamano;
        label var compra_tamano_num "Tamaño de la compra";
    /* REVISAR LA CODIFICACIÓN */
    tabulate compra_tamano compra_tamano_num;

*6.5 TEXTO A NÚMEROS: CONTAR PALABRAS Y MARCAR PALABRAS CLAVE;
    /* NÚMERO DE PALABRAS DEL COMENTARIO */
    generate comentario_palabras = wordcount(comentario);
        label var comentario_palabras "Comentario (Nro. palabras)";
    /* COMENTARIO NEGATIVO SI MENCIONA "MALA" O "DEMORAS" */
    generate comentario_negativo = (strpos(comentario, "mala") > 0 | strpos(comentario, "demoras") > 0);
        label var comentario_negativo "Comentario negativo (No-Sí)";
        label values comentario_negativo nosi;
    /* REVISAR */
    tabulate comentario comentario_negativo;

*********************************************************************;
*7. GENERAR VARIABLES;

*7.1 OPERACIONES;
    /* SUMA: COMPRA + DOMICILIO DE 5,000 */
    generate compra_domicilio = compra_valor + 5000;
        label var compra_domicilio "Valor de la compra con domicilio ($ COP)";
    /* DIVISIÓN: INGRESO EN MILLONES */
    generate cliente_ingreso_mill = cliente_ingreso/1000000;
        label var cliente_ingreso_mill "Ingreso mensual (Millones $ COP)";
    /* CUADRADO: EDAD AL CUADRADO */
    generate cliente_edad_sq = cliente_edad^2;
        label var cliente_edad_sq "Edad (Años) (Cuadrado)";

*7.2 LOGARITMO DE VARIABLES CONTINUAS POSITIVAS;
    foreach var of varlist cliente_ingreso compra_valor {;
        generate `var'_ln = ln(`var');
        };

    label var cliente_ingreso_ln "Ingreso mensual ($ COP) (Ln)";
    label var compra_valor_ln    "Valor de la compra ($ COP) (Ln)";

*7.3 BORRAR O CONSERVAR VARIABLES;
    /* BORRAR UNA VARIABLE, CONSERVAR EL RESTO */
    drop compra_domicilio;
    /* CONSERVAR SOLO ALGUNAS, BORRAR EL RESTO (NO SE CORRE AQUÍ) */
*    keep id ciudad compra_valor;

*********************************************************************;
*8. ORDENAR VARIABLES;

    /* ORDEN ALFABÉTICO */
    order _all, alphabetic;
    /* ORDEN POR BLOQUES TEMÁTICOS */
        order id tienda ciudad* cliente* compra* satisfaccion comentario* referido_por;

*********************************************************************;
*9. EXPLORAR LOS DATOS;

*9.1 ESTADÍSTICAS DESCRIPTIVAS;
    /* ESTADÍSTICAS BÁSICAS */
    summarize compra_valor cliente_ingreso;
    /* ESTADÍSTICAS DETALLADAS */
    summarize compra_valor cliente_ingreso, detail;
    /* SOLO SI SE CUMPLE UNA CONDICIÓN: MUJERES */
    summarize compra_valor cliente_ingreso if cliente_mujer == 1, detail;
    /* TABLA DE ESTADÍSTICAS */
    tabstat compra_valor cliente_ingreso cliente_edad satisfaccion, statistics(n mean sd p50 min max) columns(statistics);

*9.2 TABLAS DE FRECUENCIA;
    /* FRECUENCIAS POR CIUDAD */
    tabulate ciudad_num;
    /* CIUDAD Y TAMAÑO DE LA COMPRA (% POR FILA) */
    tabulate ciudad_num compra_tamano_num, row;

*9.3 HISTOGRAMA;
    /* DISTRIBUCIÓN DEL VALOR DE LA COMPRA */
    histogram compra_valor, name(h1, replace);
    /* HISTOGRAMA + TÍTULO */
    histogram compra_valor, title(Valor de la compra) name(h1_titulo, replace);
    /* DISTRIBUCIÓN DEL LOGARITMO CON LA CURVA NORMAL */
    histogram compra_valor_ln, normal name(h2, replace);

*9.4 DIAGRAMA DE CAJA;
    /* COMPRA POR CIUDAD */
    graph box compra_valor_ln, over(ciudad_num) name(b1, replace);

*9.5 DIAGRAMA DE DISPERSIÓN;
    /* Y = COMPRA, X = INGRESO */
    twoway scatter compra_valor_ln cliente_ingreso_ln, msize(tiny) name(s1, replace);
    /* EJES DEFINIDOS: Y DE 9 A 14, X DE 13 A 17, DE A 1 */
    twoway scatter compra_valor_ln cliente_ingreso_ln, msize(tiny) ylabel(9(1)14) xlabel(13(1)17) name(s2, replace);
    /* EJES + TÍTULO; UN COMANDO EN VARIAS LÍNEAS */
    twoway scatter compra_valor_ln cliente_ingreso_ln,
        msize(tiny)
        ylabel(9(1)14) xlabel(13(1)17)
        title(Ingreso y compra)
        name(s3, replace)
        ;
    /* UN GRÁFICO POR CATEGORÍA: MUJER NO-SÍ */
    twoway scatter compra_valor_ln cliente_ingreso_ln,
        msize(tiny)
        ylabel(9(1)14) xlabel(13(1)17)
        title(Ingreso y compra)
        by(cliente_mujer)
        name(s4, replace)
        ;

*********************************************************************;
*10. STATA COMO CALCULADORA;

*10.1 DISPLAY;
    /* MOSTRAR UN RESULTADO */
    display 1 + 1;
    /* MOSTRAR TEXTO + RESULTADO */
    display "La suma de 1 + 1 es: " 1 + 1;

*10.2 ESCALARES;
    /* GUARDAR 1 EN a */
    scalar a = 1;
    /* GUARDAR 1 EN b */
    scalar b = 1;
    /* USAR LOS VALORES GUARDADOS */
    display "La suma de a + b es: " a + b;

*********************************************************************;
*11. POBLACIÓN Y MUESTRA;
*CADA MÉTODO CREA UNA VARIABLE m_* (1 = EN LA MUESTRA);

*11.1 MUESTREO ALEATORIO SIMPLE (n = 500);
    /* NÚMERO ALEATORIO */
    generate aux_u = runiform();
    /* ORDENAR AL AZAR */
    sort aux_u;
    /* LOS PRIMEROS 500 */
    generate m_mas = (_n <= 500);
    /* VOLVER AL ORDEN ORIGINAL */
    sort id;
    /* BORRAR AUXILIAR */
    drop aux_u;

*11.2 MUESTREO ESTRATIFICADO (5% DE CADA CIUDAD);
    /* NÚMERO ALEATORIO */
    generate aux_u = runiform();
    /* 5% DE CADA ESTRATO */
    bysort ciudad_num (aux_u): generate m_estrat = (_n <= round(_N*0.05));
    /* VOLVER AL ORDEN ORIGINAL */
    sort id;
    /* BORRAR AUXILIAR */
    drop aux_u;

*11.3 MUESTREO POR CONGLOMERADOS (10 TIENDAS COMPLETAS);
    /* 10 TIENDAS ESCOGIDAS POR SORTEO: TODOS SUS CLIENTES */
    generate m_conglo = inlist(tienda, 3, 8, 14, 21, 27, 33, 38, 41, 46, 50);

*11.4 MUESTREO SISTEMÁTICO (n = 500, UNO DE CADA k = 20);
    /* UNO DE CADA 20, EMPEZANDO EN EL CLIENTE 7 (PUNTO DE PARTIDA POR SORTEO) */
    generate m_sist = (mod(id, 20) == 7);

*11.5 MUESTREO POLIETÁPICO (10 TIENDAS POR SORTEO, 20 CLIENTES AL AZAR EN CADA UNA);
    /* ETAPA 1: 10 TIENDAS POR SORTEO */
    generate aux_etapa1 = inlist(tienda, 2, 7, 12, 19, 24, 30, 35, 40, 44, 49);
    /* ETAPA 2: NÚMERO ALEATORIO POR CLIENTE */
    generate aux_u = runiform();
    /* 20 CLIENTES AL AZAR EN CADA TIENDA ESCOGIDA */
    bysort tienda (aux_u): generate m_poli = (aux_etapa1 == 1) & (_n <= 20);
    /* VOLVER AL ORDEN ORIGINAL */
    sort id;
    /* BORRAR AUXILIARES */
    drop aux_etapa1 aux_u;

*11.6 NO PROBABILÍSTICO: CUOTAS (250 MUJERES Y 250 HOMBRES, LOS PRIMEROS EN LLEGAR);
    /* LOS PRIMEROS 250 DE CADA SEXO SEGÚN HORA DE LLEGADA */
    bysort cliente_mujer (cliente_hora): generate m_cuota = (_n <= 250);
    /* VOLVER AL ORDEN ORIGINAL */
    sort id;

*11.7 NO PROBABILÍSTICO: CONVENIENCIA (LA TIENDA MÁS CERCANA);
    /* TODOS LOS CLIENTES DE LA TIENDA 1 */
    generate m_conv = (tienda == 1);

*11.8 NO PROBABILÍSTICO: INTENCIONAL (LOS CLIENTES QUE MÁS COMPRAN);
    /* CLIENTES QUE COMPRAN 300.000 O MÁS */
    generate m_intenc = (compra_valor >= 300000);

*11.9 NO PROBABILÍSTICO: ENCUESTA VOLUNTARIA DE SATISFACCIÓN;
    /* RESPONDEN MÁS LOS MUY SATISFECHOS Y LOS MUY INSATISFECHOS */
    generate m_volunt = runiform() < (0.05 + 0.25*inlist(satisfaccion, 1, 5));

*11.10 NO PROBABILÍSTICO: BOLA DE NIEVE (10 SEMILLAS, 2 OLAS);
    /* OLA 0: 10 CLIENTES SEMILLA */
    generate ola = 0 if id <= 10;
        label var ola "Bola de nieve (Ola)";
    /* LISTA DE LAS SEMILLAS */
    levelsof id if ola == 0, local(lista) separate(,);
    /* OLA 1: REFERIDOS POR LAS SEMILLAS */
    replace ola = 1 if inlist(referido_por, `lista') & ola == .;
    /* LISTA DE LA OLA 1 */
    levelsof id if ola == 1, local(lista) separate(,);
    /* OLA 2: REFERIDOS POR LA OLA 1 */
    replace ola = 2 if inlist(referido_por, `lista') & ola == .;
    /* EN LA MUESTRA SI TIENE OLA */
    generate m_bola = (ola < .);
    /* TAMAÑO DE CADA OLA */
    tabulate ola;

*11.11 ETIQUETAS DE LAS MUESTRAS;
    label var m_mas      "Muestra aleatoria simple (No-Sí)";
    label var m_estrat   "Muestra estratificada por ciudad (No-Sí)";
    label var m_conglo   "Muestra por conglomerados - tiendas (No-Sí)";
    label var m_sist     "Muestra sistemática (No-Sí)";
    label var m_poli     "Muestra polietápica (No-Sí)";
    label var m_cuota    "Muestra por cuotas (No-Sí)";
    label var m_conv     "Muestra por conveniencia (No-Sí)";
    label var m_intenc   "Muestra intencional (No-Sí)";
    label var m_volunt   "Encuesta voluntaria (No-Sí)";
    label var m_bola     "Muestra bola de nieve (No-Sí)";

    /* VALORES NO - SÍ PARA TODAS */
    label values m_* nosi;

*********************************************************************;
*12. VALORES FALTANTES;
*STATA MARCA LOS VALORES FALTANTES CON UN PUNTO (.); TAMBIÉN .a .b ...;

    /* ola ES FALTANTE (.) PARA QUIEN NO ESTÁ EN LA BOLA DE NIEVE */
    tabulate ola, missing;
    /* CAMBIAR FALTANTES (.) POR 99 */
    mvencode ola, mv(99);
    /* AHORA 99 APARECE COMO UN VALOR */
    tabulate ola;
    /* VOLVER 99 A FALTANTE (.) */
    mvdecode ola, mv(99 = .);
    /* REVISAR */
    tabulate ola, missing;

*********************************************************************;

    #delimit cr
