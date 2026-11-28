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
INSERT INTO planilhas (nome, categoria, caminho, tamanho)
VALUES ('Vila_Viva_COVID19.xlsx', 'COVID-19', 'storage/Vila_Viva_COVID19.xlsx', 913993),
       ('Vila_Viva_Dengue.xlsx', 'Dengue', 'storage/Vila_Viva_Dengue.xlsx', 1362088),
       ('Vila_Viva_Pneumonia.xlsx', 'Pneumonia', 'storage/Vila_Viva_Pneumonia.xlsx',
        608472) ON CONFLICT (caminho) DO NOTHING;
SELECT *
FROM planilhas
ORDER BY id;
