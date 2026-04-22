-- ============================================================
--  TEMA 2: GESTÃO DE RESÍDUOS E RECICLAGEM
--  Automação com PL/SQL - Oracle Database
-- ============================================================

-- ============================================================
--  1. CRIAÇÃO DAS TABELAS
-- ============================================================

-- Tabela: RESIDUO
-- Representa os tipos de resíduos cadastrados no sistema
CREATE TABLE RESIDUO (
    ID              NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    NOME            VARCHAR2(100) NOT NULL,
    CATEGORIA       VARCHAR2(30)  NOT NULL
        CONSTRAINT CHK_CAT_RESIDUO CHECK (CATEGORIA IN ('PLASTICO','PAPEL','METAL','VIDRO','ORGANICO','ELETRONICO')),
    DESCRICAO       VARCHAR2(255),
    INSTRUCAO_DESC  VARCHAR2(255)
);

-- Tabela: PONTO_COLETA
-- Representa os pontos físicos de coleta seletiva
CREATE TABLE PONTO_COLETA (
    ID                   NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    NOME                 VARCHAR2(100) NOT NULL,
    ENDERECO             VARCHAR2(255) NOT NULL,
    TIPO_RESIDUO         VARCHAR2(30)  NOT NULL
        CONSTRAINT CHK_TIPO_PC CHECK (TIPO_RESIDUO IN ('PLASTICO','PAPEL','METAL','VIDRO','ORGANICO','ELETRONICO','MISTO')),
    CAPACIDADE_MAX_KG    NUMBER(10,2)  NOT NULL,
    CAPACIDADE_ATUAL_KG  NUMBER(10,2)  DEFAULT 0 NOT NULL,
    STATUS               VARCHAR2(20)  DEFAULT 'ATIVO'
        CONSTRAINT CHK_STATUS_PC CHECK (STATUS IN ('ATIVO','INATIVO','LOTADO'))
);

-- Tabela: DESCARTE
-- Registra cada evento de descarte realizado num ponto de coleta
CREATE TABLE DESCARTE (
    ID               NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ID_PONTO_COLETA  NUMBER        NOT NULL,
    ID_RESIDUO       NUMBER        NOT NULL,
    QUANTIDADE_KG    NUMBER(10,2)  NOT NULL,
    DATA_DESCARTE    DATE          DEFAULT SYSDATE NOT NULL,
    OBSERVACAO       VARCHAR2(255),
    CONSTRAINT FK_DESC_PONTO   FOREIGN KEY (ID_PONTO_COLETA) REFERENCES PONTO_COLETA(ID),
    CONSTRAINT FK_DESC_RESIDUO FOREIGN KEY (ID_RESIDUO)      REFERENCES RESIDUO(ID)
);

-- Tabela: COLETA
-- Registra os eventos de esvaziamento/coleta dos pontos
CREATE TABLE COLETA (
    ID                    NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ID_PONTO_COLETA       NUMBER        NOT NULL,
    DATA_COLETA           DATE          DEFAULT SYSDATE NOT NULL,
    QUANTIDADE_COLETADA_KG NUMBER(10,2) NOT NULL,
    EMPRESA_COLETORA      VARCHAR2(100) NOT NULL,
    STATUS                VARCHAR2(20)  DEFAULT 'REALIZADA'
        CONSTRAINT CHK_STATUS_COL CHECK (STATUS IN ('AGENDADA','REALIZADA','CANCELADA')),
    CONSTRAINT FK_COL_PONTO FOREIGN KEY (ID_PONTO_COLETA) REFERENCES PONTO_COLETA(ID)
);

-- Tabela: ALERTA
-- Armazena alertas gerados automaticamente pelas triggers
CREATE TABLE ALERTA (
    ID               NUMBER        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ID_PONTO_COLETA  NUMBER        NOT NULL,
    TIPO_ALERTA      VARCHAR2(50)  NOT NULL,
    MENSAGEM         VARCHAR2(500) NOT NULL,
    DATA_ALERTA      DATE          DEFAULT SYSDATE NOT NULL,
    STATUS           VARCHAR2(20)  DEFAULT 'PENDENTE'
        CONSTRAINT CHK_STATUS_ALT CHECK (STATUS IN ('PENDENTE','RESOLVIDO','IGNORADO')),
    CONSTRAINT FK_ALT_PONTO FOREIGN KEY (ID_PONTO_COLETA) REFERENCES PONTO_COLETA(ID)
);


-- ============================================================
--  2. INSERÇÃO DE REGISTROS (5-10 por tabela)
-- ============================================================

-- RESIDUO (8 registros)
INSERT INTO RESIDUO (NOME, CATEGORIA, DESCRICAO, INSTRUCAO_DESC)
VALUES ('Garrafa PET', 'PLASTICO', 'Embalagens plásticas tipo PET',
        'Esvaziar e amassar antes de descartar');
INSERT INTO RESIDUO (NOME, CATEGORIA, DESCRICAO, INSTRUCAO_DESC)
VALUES ('Caixas de Papelão', 'PAPEL', 'Papelão ondulado e caixas de embalagem',
        'Dobrar e retirar fitas adesivas');
INSERT INTO RESIDUO (NOME, CATEGORIA, DESCRICAO, INSTRUCAO_DESC)
VALUES ('Latas de Alumínio', 'METAL', 'Latas de bebida em alumínio',
        'Enxaguar e amassar');
INSERT INTO RESIDUO (NOME, CATEGORIA, DESCRICAO, INSTRUCAO_DESC)
VALUES ('Garrafa de Vidro', 'VIDRO', 'Garrafas e potes de vidro',
        'Não quebrar, remover tampas metálicas');
INSERT INTO RESIDUO (NOME, CATEGORIA, DESCRICAO, INSTRUCAO_DESC)
VALUES ('Resíduos Orgânicos', 'ORGANICO', 'Restos de alimentos e folhas',
        'Não misturar com outros resíduos');
INSERT INTO RESIDUO (NOME, CATEGORIA, DESCRICAO, INSTRUCAO_DESC)
VALUES ('Computadores e Periféricos', 'ELETRONICO', 'Equipamentos de informática',
        'Não abrir nem desmontar');
INSERT INTO RESIDUO (NOME, CATEGORIA, DESCRICAO, INSTRUCAO_DESC)
VALUES ('Embalagens Tetra Pak', 'PAPEL', 'Caixinhas de leite e suco longa vida',
        'Enxaguar e dobrar');
INSERT INTO RESIDUO (NOME, CATEGORIA, DESCRICAO, INSTRUCAO_DESC)
VALUES ('Sucata Ferrosa', 'METAL', 'Peças e objetos de ferro e aço',
        'Remover partes não metálicas');

-- PONTO_COLETA (7 registros)
INSERT INTO PONTO_COLETA (NOME, ENDERECO, TIPO_RESIDUO, CAPACIDADE_MAX_KG, CAPACIDADE_ATUAL_KG)
VALUES ('Ecoponto Av. Brasil', 'Av. Brasil, 1500 - Centro', 'MISTO', 500.00, 0);
INSERT INTO PONTO_COLETA (NOME, ENDERECO, TIPO_RESIDUO, CAPACIDADE_MAX_KG, CAPACIDADE_ATUAL_KG)
VALUES ('Coletor Plásticos Sul', 'Rua das Acácias, 300 - Jd. Sul', 'PLASTICO', 200.00, 0);
INSERT INTO PONTO_COLETA (NOME, ENDERECO, TIPO_RESIDUO, CAPACIDADE_MAX_KG, CAPACIDADE_ATUAL_KG)
VALUES ('Coletor Papel Norte', 'Rua Pinheiros, 88 - Vila Norte', 'PAPEL', 300.00, 0);
INSERT INTO PONTO_COLETA (NOME, ENDERECO, TIPO_RESIDUO, CAPACIDADE_MAX_KG, CAPACIDADE_ATUAL_KG)
VALUES ('Ecoponto Eletro', 'Av. Industrial, 450 - Distrito', 'ELETRONICO', 150.00, 0);
INSERT INTO PONTO_COLETA (NOME, ENDERECO, TIPO_RESIDUO, CAPACIDADE_MAX_KG, CAPACIDADE_ATUAL_KG)
VALUES ('Coletor Metal Leste', 'Rua Cobre, 22 - Bairro Leste', 'METAL', 400.00, 0);
INSERT INTO PONTO_COLETA (NOME, ENDERECO, TIPO_RESIDUO, CAPACIDADE_MAX_KG, CAPACIDADE_ATUAL_KG)
VALUES ('Coletor Vidro Central', 'Praça Central, s/n - Centro', 'VIDRO', 250.00, 0);
INSERT INTO PONTO_COLETA (NOME, ENDERECO, TIPO_RESIDUO, CAPACIDADE_MAX_KG, CAPACIDADE_ATUAL_KG)
VALUES ('Ecoponto Orgânicos', 'Rua Verde, 99 - Jd. Botânico', 'ORGANICO', 600.00, 0);

-- DESCARTE (10 registros)
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (1, 1, 25.50, DATE '2025-03-01', 'Descarte de empresa de bebidas');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (1, 2, 40.00, DATE '2025-03-02', 'Descarte de supermercado local');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (2, 1, 80.00, DATE '2025-03-03', 'Coleta de condomínio residencial');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (3, 2, 120.00, DATE '2025-03-04', 'Descarte de gráfica parceira');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (5, 3, 150.00, DATE '2025-03-05', 'Coleta em fábrica de conservas');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (6, 4, 90.00, DATE '2025-03-06', 'Descarte de vidraçaria');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (7, 5, 200.00, DATE '2025-03-07', 'Restaurantes da região');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (4, 6, 60.00, DATE '2025-03-08', 'Empresa de TI descartando equipamentos');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (2, 7, 90.00, DATE '2025-03-09', 'Escola pública parceira');
INSERT INTO DESCARTE (ID_PONTO_COLETA, ID_RESIDUO, QUANTIDADE_KG, DATA_DESCARTE, OBSERVACAO)
VALUES (5, 8, 180.00, DATE '2025-03-10', 'Metalúrgica parceira');

-- COLETA (6 registros)
INSERT INTO COLETA (ID_PONTO_COLETA, DATA_COLETA, QUANTIDADE_COLETADA_KG, EMPRESA_COLETORA, STATUS)
VALUES (1, DATE '2025-03-05', 60.00, 'EcoLogística LTDA', 'REALIZADA');
INSERT INTO COLETA (ID_PONTO_COLETA, DATA_COLETA, QUANTIDADE_COLETADA_KG, EMPRESA_COLETORA, STATUS)
VALUES (2, DATE '2025-03-06', 80.00, 'Verde Coleta S/A', 'REALIZADA');
INSERT INTO COLETA (ID_PONTO_COLETA, DATA_COLETA, QUANTIDADE_COLETADA_KG, EMPRESA_COLETORA, STATUS)
VALUES (3, DATE '2025-03-07', 120.00, 'EcoLogística LTDA', 'REALIZADA');
INSERT INTO COLETA (ID_PONTO_COLETA, DATA_COLETA, QUANTIDADE_COLETADA_KG, EMPRESA_COLETORA, STATUS)
VALUES (5, DATE '2025-03-08', 330.00, 'MetalRecicla ME', 'REALIZADA');
INSERT INTO COLETA (ID_PONTO_COLETA, DATA_COLETA, QUANTIDADE_COLETADA_KG, EMPRESA_COLETORA, STATUS)
VALUES (7, DATE '2025-03-10', 200.00, 'BioCompost Brasil', 'REALIZADA');
INSERT INTO COLETA (ID_PONTO_COLETA, DATA_COLETA, QUANTIDADE_COLETADA_KG, EMPRESA_COLETORA, STATUS)
VALUES (4, DATE '2025-03-12', 60.00, 'TechRecicla SP', 'AGENDADA');

-- ALERTA (5 registros manuais de exemplo)
INSERT INTO ALERTA (ID_PONTO_COLETA, TIPO_ALERTA, MENSAGEM, DATA_ALERTA, STATUS)
VALUES (1, 'CAPACIDADE_ALTA', 'Ponto atingiu 80% da capacidade', DATE '2025-03-03', 'RESOLVIDO');
INSERT INTO ALERTA (ID_PONTO_COLETA, TIPO_ALERTA, MENSAGEM, DATA_ALERTA, STATUS)
VALUES (3, 'CAPACIDADE_ALTA', 'Ponto atingiu 80% da capacidade', DATE '2025-03-04', 'RESOLVIDO');
INSERT INTO ALERTA (ID_PONTO_COLETA, TIPO_ALERTA, MENSAGEM, DATA_ALERTA, STATUS)
VALUES (5, 'LOTADO', 'Ponto de coleta está com capacidade máxima atingida', DATE '2025-03-05', 'RESOLVIDO');
INSERT INTO ALERTA (ID_PONTO_COLETA, TIPO_ALERTA, MENSAGEM, DATA_ALERTA, STATUS)
VALUES (2, 'DESCARTE_INCORRETO', 'Resíduo descartado não corresponde ao tipo aceito pelo ponto', DATE '2025-03-09', 'PENDENTE');
INSERT INTO ALERTA (ID_PONTO_COLETA, TIPO_ALERTA, MENSAGEM, DATA_ALERTA, STATUS)
VALUES (7, 'CAPACIDADE_ALTA', 'Ponto atingiu 80% da capacidade', DATE '2025-03-07', 'RESOLVIDO');

COMMIT;


-- ============================================================
--  3. TRIGGERS DE AUTOMAÇÃO
-- ============================================================

-- ------------------------------------------------------------
-- TRIGGER 1: ATUALIZAR_CAPACIDADE_DESCARTE
-- Objetivo: Atualizar a capacidade atual do ponto de coleta
--           automaticamente sempre que um novo descarte é registrado.
-- Evento: AFTER INSERT na tabela DESCARTE
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER ATUALIZAR_CAPACIDADE_DESCARTE
AFTER INSERT ON DESCARTE
REFERENCING NEW AS NEW
FOR EACH ROW
BEGIN
    UPDATE PONTO_COLETA
       SET CAPACIDADE_ATUAL_KG = CAPACIDADE_ATUAL_KG + :NEW.QUANTIDADE_KG
     WHERE ID = :NEW.ID_PONTO_COLETA;
END;
/


-- ------------------------------------------------------------
-- TRIGGER 2: GERAR_ALERTA_CAPACIDADE
-- Objetivo: Gerar um alerta automático quando o ponto de coleta
--           atingir 80% ou 100% da sua capacidade máxima.
-- Evento: AFTER UPDATE na tabela PONTO_COLETA
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER GERAR_ALERTA_CAPACIDADE
AFTER UPDATE OF CAPACIDADE_ATUAL_KG ON PONTO_COLETA
REFERENCING NEW AS NEW OLD AS OLD
FOR EACH ROW
DECLARE
    V_PERCENTUAL    NUMBER;
    V_TIPO_ALERTA   VARCHAR2(50);
    V_MENSAGEM      VARCHAR2(500);
BEGIN
    -- Calcula o percentual de ocupação
    V_PERCENTUAL := (:NEW.CAPACIDADE_ATUAL_KG / :NEW.CAPACIDADE_MAX_KG) * 100;

    -- Verifica se atingiu lotação máxima (100%)
    IF V_PERCENTUAL >= 100 THEN
        V_TIPO_ALERTA := 'LOTADO';
        V_MENSAGEM    := 'ALERTA CRÍTICO: Ponto de coleta "' || :NEW.NOME ||
                         '" atingiu capacidade MÁXIMA (' ||
                         TO_CHAR(:NEW.CAPACIDADE_ATUAL_KG,'999G990D99') || ' kg de ' ||
                         TO_CHAR(:NEW.CAPACIDADE_MAX_KG,'999G990D99') || ' kg). ' ||
                         'Acionar coleta com urgência.';

        -- Marca o status do ponto como LOTADO
        UPDATE PONTO_COLETA
           SET STATUS = 'LOTADO'
         WHERE ID = :NEW.ID;

        INSERT INTO ALERTA (ID_PONTO_COLETA, TIPO_ALERTA, MENSAGEM)
        VALUES (:NEW.ID, V_TIPO_ALERTA, V_MENSAGEM);

    -- Verifica se atingiu 80% de capacidade
    ELSIF V_PERCENTUAL >= 80 AND
          (:OLD.CAPACIDADE_ATUAL_KG / :NEW.CAPACIDADE_MAX_KG) * 100 < 80 THEN
        V_TIPO_ALERTA := 'CAPACIDADE_ALTA';
        V_MENSAGEM    := 'ATENÇÃO: Ponto de coleta "' || :NEW.NOME ||
                         '" atingiu ' || TO_CHAR(V_PERCENTUAL, '990D0') || '% da capacidade (' ||
                         TO_CHAR(:NEW.CAPACIDADE_ATUAL_KG,'999G990D99') || ' kg de ' ||
                         TO_CHAR(:NEW.CAPACIDADE_MAX_KG,'999G990D99') || ' kg). ' ||
                         'Programar coleta em breve.';

        INSERT INTO ALERTA (ID_PONTO_COLETA, TIPO_ALERTA, MENSAGEM)
        VALUES (:NEW.ID, V_TIPO_ALERTA, V_MENSAGEM);
    END IF;
END;
/


-- ------------------------------------------------------------
-- TRIGGER 3: RESETAR_CAPACIDADE_APOS_COLETA
-- Objetivo: Reduzir/zerar a capacidade atual do ponto e
--           reativar seu status após a realização da coleta.
-- Evento: AFTER INSERT na tabela COLETA
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER RESETAR_CAPACIDADE_APOS_COLETA
AFTER INSERT ON COLETA
REFERENCING NEW AS NEW
FOR EACH ROW
BEGIN
    -- Só processa se a coleta foi efetivamente realizada
    IF :NEW.STATUS = 'REALIZADA' THEN
        UPDATE PONTO_COLETA
           SET CAPACIDADE_ATUAL_KG = GREATEST(0, CAPACIDADE_ATUAL_KG - :NEW.QUANTIDADE_COLETADA_KG),
               STATUS              = 'ATIVO'
         WHERE ID = :NEW.ID_PONTO_COLETA;

        -- Marca alertas pendentes deste ponto como resolvidos
        UPDATE ALERTA
           SET STATUS = 'RESOLVIDO'
         WHERE ID_PONTO_COLETA = :NEW.ID_PONTO_COLETA
           AND STATUS = 'PENDENTE'
           AND TIPO_ALERTA IN ('CAPACIDADE_ALTA', 'LOTADO');
    END IF;
END;
/


-- ------------------------------------------------------------
-- TRIGGER 4: ALERTAR_DESCARTE_INCORRETO
-- Objetivo: Detectar e alertar quando um resíduo é descartado
--           em um ponto de coleta que não aceita aquele tipo
--           de material (exceto pontos do tipo MISTO).
-- Evento: BEFORE INSERT na tabela DESCARTE
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER ALERTAR_DESCARTE_INCORRETO
AFTER INSERT ON DESCARTE
REFERENCING NEW AS NEW
FOR EACH ROW
DECLARE
    V_TIPO_PONTO   VARCHAR2(30);
    V_CAT_RESIDUO  VARCHAR2(30);
    V_NOME_PONTO   VARCHAR2(100);
    V_NOME_RESIDUO VARCHAR2(100);
BEGIN
    -- Obtém informações do ponto e do resíduo
    SELECT PC.TIPO_RESIDUO, PC.NOME
      INTO V_TIPO_PONTO, V_NOME_PONTO
      FROM PONTO_COLETA PC
     WHERE PC.ID = :NEW.ID_PONTO_COLETA;

    SELECT R.CATEGORIA, R.NOME
      INTO V_CAT_RESIDUO, V_NOME_RESIDUO
      FROM RESIDUO R
     WHERE R.ID = :NEW.ID_RESIDUO;

    -- Verifica incompatibilidade (pontos MISTO aceitam tudo)
    IF V_TIPO_PONTO <> 'MISTO' AND V_TIPO_PONTO <> V_CAT_RESIDUO THEN
        INSERT INTO ALERTA (ID_PONTO_COLETA, TIPO_ALERTA, MENSAGEM)
        VALUES (
            :NEW.ID_PONTO_COLETA,
            'DESCARTE_INCORRETO',
            'ATENÇÃO: O resíduo "' || V_NOME_RESIDUO || '" (categoria: ' || V_CAT_RESIDUO ||
            ') foi descartado no ponto "' || V_NOME_PONTO ||
            '" que aceita apenas: ' || V_TIPO_PONTO ||
            '. Quantidade: ' || TO_CHAR(:NEW.QUANTIDADE_KG,'990D99') || ' kg. ' ||
            'Verificar e redirecionar o material.'
        );
    END IF;
END;
/

-- ============================================================
--  FIM DO SCRIPT
-- ============================================================
