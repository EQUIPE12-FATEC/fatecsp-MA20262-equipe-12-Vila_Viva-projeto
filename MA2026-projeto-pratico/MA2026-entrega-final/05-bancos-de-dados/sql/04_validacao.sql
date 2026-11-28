SELECT * FROM vw_cobertura ORDER BY doenca,ano,status_dado;
SELECT count(*) AS municipios FROM dim_municipio;
SELECT count(*) AS municipio_ano FROM fato_populacao;
SELECT count(*) AS registros FROM fato_epidemiologia;
SELECT ano, sum(dengue_confirmados) AS dengue, sum(pneumonia_internacoes) AS internacoes FROM vw_powerbi GROUP BY ano ORDER BY ano;
SELECT * FROM auditoria ORDER BY doenca,id_auditoria;
