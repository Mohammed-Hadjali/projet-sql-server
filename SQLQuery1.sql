----------             ----------
----------Data Cleaning----------
----------             ----------

SELECT 
	DISTINCT COUNT(CustomerID) AS [Nombre Total De Clients]
FROM [dbo].[E-Com]

--Vérifier la présence de lignes dupliquées.
SELECT CustomerID, COUNT(CustomerID) as Nombre
FROM [dbo].[E-Com]
GROUP BY CustomerID
Having COUNT(CustomerID) > 1
-- ↑↑Pas de ligne dupliquée

--Détecter les valeurs manquantes (NULL)
SELECT 'Tenure' as [Nom de la colonne], COUNT(*) AS [Nombre de valeurs nulles] 
FROM [dbo].[E-Com]
WHERE Tenure IS NULL 
UNION
SELECT 'WarehouseToHome' as [Nom de la colonne], COUNT(*) AS [Nombre de valeurs nulles] 
FROM [dbo].[E-Com]
WHERE warehousetohome IS NULL 
UNION
SELECT 'HourSpendonApp' as [Nom de la colonne], COUNT(*) AS [Nombre de valeurs nulles] 
FROM [dbo].[E-Com]
WHERE hourspendonapp IS NULL
UNION
SELECT 'OrderAmountHikeFromLastYear' as [Nom de la colonne], COUNT(*) AS [Nombre de valeurs nulles] 
FROM [dbo].[E-Com]
WHERE orderamounthikefromlastyear IS NULL 
UNION
SELECT 'CouponUsed' as [Nom de la colonne], COUNT(*) AS [Nombre de valeurs nulles] 
FROM [dbo].[E-Com]
WHERE couponused IS NULL 
UNION
SELECT 'OrderCount' as [Nom de la colonne], COUNT(*) AS [Nombre de valeurs nulles] 
FROM [dbo].[E-Com]
WHERE ordercount IS NULL 
UNION
SELECT 'DaySinceLastOrder' as [Nom de la colonne], COUNT(*) AS [Nombre de valeurs nulles] 
FROM [dbo].[E-Com]
WHERE daysincelastorder IS NULL

-- Gérer les valeurs nulles
-- Nous remplacerons les valeurs nulles par leur moyenne.
UPDATE [dbo].[E-Com]
SET Hourspendonapp = (SELECT AVG(Hourspendonapp) FROM [dbo].[E-Com])
WHERE Hourspendonapp IS NULL 

UPDATE [dbo].[E-Com]
SET tenure = (SELECT AVG(tenure) FROM [dbo].[E-Com])
WHERE tenure IS NULL 

UPDATE [dbo].[E-Com]
SET orderamounthikefromlastyear = (SELECT AVG(orderamounthikefromlastyear) FROM [dbo].[E-Com])
WHERE orderamounthikefromlastyear IS NULL 

UPDATE [dbo].[E-Com]
SET WarehouseToHome = (SELECT  AVG(WarehouseToHome) FROM [dbo].[E-Com])
WHERE WarehouseToHome IS NULL 

UPDATE [dbo].[E-Com]
SET couponused = (SELECT AVG(couponused) FROM [dbo].[E-Com])
WHERE couponused IS NULL 

UPDATE [dbo].[E-Com]
SET ordercount = (SELECT AVG(ordercount) FROM [dbo].[E-Com])
WHERE ordercount IS NULL 

UPDATE [dbo].[E-Com]
SET daysincelastorder = (SELECT AVG(daysincelastorder) FROM [dbo].[E-Com])
WHERE daysincelastorder IS NULL 


--Les valeurs 'Phone' et 'Mobile Phone' de la colonne PreferedLoginDevice désignent la même catégorie. 
--Elles ont été harmonisées en une seule valeur : 'Phone'.

UPDATE [dbo].[E-Com]
SET PreferredLoginDevice = 'Phone'
WHERE PreferredLoginDevice = 'Mobile Phone'

UPDATE [dbo].[E-Com]
SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile'


SELECT DISTINCT PreferredPaymentMode 
FROM [dbo].[E-Com]
--La colonne PreferredPaymentMode contient des valeurs qui désignent le même mode de paiement
-- COD et Cash on Delivery, ainsi que CC et Credit Card 
UPDATE [dbo].[E-Com]
SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD'

UPDATE [dbo].[E-Com]
SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC'

SELECT DISTINCT warehousetohome
FROM [dbo].[E-Com]
ORDER BY warehousetohome DESC
-- J'observe deux valeurs aberrantes : 126 et 127.
-- Je vais donc les corriger en 26 et 27, respectivement.

UPDATE [dbo].[E-Com]
SET warehousetohome = 26
WHERE warehousetohome = 126

UPDATE [dbo].[E-Com]
SET warehousetohome = 27
WHERE warehousetohome = 127


----------												   ----------
----------Data Exploration and Answering business questions----------
----------                                                 ----------

------I) Vue d'ensemble & Churn (KPIs principaux)-------

--1)Quel est le taux de churn global (%) ?
SELECT
	 COUNT(*) AS TotalNbrCustomer
	,COUNT(Churn) AS TotalNbrChurnedCustomers
	,CAST((1.0*SUM(Churn) / COUNT(*))*100 AS DECIMAL(10,2)) AS ChurnRate
FROM [dbo].[E-Com]
ORDER BY ChurnRate DESC
--Le résultat : 16,84 %

--2)Combien de clients actifs vs churnés ?
SELECT
	 ActiveCustomers
    ,ChurnedCustomer
FROM 
	  (SELECT COUNT(*) AS ActiveCustomers FROM [dbo].[E-Com] WHERE Churn = 0) AS Active
     ,(SELECT COUNT(*) AS ChurnedCustomer FROM [dbo].[E-Com] WHERE Churn = 1) AS Churned
--Le résultat : 4682 Active, 948 Churned

--3)Le taux de churn varie-t-il selon la CityTier (1, 2, 3) ?
SELECT
	 CityTier
	,COUNT(*) AS TotalNbrCustomer
	,CAST((1.0*SUM(Churn)/COUNT(*))*100 AS DECIMAL(10,2)) AS ChurnRate
FROM [dbo].[E-Com]
GROUP BY CityTier
ORDER BY ChurnRate DESC
--Le résultat : Tier 1 = 14.51% | Tier 2 = 19.83% | Tier 3 = 21.37%
--Les clients du Tier 1 sont les plus fidèles.
--Le Tier 3 churn le plus.

--4)Le taux de churn varie-t-il selon le Gender ?
SELECT Gender
      ,COUNT(*) AS TotalCustomer
      ,SUM(Churn) AS CustomerChurn
      ,CAST(SUM(Churn) * 1.0 /COUNT(*) * 100 AS DECIMAL(10,2)) AS ChurnRate
FROM [dbo].[E-Com]
GROUP BY Gender
ORDER BY Churnrate DESC
--Différence faible (15.49% vs 17.7%) → le genre n'est pas un facteur discriminant majeur du churn.

--5)Le taux de churn varie-t-il selon le MaritalStatus ?
SELECT
	 MaritalStatus
	,COUNT(*) AS TotalCustomer
	,COUNT(Churn) AS CustomerChurn
	,CAST(SUM(Churn)*1.0/COUNT(*)*100 AS DECIMAL(10,2)) AS ChurnRate
FROM [dbo].[E-Com]
GROUP BY MaritalStatus
ORDER BY ChurnRate DESC

--Le résultat : Les clients célibataires ont le taux d'attrition le plus élevé,
--tandis que les clients mariés ont le taux d'attrition le plus bas

--6)Quelle est la tenure moyenne des clients churnés vs non-churnés ?
SELECT
	  [Active/Churned] = Churn 
	 ,COUNT(*) AS TotalCustomer
	 ,CAST(AVG(Tenure) AS DECIMAL(10,2)) AS TenureAvg
FROM [dbo].[E-Com]
GROUP BY Churn
ORDER BY TenureAvg DESC
--Les nouveaux clients partent vite (3.96 mois vs 11.45). 
--Le vrai risque de churn se joue dans les premiers mois.

--7)Les clients ayant fait une réclamation (Complain = 1) churnent-ils plus que les autres ?
SELECT Complain,
       COUNT(*) AS TotalCustomer,
       SUM(Churn) AS CustomerChurn,
       CAST(SUM(Churn) * 1.0 /COUNT(*) * 100 AS DECIMAL(10,2)) AS Churnrate
FROM [dbo].[E-Com]
GROUP BY Complain
ORDER BY Churnrate DESC
--Une réclamation triple presque le risque de churn (31.7% vs 10.9%). 
--Le service client est un levier de rétention majeur.


------II) Segmentation clients-------

--1) Répartition des clients par tranche de tenure (0-6 mois, 6-12, 12-24, 24+) et leur taux de churn associé.
SELECT 
    CASE 
        WHEN Tenure <= 6 THEN '0-6 mois'
        WHEN Tenure <= 12 THEN '6-12 mois'
        WHEN Tenure <= 24 THEN '12-24 mois'
        ELSE '24+ mois'
    END AS TenureGroup,
    COUNT(*) AS Nb_Clients,
    ROUND(AVG(CAST(Churn AS FLOAT)) * 100, 2) AS Churnrate
FROM [dbo].[E-Com]
GROUP BY 
    CASE 
        WHEN Tenure <= 6 THEN '0-6 mois'
        WHEN Tenure <= 12 THEN '6-12 mois'
        WHEN Tenure <= 24 THEN '12-24 mois'
        ELSE '24+ mois'
    END
--32% de churn dans les 6 premiers mois, puis ça chute drastiquement après 12 mois.
--La fidélisation précoce est critique.

--2) Répartition des clients par SatisfactionScore (1 à 5) et churn associé.
SELECT 
    CASE 
        WHEN SatisfactionScore = 1 THEN 'Très insatisfait(1)'
        WHEN SatisfactionScore = 2 THEN 'Insatisfait(2)'
        WHEN SatisfactionScore = 3 THEN 'Neutre(3)'
        WHEN SatisfactionScore = 4 THEN 'Satisfait(4)'
        ELSE 'Très satisfait(5)'
    END AS SatisfactionScore,
        COUNT(*) AS Nb_Clients,
        SUM(Churn) AS CustomerChurn,
    ROUND(AVG(CAST(Churn AS FLOAT)) * 100, 2) AS Churnrate
FROM [dbo].[E-Com]
GROUP BY SatisfactionScore 
ORDER BY SatisfactionScore DESC
--les clients les plus satisfaits (score 5) churnent le plus (23.8%).
--Ça suggère que le score de satisfaction n'est pas fiable,
--ou que ces clients partent après une bonne expérience (ex: comparaison prix, one-shot).

--3)Quel est le nombre moyen d'appareils enregistrés (NumberOfDeviceRegistered) par client, et est-ce corrélé au churn ?
SELECT 
    Churn,
    ROUND(AVG(CAST(NumberOfDeviceRegistered AS FLOAT)), 2) AS Avg_Devices
FROM [dbo].[E-Com]
GROUP BY Churn
--Légèrement plus élevé chez les churnés
--→ possible signe qu'ils testent le service sur plusieurs supports avant de partir, pas un facteur fort.

--4)Quel est le nombre moyen d'adresses (NumberOfAddress) par client churné vs non churné ?
SELECT
    Churn,
    CAST(AVG(NumberOfAddress) AS DECIMAL(10,2)) AS AvgNumberOfAddress
FROM [dbo].[E-Com]
GROUP BY Churn
--Similaire, différence marginale → pas un indicateur clé de churn.


------III) Comportement d'achat-------

--1)Quelle est la catégorie de commande préférée (PreferedOrderCat) la plus populaire, et son taux de churn ?
SELECT 
    PreferedOrderCat,
    COUNT(*) AS Nb_Clients,
    ROUND(AVG(CAST(Churn AS FLOAT)) * 100, 2) AS Churnrate
FROM [dbo].[E-Com]
GROUP BY PreferedOrderCat
ORDER BY Nb_Clients DESC
--Mobile Phone churnent 2x plus (~27.4%) que Grocery (4.88%) ou Laptop (10.24%).
--Les achats de téléphonie sont plus ponctuels/opportunistes, la Grocery crée de la récurrence et de la fidélité.

--2)Quel est le nombre moyen de commandes (OrderCount) par catégorie ?
SELECT 
    PreferedOrderCat,
    ROUND(AVG(CAST(OrderCount AS FLOAT)), 2) AS Avg_OrderCount
FROM [dbo].[E-Com]
GROUP BY PreferedOrderCat
ORDER BY Avg_OrderCount DESC
--Grocery génère le plus de commandes récurrentes → catégorie à fort potentiel de fidélisation,
--à mettre en avant dans les campagnes.

--3)Quelle est la distribution du DaySinceLastOrder (clients récents vs inactifs) ?
SELECT 
    CASE 
        WHEN DaySinceLastOrder <= 3 THEN '0-3j (recent)'
        WHEN DaySinceLastOrder <= 7 THEN '4-7j'
        WHEN DaySinceLastOrder <= 15 THEN '8-15j'
        ELSE '15+j (inactif)'
    END AS RecenceGroup,
    COUNT(*) AS Nb_Clients
FROM [dbo].[E-Com]
GROUP BY 
    CASE 
        WHEN DaySinceLastOrder <= 3 THEN '0-3j (recent)'
        WHEN DaySinceLastOrder <= 7 THEN '4-7j'
        WHEN DaySinceLastOrder <= 15 THEN '8-15j'
        ELSE '15+j (inactif)'
    END
--La grande majorité des clients ont commandé récemment (0-3j) → base de clients globalement active,
--l'inactivité prolongée reste rare mais ces 43 clients très inactifs sont des candidats évidents au churn.

--4)Quel est le cashback moyen (CashbackAmount) par catégorie de produit / par tier de ville ?
    
    --CashbackAmount moyen par catégorie
SELECT 
    PreferedOrderCat,
    ROUND(AVG(CAST(CashbackAmount AS FLOAT)), 2) AS Avg_Cashback
FROM [dbo].[E-Com]
GROUP BY PreferedOrderCat
ORDER BY Avg_Cashback DESC;
--Others et Grocery reçoivent le plus de cashback → soit une politique commerciale volontaire,
--soit ces catégories ont des paniers plus élevés.

    --CashbackAmount moyen par catégorie
SELECT 
    CityTier,
    ROUND(AVG(CAST(CashbackAmount AS FLOAT)), 2) AS Avg_Cashback
FROM [dbo].[E-Com]
GROUP BY CityTier
ORDER BY CityTier;
--Quasi stable → pas de vraie différenciation stratégique du cashback selon la ville actuellement.

--5)Y a-t-il une corrélation entre l'utilisation de coupons (CouponUsed) et le churn ?
SELECT 
    Churn,
    ROUND(AVG(CAST(CouponUsed AS FLOAT)), 2) AS Avg_CouponUsed
FROM [dbo].[E-Com]
GROUP BY Churn
--Aucune différence → les coupons ne retiennent pas les clients, ce levier marketing semble inefficace pour la rétention.

--6)Quel est le % moyen d'augmentation des commandes vs l'année dernière (OrderAmountHikeFromlastYear), par segment de satisfaction ?
SELECT 
    SatisfactionScore,
    ROUND(AVG(CAST(OrderAmountHikeFromlastYear AS FLOAT)), 2) AS Avg_OrderHike
FROM [dbo].[E-Com]
GROUP BY SatisfactionScore
ORDER BY SatisfactionScore
--Stable quel que soit le score → la hausse du panier n'est pas liée au niveau de satisfaction perçu.


------IV) Paiement & canal d'accès-------

--1)Quel est le mode de paiement préféré (PreferredPaymentMode) le plus utilisé, et son taux de churn ?
SELECT 
    PreferredPaymentMode,
    COUNT(*) AS Nb_Clients,
    ROUND(AVG(CAST(Churn AS FLOAT)) * 100, 2) AS Churnrate
FROM [dbo].[E-Com]
GROUP BY PreferredPaymentMode
ORDER BY Churnrate DESC
--Cash on Delivery a le taux de churn le plus élevé (24.9%), Credit Card le plus bas (14.21%).
--Les clients qui paient à la livraison sont moins engagés/moins confiants dans la plateforme.

--2)Quel est le device de connexion préféré (PreferredLoginDevice) le plus utilisé ?
SELECT 
    PreferredLoginDevice,
    COUNT(*) AS Nb_Clients,
    ROUND(AVG(CAST(Churn AS FLOAT)) * 100, 2) AS Churnrate
FROM [dbo].[E-Com]
GROUP BY PreferredLoginDevice
ORDER BY Nb_Clients DESC
-- → l'app native fidélise mieux que le web mobile.

--3)Le temps passé sur l'app (HourSpendOnApp) diffère-t-il entre clients churnés et fidèles ?
SELECT 
    Churn,
    ROUND(AVG(CAST(HourSpendOnApp AS FLOAT)), 2) AS Avg_HourSpendOnApp
FROM [dbo].[E-Com]
GROUP BY Churn
--Aucune différence → le temps passé n'est pas un bon prédicteur de churn, contrairement à ce qu'on pourrait penser.


------V) Logistique-------

--1)Quelle est la distance moyenne entrepôt-domicile (WarehouseToHome) par ville tier ?
SELECT 
    CityTier,
    ROUND(AVG(CAST(WarehouseToHome AS FLOAT)), 2) AS Avg_Distance
FROM [dbo].[E-Com]
GROUP BY CityTier
ORDER BY CityTier;
--Stable selon les tiers de ville → pas de lien direct avec l'urbanisation.

--2)Le churn augmente-t-il avec la distance entrepôt-domicile ?
SELECT 
    CASE 
        WHEN WarehouseToHome <= 10 THEN '0-10km'
        WHEN WarehouseToHome <= 20 THEN '10-20km'
        WHEN WarehouseToHome <= 30 THEN '20-30km'
        ELSE '30+km'
    END AS DistGroup,
    COUNT(*) AS Nb_Clients,
    ROUND(AVG(CAST(Churn AS FLOAT)) * 100, 2) AS Churnrate
FROM [dbo].[E-Com]
GROUP BY 
    CASE 
        WHEN WarehouseToHome <= 10 THEN '0-10km'
        WHEN WarehouseToHome <= 20 THEN '10-20km'
        WHEN WarehouseToHome <= 30 THEN '20-30km'
        ELSE '30+km'
    END
--Le churn augmente avec la distance (13.51% → 20.9%)
-- → les délais de livraison plus longs dégradent l'expérience et poussent au départ.


------VI) Analyse croisée (pour un dashboard plus avancé)-------

--1)Top 5 des combinaisons "catégorie préférée + mode de paiement" les plus fréquentes chez les clients churnés.
SELECT TOP 5
    PreferedOrderCat,
    PreferredPaymentMode,
    COUNT(*) AS Nb_Clients_Churned
FROM [dbo].[E-Com]
WHERE Churn = 1
GROUP BY PreferedOrderCat, PreferredPaymentMode
ORDER BY Nb_Clients_Churned DESC
--Mobile Phone + Debit Card est la combinaison la plus fréquente chez les churnés
-- → segment prioritaire pour des actions de rétention ciblées.

--2)Score de satisfaction moyen par catégorie de produit.
SELECT
    PreferedOrderCat,
    COUNT(SatisfactionScore)
FROM [dbo].[E-Com]
GROUP BY PreferedOrderCat

SELECT 
    PreferedOrderCat,
    CAST(AVG(SatisfactionScore) AS DECIMAL(10,2)) AS Avg_Satisfaction
FROM [dbo].[E-Com]
GROUP BY PreferedOrderCat
ORDER BY Avg_Satisfaction DESC
--Très homogène entre catégories → la catégorie de produit n'explique pas les écarts de satisfaction.

--3)Segmentation "clients à risque" : satisfaction faible + réclamation + faible tenure → % de churn dans ce groupe.
SELECT 
    COUNT(*) AS Nb_Clients_Segment,
    ROUND(AVG(CAST(Churn AS FLOAT)) * 100, 2) AS Taux_Churn_Segment_Pct,
    (SELECT ROUND(AVG(CAST(Churn AS FLOAT)) * 100, 2) FROM [dbo].[E-Com]) AS Taux_Churn_Global_Pct
FROM [dbo].[E-Com]
WHERE SatisfactionScore <= 2
  AND Complain = 1
  AND Tenure <= 6
--Le combo (satisfaction faible + réclamation + nouveau client) fait grimper le churn à 47.58%,
--presque 3x la moyenne. C'est le signal d'alerte le plus puissant du dataset

