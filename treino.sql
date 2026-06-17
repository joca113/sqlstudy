--Total de acidentes registrados
SELECT COUNT(*) AS total_acidentes
FROM fato_acidente;

--Total de vítimas no período
SELECT SUM(quantidade_vitimas) AS total_vitimas
FROM fato_acidente;

-- Tipos de veículo cadastrados
SELECT DISTINCT v.tipo_veiculo
FROM fato_acidente f
JOIN dim_veiculo v
    ON f.sk_veiculo = v.sk_veiculo
ORDER BY v.tipo_veiculo;

--Acidentes por ano
SELECT t.ano, COUNT(*) AS acidentes
FROM fato_acidente f
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
GROUP BY t.ano
ORDER BY t.ano;

--Top 5 bairros com mais acidentes
SELECT l.bairro, COUNT(*) AS acidentes
FROM fato_acidente f
JOIN dim_local l
    ON f.sk_local = l.sk_local
WHERE l.bairro <> 'NÃO INFORMADO'
GROUP BY l.bairro
ORDER BY acidentes DESC
FETCH FIRST 5 ROWS ONLY; --LIMIT 5

-- Acidentes por dia da semana
SELECT t.dia_semana, COUNT(*) AS acidentes
FROM fato_acidente f
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
GROUP BY t.dia_semana
ORDER BY acidentes DESC;

--Acidentes em fim de semana × dia útil
SELECT (
    SELECT COUNT(*)
    FROM fato_acidente f
    JOIN dim_tempo t
        ON f.sk_tempo = t.sk_tempo
    WHERE t.fim_de_semana = 'Não'
) AS acidentes_dia_semana,
(
    SELECT COUNT(*)
    FROM fato_acidente f2
    JOIN dim_tempo t2
        ON f2.sk_tempo = t2.sk_tempo
        WHERE t2.fim_de_semana = 'Sim'
) AS acidentes_fim_semana;

-- Quantidade de bairros distintos
SELECT COUNT(DISTINCT l.bairro)
FROM fato_acidente f
JOIN dim_local l
    ON f.sk_local = l.sk_local
WHERE l.bairro <> 'NÃO INFORMADO';

--Acidentes por mês (todos os anos)
SELECT t.mes, COUNT(*) AS acidentes
FROM fato_acidente f
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
GROUP BY t.mes
ORDER BY t.mes;

-- Classificações de ocorrência existentes
SELECT o.classificacao_ocorrencia
FROM fato_acidente f
JOIN dim_ocorrencia o
    ON f.sk_ocorrencia = o.sk_ocorrencia
GROUP BY o.classificacao_ocorrencia;

--Acidentes e vítimas por ano e tipo de veículo
SELECT t.ano, v.tipo_veiculo, SUM(f.quantidade_vitimas) AS vitimas
FROM fato_acidente f
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
JOIN dim_veiculo v 
    ON f.sk_veiculo = v.sk_veiculo
GROUP BY t.ano, v.tipo_veiculo
ORDER BY t.ano, vitimas DESC;

--Média de vítimas por categoria de veículo
SELECT v.categoria_veiculo, AVG(f.quantidade_vitimas) AS media_de_vitimas
FROM fato_acidente f
JOIN dim_veiculo v 
    ON f.sk_veiculo = v.sk_veiculo
GROUP BY v.categoria_veiculo
ORDER BY media_de_vitimas DESC;

-- Bairros com mais de 100 acidentes
SELECT l.bairro, COUNT(*) AS total_acidentes
FROM fato_acidente f
JOIN dim_local l
    ON f.sk_local = l.sk_local
WHERE l.bairro <> 'NÃO INFORMADO'
GROUP BY l.bairro
HAVING total_acidentes > 100;

--Vítimas por classificação de ocorrência
SELECT o.classificacao_ocorrencia, SUM(f.quantidade_vitimas) AS vitimas
FROM fato_acidente f
JOIN dim_ocorrencia o
    ON f.sk_ocorrencia = o.sk_ocorrencia
GROUP BY o.classificacao_ocorrencia
ORDER BY vitimas DESC;

--Causa do acidente por ano
SELECT t.ano, a.causa_acidente, COUNT(*) as acidentes
FROM fato_acidente f
JOIN dim_tipo_acidente a
    ON f.sk_tipo_acidente = a.sk_tipo_acidente
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
WHERE a.causa_acidente <> 'Não classificado'
GROUP BY t.ano, a.causa_acidente
ORDER BY t.ano, acidentes DESC;

--Ranking de severidade por tipo de veículo, ordena os tipos pela média de vítimas (severidade)
SELECT v.tipo_veiculo, ROUND(AVG(f.quantidade_vitimas), 3) AS severidade
FROM fato_acidente f
JOIN dim_veiculo v 
    ON f.sk_veiculo = v.sk_veiculo
WHERE v.tipo_veiculo <> 'Outros'
GROUP BY v.tipo_veiculo
ORDER BY severidade DESC;

--Fim de semana × dia útil com CASE
SELECT
CASE 
    WHEN t.fim_de_semana = 'Não' THEN 'Fim de semana'
    ELSE 'Dia Útil'
END AS periodo,
COUNT(*) as acidentes, ROUND(AVG(f.quantidade_vitimas), 3) as media_de_vitimas
FROM fato_acidente f
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
GROUP BY periodo;

--Combinação ocorrência × veículo (Top 8)
SELECT o.tipo_ocorrencia, v.tipo_veiculo, COUNT(*) AS acidentes
FROM fato_acidente f
JOIN dim_veiculo v 
    ON f.sk_veiculo = v.sk_veiculo
JOIN dim_ocorrencia o
    ON f.sk_ocorrencia = o.sk_ocorrencia
WHERE o.tipo_ocorrencia <> 'NÃO INFORMADO'
GROUP BY o.tipo_ocorrencia, v.tipo_veiculo
ORDER BY acidentes DESC;

--Vítimas por acidente, por ano
SELECT t.ano, ROUND(AVG(f.quantidade_vitimas), 2) AS taxa_vitimas_por_acidente
FROM fato_acidente f
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
GROUP BY t.ano;

-- Meses mais perigosos de 2015(TOP 5)
SELECT t.ano, t.mes, COUNT(*) AS acidentes
FROM fato_acidente f
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
WHERE t.ano = '2015'
GROUP BY t.mes
ORDER BY acidentes DESC
FETCH FIRST 5 ROWS ONLY; --LIMIT 5

-- Ranking de veículos por ano (RANK + PARTITION)
SELECT t.ano, v.tipo_veiculo, RANK() OVER (PARTITION BY t.ano ORDER BY COUNT(*) DESC) AS ranking
FROM fato_acidente f
JOIN dim_tempo t
    ON f.sk_tempo = t.sk_tempo
JOIN dim_veiculo v
    ON f.sk_veiculo = v.sk_veiculo
GROUP BY t.ano, v.tipo_veiculo

--Participação percentual de cada veículo (CTE + subquery)
WITH total AS (SELECT COUNT(*) AS c FROM fato_acidente)
SELECT v.tipo_veiculo, ROUND(100.0 * COUNT(*) / (SELECT c FROM total), 2) AS porcentagem
FROM fato_acidente f
JOIN dim_veiculo v
    ON f.sk_veiculo = v.sk_veiculo
GROUP BY v.tipo_veiculo
ORDER BY porcentagem DESC;

--Bairros mais letais, entre bairros com volume relevante, ordena pela média de vítimas (>30 acd)
SELECT l.bairro, ROUND(AVG(f.quantidade_vitimas),3) AS media_de_vitimas
FROM fato_acidente f
JOIN dim_local l
    ON f.sk_local = l.sk_local
WHERE l.bairro <> 'NÃO INFORMADO'
GROUP BY l.bairro
HAVING COUNT(*) >= 30
ORDER BY media_de_vitimas DESC
LIMIT 5;
