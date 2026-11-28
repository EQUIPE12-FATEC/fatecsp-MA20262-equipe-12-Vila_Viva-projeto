CREATE TABLE IF NOT EXISTS planilhas
(
    id
    BIGSERIAL
    PRIMARY
    KEY,
    nome
    VARCHAR
(
    255
) NOT NULL,
    categoria VARCHAR
(
    100
) NOT NULL,
    caminho VARCHAR
(
    500
) NOT NULL UNIQUE,
    tamanho BIGINT NOT NULL CHECK
(
    tamanho
    >=
    0
),
    data_upload TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    );


CREATE TABLE IF NOT EXISTS dim_municipio
(
    codigo_ibge
    varchar
(
    7
) PRIMARY KEY, codigo_cve varchar
(
    6
) NOT NULL UNIQUE, municipio text NOT NULL);
CREATE TABLE IF NOT EXISTS dim_ano
(
    ano
    integer
    PRIMARY
    KEY
);
CREATE TABLE IF NOT EXISTS dim_doenca
(
    doenca
    text
    PRIMARY
    KEY,
    indicador_principal
    text
    NOT
    NULL
);
CREATE TABLE IF NOT EXISTS fato_populacao
(
    codigo_ibge
    varchar
(
    7
) REFERENCES dim_municipio, ano integer REFERENCES dim_ano, populacao bigint NOT NULL CHECK
(
    populacao>
    0
), PRIMARY KEY
(
    codigo_ibge,
    ano
));
CREATE TABLE IF NOT EXISTS fato_epidemiologia
(
    doenca
    text
    REFERENCES
    dim_doenca,
    codigo_ibge
    varchar
(
    7
) REFERENCES dim_municipio, ano integer REFERENCES dim_ano,
    id_registro_origem text NOT NULL, municipio_origem text NOT NULL,
    dengue_confirmados bigint, dengue_autoctones bigint, dengue_importados bigint, dengue_notificados bigint,
    pneumonia_internacoes bigint, covid_casos_novos bigint, covid_obitos_novos bigint, covid_casos_acumulados bigint, covid_obitos_acumulados bigint,
    taxa_100mil numeric, fonte text, data_extracao date, status_dado text NOT NULL, arquivo_origem text NOT NULL,
    PRIMARY KEY
(
    doenca,
    codigo_ibge,
    ano
), FOREIGN KEY
(
    codigo_ibge,
    ano
) REFERENCES fato_populacao
(
    codigo_ibge,
    ano
),
    CHECK
(
    dengue_confirmados
    IS
    NULL
    OR
    dengue_confirmados=
    dengue_autoctones
    +
    dengue_importados
));
CREATE TABLE IF NOT EXISTS auditoria
(
    doenca
    text
    REFERENCES
    dim_doenca,
    id_auditoria
    text,
    origem
    text,
    campo
    text,
    inconsistencia
    text,
    acao
    text,
    situacao
    text,
    observacao
    text,
    data
    text,
    registro_ano
    text,
    tipo
    text,
    linha_origem
    text,
    valor_encontrado
    text,
    PRIMARY
    KEY
(
    doenca,
    id_auditoria
));
CREATE
OR REPLACE VIEW vw_powerbi AS
SELECT f.doenca,
       f.codigo_ibge,
       m.municipio,
       m.codigo_cve,
       f.ano,
       p.populacao,
       f.dengue_confirmados,
       f.dengue_autoctones,
       f.dengue_importados,
       f.dengue_notificados,
       f.pneumonia_internacoes,
       CASE WHEN f.status_dado <> 'PENDENTE_VALIDACAO' THEN f.covid_casos_novos END  AS covid_casos_novos,
       CASE WHEN f.status_dado <> 'PENDENTE_VALIDACAO' THEN f.covid_obitos_novos END AS covid_obitos_novos,
       CASE WHEN f.status_dado <> 'PENDENTE_VALIDACAO' THEN f.taxa_100mil END        AS taxa_100mil,
       f.status_dado,
       f.fonte,
       f.data_extracao
FROM fato_epidemiologia f
         JOIN dim_municipio m USING (codigo_ibge)
         JOIN fato_populacao p USING (codigo_ibge, ano);
CREATE
OR REPLACE VIEW vw_cobertura AS
SELECT doenca, ano, status_dado, count(*) AS registros
FROM fato_epidemiologia
GROUP BY doenca, ano, status_dado;
