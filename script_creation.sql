/*
VMO 2025 - laplace immo
utiliser .read <fichier>
ou sqlite fichier_de_bdd < nom_duscript.sql


*/
.trace off

.print "Vidage d eventuelles tables déjà existantes:"

drop table t_bien; drop table t_vente; drop table t_localisation ; drop table t_int__ref_geo ; drop table t_int__valeur_fonciere ; drop table t_int__donnee_communes ;

.print "Création des tables"
CREATE TABLE t_localisation (
	id_localisation INTEGER PRIMARY KEY AUTOINCREMENT 
	,code_postal TEXT
	,code_departement INTEGER
	,commune TEXT
	,arrondissement	INTEGER
	,canton INTEGER
	,population_totale INTEGER
	,departement TEXT
	,region TEXT
	,regroupement TEXT
);

CREATE TABLE t_bien (
	bien_id INTEGER PRIMARY KEY AUTOINCREMENT 
	,localisation_id INTEGER NOT NULL
	,adresse TEXT
	,surface_reelle NUMERIC
	,nb_pieces INTEGER
	,surface_terrain NUMERIC
	,type_local TEXT
	,FOREIGN KEY(localisation_id) REFERENCES localisation(localisation_id)
);

CREATE TABLE t_vente (
	vente_id INTEGER PRIMARY KEY AUTOINCREMENT 
	,bien_id INTEGER
	,date_vente DATETIME
	,valeur_vente NUMERIC
	,hash_acquereur TEXT
	,FOREIGN KEY(bien_id) REFERENCES bien(bien_id)
);



CREATE TABLE t_int__donnee_communes (
	CODREG TEXT
	,CODDEP TEXT
	,CODARR TEXT
	,CODCAN TEXT
	,CODCOM TEXT
	,COM TEXT
	,PMUN TEXT
	,PCAP TEXT
	,PTOT TEXT	
);

CREATE TABLE t_int__valeur_fonciere (
	"Code service CH" TEXT
	,"Reference document" TEXT
	,"1 Articles CGI" TEXT
	,"2 Articles CGI" TEXT
	,"3 Articles CGI" TEXT
	,"4 Articles CGI" TEXT
	,"5 Articles CGI" TEXT
	,"No disposition" TEXT
	,"Date mutation" TEXT
	,"Nature mutation" TEXT
	,"Valeur fonciere" TEXT
	,"No voie","B/T/Q" TEXT
	,"Code type de voie" TEXT
	,"Type de voie" TEXT
	,"Code voie" TEXT
	,"Voie" TEXT
	,"Code ID commune" TEXT
	,"Code postal" TEXT
	,"Commune" TEXT
	,"Code departement" TEXT
	,"Code commune" TEXT
	,"Préfixe de section" TEXT
	,"Section","No plan" TEXT
	,"No Volume" TEXT
	,"1er lot" TEXT
	,"Surface Carrez du 1er lot" TEXT
	,"2eme lot" TEXT
	,"Surface Carrez du 2eme lot" TEXT
	,"3eme lot" TEXT
	,"Surface Carrez du 3eme lot" TEXT
	,"4eme lot" TEXT
	,"Surface Carrez du 4eme lot" TEXT
	,"5eme lot" TEXT
	,"Surface Carrez du 5eme lot" TEXT
	,"Nombre de lots" TEXT
	,"Code type local" TEXT
	,"Type local" TEXT
	,"Identifiant local" TEXT
	,"Surface reelle bati" TEXT
	,"Nombre pieces principales" TEXT
	,"Nature culture" TEXT
	,"Nature culture speciale" TEXT
	,"Surface terrain" TEXT
	,"Nom de l''acquereur"	 TEXT
	
	
);

CREATE TABLE t_int__ref_geo (
	"regrgp_nom" TEXT
	,"reg_nom" TEXT
	,"reg_nom_old" TEXT
	,"aca_nom" TEXT
	,"dep_nom" TEXT
	,"com_code" TEXT
	,"com_code1" TEXT
	,"com_code2" TEXT
	,"com_id" TEXT
	,"com_nom_maj_court" TEXT
	,"com_nom_maj" TEXT
	,"com_nom" TEXT
	,"uu_code" TEXT
	,"uu_id" TEXT
	,"uucr_id" TEXT
	,"uucr_nom" TEXT
	,"ze_id" TEXT
	,"dep_code" TEXT
	,"dep_id" TEXT
	,"dep_nom_num" TEXT
	,"dep_num_nom" TEXT
	,"aca_code" TEXT
	,"aca_id" TEXT
	,"reg_code" TEXT
	,"reg_id" TEXT
	,"reg_code_old" TEXT
	,"reg_id_old" TEXT
	,"fd_id" TEXT
	,"fr_id" TEXT
	,"fe_id" TEXT
	,"uu_id_99" TEXT
	,"au_code" TEXT
	,"au_id" TEXT
	,"auc_id" TEXT
	,"auc_nom" TEXT
	,"uu_id_10" TEXT
	,"geolocalisation" TEXT	
);

--import des données
.print "Import des données"

.import --csv --skip 1 "donnees_communes.csv" t_int__donnee_communes
.import --csv --skip 1 "Valeurs-foncières.csv" t_int__valeur_fonciere
.import --csv --skip 1 "fr-esr-referentiel-geographique.csv" t_int__ref_geo


-- garnissage des tables
.print "Garnissage des tables"

insert into t_localisation(code_postal,commune,arrondissement,canton,population_totale,departement,region,regroupement,code_departement)
select distinct
	c."Code postal" code_postal
	,c."Commune" commune
	,b.CODARR arrondissement
	,b.CODCAN canton
	,b.PTOT population_totale
	,a."dep_nom" departement
	,a."reg_nom" region
	,a."regrgp_nom" regroupement
	,a."dep_code"
from t_int__valeur_fonciere c
	inner join t_int__ref_geo a on (c."Code departement"||c."Code commune" = a."com_code" and a."regrgp_nom" <> 'DROM-COM')
	inner join t_int__donnee_communes b on (
		b.CODREG=a."reg_code"
		and b.CODDEP = substr('00'||"dep_code", -2, 2)
		and b.CODDEP||b.CODCOM = a."com_code"
		
	)
UNION ALL
select distinct
	c."Code postal" code_postal
	,c."Commune" commune
	,b.CODARR arrondissement
	,b.CODCAN canton
	,b.PTOT population_totale
	,a."dep_nom" departement
	,a."reg_nom" region
	,a."regrgp_nom" regroupement
	,a."dep_code"
from t_int__valeur_fonciere c
	inner join t_int__ref_geo a on (c."Code departement"||c."Code commune" = a."com_code" and a."regrgp_nom" = 'DROM-COM')
	inner join t_int__donnee_communes b on (
             b.CODREG=a."reg_code"
                and b.CODDEP = "dep_code"
                and b.CODDEP||b.CODCOM = a."com_code"
		
	)
;

insert into t_bien (localisation_id,surface_reelle,nb_pieces,surface_terrain,type_local, adresse)
select distinct
	d.id_localisation
	,c."Surface reelle bati" surface_reelle
	,c."Nombre pieces principales" nb_pieces
	,c."Surface terrain" surface_terrain
	,c."Type local" type_local
	,c."No voie"||c."B/T/Q"||' '||c."Type de voie"||' '||c."Voie" adresse
from t_int__valeur_fonciere c
	inner join t_localisation d on (d.code_postal = c."Code postal" and d.commune = c."Commune")
;

insert into t_vente (bien_id,date_vente,valeur_vente,hash_acquereur)
select
	e.bien_id
	,substr(c."Date mutation",0,5)||'-'||substr(c."Date mutation",6,2)||'-'||substr(c."Date mutation",9,2) date_vente
	,"Valeur fonciere" valeur_vente
	,hex("Nom de l''acquereur") hash_acquereur
from t_int__valeur_fonciere c
	inner join t_localisation d on (d.code_postal = c."Code postal" and d.commune = c."Commune")
	inner join t_bien e on (
		e.localisation_id = d.id_localisation 
		and e.surface_reelle = c."Surface reelle bati"
		and e.nb_pieces = c."Nombre pieces principales"
		and e.surface_terrain = c."Surface terrain"
		and e.type_local = c."Type local"
		)
;

--contrôles des volumes
.print "Contrôle des volumes:"

.mode box

.print "t_int__ref_geo:"
select count(*) from t_int__ref_geo;

.print "t_int__valeur_fonciere:"
select count(*) from t_int__valeur_fonciere;

.print "t_int__donnee_communes:"
select count(*) from t_int__donnee_communes;

.print "t_bien:"
select count(*) from t_bien;

.print "t_vente:"
select count(*) from t_vente;

.print "t_localisation:"
select count(*) from t_localisation;

--extraction des informations

.output rapport_laplace_immo.txt

.print "Extraction des informations"

/*
1.Nombre total d’appartements vendus au 1er semestre 2020.
2. Le nombre de ventes d’appartement par région pour le 1er semestre 2020.
3. Proportion des ventes d’appartements par le nombre de pièces.
4. Liste des 10 départements où le prix du mètre carré est le plus élevé.
5. Prix moyen du mètre carré d’une maison en Île-de-France.
6. Liste des 10 appartements les plus chers avec la région et le nombre de mètres carrés.
7. Taux d’évolution du nombre de ventes entre le premier et le second trimestre de 2020.
8. Le classement des régions par rapport au prix au mètre carré des appartement de plus de 4 pièces.
9. Liste des communes ayant eu au moins 50 ventes au 1er trimestre
10. Différence en pourcentage du prix au mètre carré entre un appartement de 2 pièces et un appartement de 3 pièces.
11. Les moyennes de valeurs foncières pour le top 3 des communes des départements 6, 13, 33, 59 et 69.
12. Les 20 communes avec le plus de transactions pour 1000 habitants pour les communes qui dépassent les 10 000 habitants
*/

.print "1.Nombre total d’appartements vendus au 1er semestre 2020."

select count(*) nb_ventes
from t_vente a
	inner join t_bien b on (a.bien_id = b.bien_id)
where b.type_local = 'Appartement'

and date(a.date_vente) between date('2020-01-01') and date('2020-06-30');

.print "2. Le nombre de ventes d’appartement par région pour le 1er semestre 2020."

select count(*) nb_ventes, c.region
from t_vente a
	inner join t_bien b on (a.bien_id = b.bien_id)
	inner join t_localisation c on (b.localisation_id = c.id_localisation)
where b.type_local = 'Appartement'
and date(a.date_vente) between date('2020-01-01') and date('2020-06-30')
group by c.region
order by 1 desc;

.print "3. Proportion des ventes d’appartements par le nombre de pièces."

with total_ventes_app as (
	select count(*) total_ventes
	from t_vente a
		inner join t_bien b on (a.bien_id = b.bien_id)
	where b.type_local = 'Appartement'
), nb_par_pieces as (
	select 
		count(*) ventes_par_pieces
		,b.nb_pieces
	from t_vente a
		inner join t_bien b on (a.bien_id = b.bien_id)
	where b.type_local = 'Appartement'
	group by b.nb_pieces
)
select 
	b.nb_pieces 
	,round(cast (b.ventes_par_pieces  as real)/cast (a.total_ventes  as real)*100,3) proportion_total
from nb_par_pieces b
	cross join total_ventes_app a
;

.print "4. Liste des 10 départements où le prix du mètre carré est le plus élevé."

select 
	row_number() over (order by round(avg(cast(a.valeur_vente as real)/cast(b.surface_reelle as real)),2) desc) classement
	,c.departement
	,round(avg(cast(a.valeur_vente as real)/cast(b.surface_reelle as real)),2) prix_m2_moyen
from t_vente a
	inner join t_bien b on (a.bien_id = b.bien_id)
	inner join t_localisation c on (b.localisation_id = c.id_localisation)
group by c.departement
order by round(avg(cast(a.valeur_vente as real)/cast(b.surface_reelle as real)),2) desc
limit 10;

.print "5. Prix moyen du mètre carré d’une maison en Île-de-France."

select 
	c.region
	,round(avg(cast(a.valeur_vente as real)/cast(b.surface_reelle as real)),2) prix_m2_moyen
from t_vente a
	inner join t_bien b on (a.bien_id = b.bien_id)
	inner join t_localisation c on (b.localisation_id = c.id_localisation)
where c.region = 'Ile-de-France'
and b.type_local <> 'Appartement'
group by c.region;

.print "6. Liste des 10 appartements les plus chers avec la région et le nombre de mètres carrés."

select 
	row_number() over (order by cast(a.valeur_vente as real) desc) classement
	,b.type_local || ' situé à ' || b.adresse bien
	,c.region
	,cast(b.surface_reelle as real) surface
	,cast(a.valeur_vente as real) prix
from t_vente a
	inner join t_bien b on (a.bien_id = b.bien_id)
	inner join t_localisation c on (b.localisation_id = c.id_localisation)
order by cast(a.valeur_vente as real) desc
limit 10;

.print "7. Taux d’évolution du nombre de ventes entre le premier et le second trimestre de 2020."

with planning_ventes as (
select	
	date(a.date_vente) date_vente
	,case
		when cast (strftime('%m',date_vente) as integer) between 1 and 3 then 1
		when cast (strftime('%m',date_vente) as integer) between 4 and 6 then 2
		when cast (strftime('%m',date_vente) as integer) between 7 and 9 then 3
		else 4
	end trimestre
	,strftime('%Y',date_vente) annee
	,count(*) nb_ventes
from t_vente a
where strftime('%Y',date_vente)='2020'
group by date(a.date_vente)
), ventes_par_trim as (
	select 
		trimestre
		,sum(nb_ventes) total_ventes
	from planning_ventes
	group by trimestre
), premier_trim as (
	select  cast(total_ventes as real) total_ventes
	from ventes_par_trim
	where trimestre = 1
), second_trim as (
	select cast(total_ventes as real) total_ventes
	from ventes_par_trim
	where trimestre = 2
)
select 
	a.total_ventes ventes_premier_trim
	,b.total_ventes ventes_second_trim
	,b.total_ventes-a.total_ventes diff
	,round((b.total_ventes-a.total_ventes)/a.total_ventes*100,2) evol_perc
from premier_trim a
	cross join second_trim b
;


.print "8. Le classement des régions par rapport au prix au mètre carré des appartement de plus de 4 pièces."

select 
	row_number() over () classement
	,c.region
	,round(avg(cast(a.valeur_vente as real)/cast(b.surface_reelle as real)),2) prix_m2_moyen
from t_vente a
	inner join t_bien b on (a.bien_id = b.bien_id)
	inner join t_localisation c on (b.localisation_id = c.id_localisation)
where b.nb_pieces > 4
and b.type_local = 'Appartement'
group by c.region
order by 2;

.print "9. Liste des communes ayant eu au moins 50 ventes au 1er trimestre"

select 
	c.region
	,round(avg(cast(a.valeur_vente as real)/cast(b.surface_reelle as real)),2) prix_m2_moyen
from t_vente a
	inner join t_bien b on (a.bien_id = b.bien_id)
	inner join t_localisation c on (b.localisation_id = c.id_localisation)
where b.nb_pieces > 4
group by c.region
order by 2;

.print "10. Différence en pourcentage du prix au mètre carré entre un appartement de 2 pièces et un appartement de 3 pièces."

with data_source as (
	select 
		b.nb_pieces
		,round(avg(cast(a.valeur_vente as real)/cast(b.surface_reelle as real)),2) prix_m2_moyen
	from t_vente a
		inner join t_bien b on (a.bien_id = b.bien_id)
	where b.type_local = 'Appartement'
	and b.nb_pieces in (2,3)
	group by b.nb_pieces
)
select
	a.prix_m2_moyen prix_moy_2_pieces
	,b.prix_m2_moyen prix_moy_3_pieces
	,round(b.prix_m2_moyen-a.prix_m2_moyen,2) diff_prix
from data_source a
	inner join data_source b on (a.nb_pieces = 2 and b.nb_pieces = 3)
;

.print "11. Les moyennes de valeurs foncières pour le top 3 des communes des départements 6, 13, 33, 59 et 69."

with classement_communes as (
	select 
		c.departement
		,c.commune
		,round(avg(cast(a.valeur_vente as real)),2) valeur_fonciere_moy
		,rank() over(partition by c.departement order by avg(cast(a.valeur_vente as real)) desc) classement
	from t_vente a
		inner join t_bien b on (a.bien_id = b.bien_id)
		inner join t_localisation c on (b.localisation_id = c.id_localisation)
	where code_departement in (6,13,33,59,69)
	group by c.departement,c.commune
)

select *
from classement_communes
where classement < 4
order by departement, classement;

.print "12. Les 20 communes avec le plus de transactions pour 1000 habitants pour les communes qui dépassent les 10 000 habitants"

select 
	row_number() over (order by round(count(a.vente_id)/round(cast(c.population_totale as real)/1000,0),2) desc) classement
	,c.commune
	,c.population_totale
	,count(a.vente_id) nombre_de_transactions
	,round(cast(c.population_totale as real)/1000,0) lots_de_mill_hab
	,round(count(a.vente_id)/round(cast(c.population_totale as real)/1000,0),2) transactions_pour_mill_hab
from t_vente a
	inner join t_bien b on (a.bien_id = b.bien_id)
	inner join t_localisation c on (b.localisation_id = c.id_localisation)
where c.population_totale > 10000
group by c.population_totale
order by round(count(a.vente_id)/round(cast(c.population_totale as real)/1000,0),2) desc
limit 20;
