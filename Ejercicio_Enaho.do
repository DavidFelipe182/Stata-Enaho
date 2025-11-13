
*Obtener una tabla con el número de personas con condición de pobreza, matriculadas en universidades públicas y privadas, por region.

clear all
set more off


global base "C:\Users\DAVID FELIPE\OneDrive\Desktop\STATA\PRACTICA_ENAHO\Bases"

global modificadas "C:\Users\DAVID FELIPE\OneDrive\Desktop\STATA\PRACTICA_ENAHO\Modificadas"

* modulo 300 Educación

* Conversión de caracteres de la base de datos
clear

unicode analyze enaho01a-2024-300.dta
unicode encoding set ISO-8859-1 
unicode translate enaho01a-2024-300.dta

use "${base}\enaho01a-2024-300.dta" , clear


*g coddpto=substr(ubigeo 1, 2)

*Departamento
destring ubigeo, generate(dpto)
replace dpto=dpto/10000
replace dpto=round(dpto)
label variable dpto "dpto"
label define dpto 1 "Amazonas"
label define dpto 2 "Ancash", add
label define dpto 3 "Apurimac", add
label define dpto 4 "Arequipa", add
label define dpto 5 "Ayacucho", add
label define dpto 6 "Cajamarca", add
label define dpto 7 "Callao", add
label define dpto 8 "Cusco", add
label define dpto 9 "Huancavelica", add
label define dpto 10 "Huanuco", add
label define dpto 11 "Ica", add
label define dpto 12 "Junin", add
label define dpto 13 "La_Libertad", add
label define dpto 14 "Lambayeque", add
label define dpto 15 "Lima", add
label define dpto 16 "Loreto", add
label define dpto 17 "Madre_de_Dios", add
label define dpto 18 "Moquegua", add
label define dpto 19 "Pasco", add
label define dpto 20 "Piura", add
label define dpto 21 "Puno", add
label define dpto 22 "San_Martin", add
label define dpto 23 "Tacna", add
label define dpto 24 "Tumbes", add
label define dpto 25 "Ucayali", add
label values dpto dpto
label var dpto "Departamento"


*Generar variable de unificación:

egen = codigo_hogar=concat(conglome vivienda hogar)

save "$modificadas\enaho01a-2024-300_mod.dta", replace 


* modulo Sumaria

clear

unicode analyze sumaria-2024.dta
unicode encoding set ISO-8859-1 
unicode translate sumaria-2024.dta

use  "${base}\sumaria-2024.dta" , clear

* Generar la variable dicotómica pobre 

recode pobreza (1/2=1 "Pobre") (3=0 "No pobre") , generate(Pobre)

g factor08 = round(factor07*mieperho)
*tab Pobre [iw=factor08]

*Generar variable de unificación:

egen = codigo_hogar=concat(conglome vivienda hogar)

save "$modificadas\sumaria-2024_mod.dta", replace 

*Fusionando las bases:

merge 1:m codigo_hogar using "$modificadas\enaho01a-2024-300_mod.dta"

save "$modificadas\base-sumaria-300-2024_mod.dta", replace 


use "$modificadas\base-sumaria-300-2024_mod.dta"


*Eliminando los no pobres de la base fusionada:
keep if Pobre==1

*Filtrando los estudiantes universitarios
keep if p301a==9

*Filtrando estudiantes matriculados este año
keep if p306==1


*Genera la tabla:
tab dpto p301d [iw=factor08]





