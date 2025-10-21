
*******************************************************
* DO-FILE: Gráficos Módulo 613 – Olla Común (ENAHO/INEI)
* Autor: Josep Lastra Vásquez
* Fecha: 12/09/2025
* Descripción: Limpieza mínima + gráficos académicos
*******************************************************
clear all
set more off
set scheme s2color

* =======================
* 0) RUTAS Y PARÁMETROS
* =======================

* Definimos las rutas de trabajo usando macros:
 global data cd "/Users/josep/Downloads/bap/data"
 global result cd "/Users/josep/Downloads/bap/resultados"

* Módulos:
 global mod1825 cd "/Users/josep/Downloads/bap/data/966-Modulo1825"

$mod1825
    clear
	unicode analyze enaho01-2024-613.dta
	unicode encoding set "latin1"
	unicode translate enaho01-2024-613.dta
	
* global WGT "weight=factor07"     // Ajuste: peso muestral de la base.

* =======================
* 1) CARGA DE DATOS
* =======================
$mod1825
 use "enaho01-2024-613", clear
 
* =======================
* 2) LIMPIEZA BÁSICA
* =======================
 
 describe
 tab p613a
* ===============================================
* PREPARACIÓN: Extracción y Etiquetado de Departamento (dpto)
* Objetivo: Crear una variable de texto/numérica legible para el análisis geográfico.
* ===============================================

// 'substr(ubigeo, 1, 2)' extrae los primeros dos dígitos (el código departamental).
gen cod_dpto = substr(ubigeo, 1, 2)

// Conversión a numérico
destring cod_dpto, replace

// Definición y asignación de etiquetas (El corazón de la legibilidad)
label define cod_dpto ///
	1 "Amazonas" ///
	2 "Ancash" ///
	3 "Apurímac" ///
	4 "Arequipa" ///
	5 "Ayacucho" ///
    6 "Cajamarca" ///
	7 "Callao" ///
	8 "Cusco" ///
	9 "Huancavelica" ///
	10 "Huánuco" ///
    11 "Ica" ///
	12 "Junín" ///
	13 "La Libertad" ///
	14 "Lambayeque" ///
	15 "Lima" ///
    16 "Loreto" ///
	17 "Madre de Dios" ///
	18 "Moquegua" ///
	19 "Pasco" ///
	20 "Piura" ///
    21 "Puno" ///
	22 "San Martín" ///
	23 "Tacna" ///
	24 "Tumbes" ///
	25 "Ucayali", replace
	
// Aplicación de etiquetas y nombre descriptivo final
	
    label values cod_dpto cod_dpto
    label var cod_dpto "Código de departamento"
	
* ===============================================
* RECODIFICACIÓN: Agrupación de Dominio Geográfico
* Objetivo: Pasar de 8 subdominios a 4 grandes dominios (Costa, Sierra, Selva, Lima Met.)
* ===============================================
 tab dominio
 tab dominio, nolabel
 
// Definición de Etiquetas de Valor (Debe ir primero para ser leído fácilmente)
  
 label define dominio_agrupado 0 "Costa" 1 "Sierra" 2 "Selva" 3 "Lima Metropolitana"
 
 gen dominio_agrupado = 0 if inrange(dominio,1,3) // Costa (dominios 1, 2, 3) en '0'
 replace dominio_agrupado = 1 if inrange(dominio,4,6) // Sierra (dominios 4, 5, 6) en '1'
 replace dominio_agrupado = 2 if dominio==7 // Mantenemos Selva (dominio 7)
 replace dominio_agrupado = 3 if dominio==8 // Lima Metropolitana (dominio 8)
 
// Asignación de Etiquetas
label values dominio_agrupado dominio_agrupado
label var dominio_agrupado "Dominio Geográfico Agrupado (4 categorías)"

// Verificación de la Recodificación (Cruces de control)
tab dominio dominio_agrupado
tab dominio_agrupado

* ===============================================
* RECODIFICACIÓN: Estrato Urbano/Rural
* Objetivo: Agrupar la variable 'estrato' (8 categorías) en la variable binaria (0/1).
* ENAHO Convención: Estratos 1 a 5 = Urbano; Estratos 6 a 8 = Rural
* ===============================================

tab estrato
tab estrato, nolabel

label define estrato2 0 "Urbano" 1 "Rural"

gen estrato2 = 0 if inrange(estrato,1,5)
replace estrato2 = 1 if inrange(estrato,6,8)

label values estrato2 estrato2
label var estrato2 "Área de residencia agrupada"

tab estrato estrato2
tab estrato2



	
 * duplicados
 duplicates report conglome vivienda hogar
 
 codebook p613a
 tab p613a
 
 *Algunos ajustes a la variable:
 rename p613a existe_olla
 label define si_no 1 "Sí, existió o existe olla común" 2 "No, no existe olla común"
 label values existe_olla si_no
 
 tab existe_olla
 
 * Indicando el diseño complejo de la encuesta usando el
 * factor de expansión para tener un mejor indicador:
 svyset conglome [pweight = factor07], strata(estrato)
 svy:tab existe_olla
 svy:mean existe_olla
 
 svy: tab cod_dpto existe_olla, row percent
 svy: tab dominio_agrupado existe_olla, row percent
 svy: tab estrato2 existe_olla, row percent

 * ===============================================
* Crear la Variable Dummy para la Existencia de Olla Común
* ===============================================

* NOTA: Asumimos que la variable ya está renombrada y etiquetada:
rename p613a existe_olla
label define si_no 1 "Sí, existió o existe olla común" 2 "No, no existe olla común"
label values existe_olla si_no

* 1. Generar la variable dummy, inicializada con valores perdidos (.).
gen existe_olla_dummy = .

* 2. Asignar el valor 1 (Éxito o Condición Positiva)
* Si existe_olla es 1 ("Sí"), la dummy es 1.
replace existe_olla_dummy = 1 if existe_olla == 1

* 3. Asignar el valor 0 (Fracaso o Condición Negativa)
* Si existe_olla es 2 ("No"), la dummy es 0.
replace existe_olla_dummy = 0 if existe_olla == 2

* 4. Etiquetar la nueva variable dummy para facilitar la interpretación
label define olla_dummy_lbl 1 "Sí, existe olla común" 0 "No existe olla común", replace
label values existe_olla_dummy olla_dummy_lbl
label var existe_olla_dummy "Dummy: 1=Existe Olla Común, 0=No Existe"

* 5. Verificar la creación
tab existe_olla_dummy, missing

svy: tab cod_dpto existe_olla_dummy, row percent
svy: tab dominio_agrupado existe_olla_dummy, row percent
 
graph hbar existe_olla_dummy, over(cod_dpto)
graph hbar existe_olla_dummy, over(dominio_agrupado, sort(existe_olla_dummy) descending) ///
title("Olla común por dominio geográfico") ///
   
	
 
* ===============================================
* CONSOLIDACIÓN: Usar collapse para generar la nueva tabla
* (Agrupando por DEPARTAMENTO)
* ===============================================
preserve
    * Collapse (mean) calcula el promedio (proporción) de la dummy,
    * usando el factor de expansión (iw=factor07), agrupado por DEPARTAMENTO.
    collapse (mean) existe_olla_dummy [iw=factor07], by(dpto)

    * Convertir a porcentaje 
    replace existe_olla_dummy = existe_olla_dummy * 100
    label variable existe_olla_dummy "Prevalencia de Olla Común (%)"

    list

    * ===============================================
    * EXPORTAR A EXCEL (Nuevo archivo para Departamentos)
    * ===============================================
	$result
    export excel using "Resumen_OllaComun_Departamento.xlsx", ///
        sheet("Dpto_Prevalencia") firstrow(variables) replace

restore








